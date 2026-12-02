import 'dart:typed_data';

import 'package:basic_bible/src/features/hymns/data/hymnal_repository.dart';
import 'package:basic_bible/src/features/hymns/data/hymnal_store.dart';
import 'package:basic_bible/src/features/hymns/models/hymn_library_entry.dart';
import 'package:basic_bible/src/features/hymns/models/hymnal.dart';
import 'package:basic_bible/src/features/sync/data/app_data_sync.dart';
import 'package:basic_bible/src/features/sync/data/drive_app_data_file_api.dart';
import 'package:basic_bible/src/features/sync/data/hymn_library_sync_store.dart';
import 'package:basic_bible/src/features/sync/models/lww.dart';
import 'package:basic_bible/src/features/sync/models/sync_choices.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:basic_bible/src/services/trusted_clock.dart';

/// Keeps the user's hymn book list in sync as `hymn_library.sync`.
///
/// Edits are found by comparing the installed books with how they were at
/// the last pass, so no install or delete code has to remember to record
/// them. What arrives from other devices is never destructive: a book added
/// elsewhere is only *offered* here (see [HymnLibrarySyncStore]), a book
/// removed elsewhere stays installed here, and only a rename is applied.
///
/// Imported books' own files are uploaded only when [uploadImportedFiles]
/// says so (an opt-in choice), once per distinct content.
class HymnLibrarySyncRepository implements AppDataDocumentSync {
  HymnLibrarySyncRepository({
    required HymnalStore hymnals,
    required HymnalRepository repository,
    required HymnLibrarySyncStore state,
    required DriveAppDataFileApi api,
    required bool Function() uploadImportedFiles,
    this.onChangedLocally,
    int Function()? clock,
  }) : _hymnals = hymnals,
       _repository = repository,
       _state = state,
       _api = api,
       _uploadImportedFiles = uploadImportedFiles,
       _clock = clock ?? (() => TrustedClock.instance.nowMillis());

  static const schema = 1;

  final HymnalStore _hymnals;
  final HymnalRepository _repository;
  final HymnLibrarySyncStore _state;
  final DriveAppDataFileApi _api;
  final bool Function() _uploadImportedFiles;
  final int Function() _clock;

  /// Called when the list changed because of another device, so the
  /// library screen can refresh; [booksRenamed] when installed books were
  /// renamed too (the open book then needs reloading).
  final void Function({required bool booksRenamed})? onChangedLocally;

  @override
  String get fileName => AppDataFiles.hymnLibrary;

  @override
  SyncDataType get dataType => SyncDataType.hymnBooks;

  /// Name of an imported book's own file in Drive.
  static String importedFileName(String bookId) =>
      '${AppDataFiles.importedHymnalPrefix}'
      '${contentDigest(bookId).substring(0, 24)}';

  @override
  Future<void> sync(String accessToken, DriveAppDataFile? file) async {
    final installed = {
      for (final book in await _hymnals.listSummaries())
        if (book.info.sourceKind != HymnalSourceKind.bundled)
          book.info.id: book,
    };
    final baseline = _state.readBaseline();
    final now = _clock();
    final previousAccount = _state.readAccount();
    final account = {for (final entry in previousAccount) entry.id: entry};
    final staleFiles = <String>{};

    _recordLocalChanges(installed, baseline, account, staleFiles, now);

    final local = purgeLwwTombstones(account.values, now: now);
    if (file == null && local.isEmpty) return; // nothing anywhere yet
    var merged = local;
    final localDigest = contentDigest(encodeLwwDoc(schema, local));
    if (file != null && file.digest != localDigest) {
      switch (decodeLwwDoc<HymnLibraryEntry>(
        await _api.download(accessToken, file.fileId),
        schema: schema,
        fromJson: HymnLibraryEntry.tryFromJson,
      )) {
        case LwwDocItems(:final items):
          merged = mergeLww(local, items, now: now);
        case LwwDocTooNew():
          debugPrint('Hymn library sync skipped: file needs a newer app.');
          return;
        case LwwDocCorrupt():
          debugPrint('Hymn library in Drive was unreadable; replacing it.');
      }
    }

    if (_uploadImportedFiles()) {
      merged = await _uploadImportedContents(accessToken, merged, installed);
    }

    final mergedDoc = encodeLwwDoc(schema, merged);
    if (file == null || file.digest != contentDigest(mergedDoc)) {
      await _api.upload(
        accessToken: accessToken,
        name: fileName,
        content: mergedDoc,
        existingFileId: file?.fileId,
      );
    }

    final renamed = await _applyRemoteRenames(merged, installed, baseline);
    for (final fileId in staleFiles) {
      await _api.delete(accessToken, fileId);
    }

    await _state.writeAccount(merged);
    await _state.writeBaseline({
      for (final MapEntry(:key, :value) in installed.entries)
        key: renamed[key] ?? _snapshot(value.info, value.sha256),
    });
    if (renamed.isNotEmpty ||
        encodeLwwDoc(schema, merged) !=
            encodeLwwDoc(
              schema,
              purgeLwwTombstones(previousAccount, now: now),
            )) {
      onChangedLocally?.call(booksRenamed: renamed.isNotEmpty);
    }
  }

  /// Downloads an imported book's file that another device uploaded.
  Future<Uint8List> downloadImportedFile(
    String accessToken,
    HymnLibraryEntry entry,
  ) {
    final fileId = entry.contentFileId;
    if (fileId == null) {
      throw StateError('"${entry.title}" has no synced file.');
    }
    return _api.downloadBytes(accessToken, fileId);
  }

  void _recordLocalChanges(
    Map<String, ({HymnalInfo info, String? sha256})> installed,
    Map<String, InstalledBookSnapshot>? baseline,
    Map<String, HymnLibraryEntry> account,
    Set<String> staleFiles,
    int now,
  ) {
    // Before this device's first pass nothing is known to be new, so its
    // books join the list as old news: a removal made elsewhere still wins.
    final addedAt = baseline == null ? 0 : now;

    for (final MapEntry(key: id, value: book) in installed.entries) {
      final before = baseline?[id];
      final entry = account[id];
      final fresh = _entryFor(book.info, book.sha256, addedAt);
      if (fresh == null) continue;
      if (entry == null) {
        account[id] = fresh;
        continue;
      }
      if (entry.removed) {
        // Installed again here since the last pass: back on the list.
        // Otherwise it was removed elsewhere; the copy here stays as is.
        if (before == null && baseline != null) account[id] = fresh;
        continue;
      }
      final contentChanged =
          entry.kind == HymnLibraryEntryKind.imported &&
          book.sha256 != null &&
          book.sha256 != (before?.sha256 ?? entry.sha256);
      final renamed =
          before != null &&
          (book.info.title != before.title ||
              _short(book.info.shortTitle) != _short(before.shortTitle));
      if (!contentChanged && !renamed) continue;
      if (contentChanged && entry.contentFileId != null) {
        staleFiles.add(entry.contentFileId!);
      }
      final updated = entry.copyWith(
        sha256: contentChanged ? book.sha256 : null,
        clearContentFile: contentChanged,
        updatedAt: now,
      );
      account[id] = renamed
          ? updated.withName(book.info.title, _short(book.info.shortTitle))
          : updated;
    }

    for (final id in baseline?.keys ?? const <String>[]) {
      if (installed.containsKey(id)) continue;
      final entry = account[id];
      if (entry == null || entry.removed) continue;
      if (entry.contentFileId != null) staleFiles.add(entry.contentFileId!);
      account[id] = entry.copyWith(
        removed: true,
        clearContentFile: true,
        updatedAt: now,
      );
    }
  }

  /// Uploads the file of every imported book installed here whose content
  /// the account does not have yet.
  Future<List<HymnLibraryEntry>> _uploadImportedContents(
    String accessToken,
    List<HymnLibraryEntry> entries,
    Map<String, ({HymnalInfo info, String? sha256})> installed,
  ) async {
    final result = <HymnLibraryEntry>[];
    for (final entry in entries) {
      final book = installed[entry.id];
      if (entry.removed ||
          entry.kind != HymnLibraryEntryKind.imported ||
          entry.contentFileId != null ||
          book == null ||
          book.sha256 != entry.sha256) {
        result.add(entry);
        continue;
      }
      final stored = await _hymnals.read(entry.id);
      if (stored == null) {
        result.add(entry);
        continue;
      }
      final fileId = await _api.uploadBytes(
        accessToken: accessToken,
        name: importedFileName(entry.id),
        bytes: stored.content,
      );
      result.add(entry.copyWith(contentFileId: fileId, updatedAt: _clock()));
    }
    return result;
  }

  /// Renames installed books that were renamed on another device and not
  /// here. Returns their new snapshots.
  Future<Map<String, InstalledBookSnapshot>> _applyRemoteRenames(
    List<HymnLibraryEntry> merged,
    Map<String, ({HymnalInfo info, String? sha256})> installed,
    Map<String, InstalledBookSnapshot>? baseline,
  ) async {
    final renamed = <String, InstalledBookSnapshot>{};
    for (final entry in merged) {
      final book = installed[entry.id];
      if (entry.removed || book == null) continue;
      if (entry.title == book.info.title &&
          _short(entry.shortTitle) == _short(book.info.shortTitle)) {
        continue;
      }
      final info = await _repository.rename(
        entry.id,
        title: entry.title,
        shortTitle: entry.shortTitle ?? '',
      );
      renamed[entry.id] = _snapshot(info, book.sha256);
    }
    return renamed;
  }

  static HymnLibraryEntry? _entryFor(
    HymnalInfo info,
    String? sha256,
    int updatedAt,
  ) => switch (info.sourceKind) {
    HymnalSourceKind.repository when info.repoId != null => HymnLibraryEntry(
      id: info.id,
      kind: HymnLibraryEntryKind.repository,
      title: info.title,
      shortTitle: _short(info.shortTitle),
      repoId: info.repoId,
      repoUrl: info.repoUrl,
      updatedAt: updatedAt,
    ),
    HymnalSourceKind.imported => HymnLibraryEntry(
      id: info.id,
      kind: HymnLibraryEntryKind.imported,
      title: info.title,
      shortTitle: _short(info.shortTitle),
      sha256: sha256,
      updatedAt: updatedAt,
    ),
    _ => null,
  };

  /// No short title and an empty one are the same thing.
  static String? _short(String? value) =>
      value == null || value.isEmpty ? null : value;

  static InstalledBookSnapshot _snapshot(HymnalInfo info, String? sha256) =>
      (title: info.title, shortTitle: info.shortTitle, sha256: sha256);
}
