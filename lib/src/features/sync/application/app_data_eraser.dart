import 'dart:math';

import 'package:basic_bible/src/features/hymns/application/view_models/hymnal_library_view_models.dart';
import 'package:basic_bible/src/features/hymns/application/view_models/hymnal_view_models.dart';
import 'package:basic_bible/src/features/memory/application/view_models/memory_view_models.dart';
import 'package:basic_bible/src/features/prayer/application/prayer_providers.dart';
import 'package:basic_bible/src/features/reader/application/view_models/reader_session_view_models.dart';
import 'package:basic_bible/src/features/settings/application/synced_settings.dart';
import 'package:basic_bible/src/features/sync/application/view_models/app_data_sync_view_models.dart';
import 'package:basic_bible/src/features/sync/application/view_models/sync_choices_view_models.dart';
import 'package:basic_bible/src/features/sync/application/view_models/sync_view_models.dart';
import 'package:basic_bible/src/features/sync/data/drive_app_data_file_api.dart';
import 'package:basic_bible/src/features/sync/models/sync_choices.dart';
import 'package:basic_bible/src/models/bible_models.dart';
import 'package:basic_bible/src/services/app_database.dart';
import 'package:basic_bible/src/services/shared_preferences_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Where "Delete your data" deletes.
enum DeleteWhere {
  /// This device only; the Google Drive copy stays.
  device,

  /// The Google Drive copy only; this device keeps its data.
  drive,

  /// Both.
  both;

  bool get onDevice => this != drive;
  bool get onDrive => this != device;
}

/// The kinds of data "Delete your data" offers. Imported hymn book files go
/// with hymn books.
final deletableDataTypes = [
  for (final type in SyncDataType.values)
    if (type != SyncDataType.importedHymnBooks) type,
];

/// Deletes the user's data per kind, on this device, in their Google Drive,
/// or both.
///
/// Deleting on one side only turns syncing of those kinds off on this
/// device; otherwise the next sync would simply copy them back from the
/// other side. Deleting on both sides leaves sync as it is.
class AppDataEraser {
  AppDataEraser(this._ref);

  final Ref _ref;

  /// Parallel Drive deletes; polite with Drive's per-user rate limits.
  static const _maxConcurrentDeletes = 4;

  Future<void> erase(Set<SyncDataType> types, DeleteWhere where) async {
    if (types.isEmpty) return;
    // Before deleting, so an automatic sync that starts meanwhile already
    // leaves these kinds alone instead of copying them straight back.
    if (where != DeleteWhere.both) {
      await _ref.read(syncChoicesProvider.notifier).turnOff({
        ...types,
        if (types.contains(SyncDataType.hymnBooks))
          SyncDataType.importedHymnBooks,
      });
    }
    // Drive first: if it fails (offline), nothing on the device is lost.
    if (where.onDrive) await _eraseFromDrive(types);
    if (where.onDevice) {
      for (final type in types) {
        await _eraseOnDevice(type);
      }
    }
  }

  Future<void> _eraseOnDevice(SyncDataType type) async {
    switch (type) {
      case SyncDataType.notes:
        await _ref.read(appDatabaseProvider).deleteAllUserAnnotations();
      case SyncDataType.prayerList:
        await _ref.read(prayerListRepositoryProvider).clear();
        await _ref.read(prayerActivityStoreProvider).clear();
        _ref.read(prayerListProvider.notifier).reload();
      case SyncDataType.memoryVerses:
        await _ref.read(memoryVerseStoreProvider).clear();
        await _ref.read(memoryProgressStoreProvider).clear();
        await _ref.read(memoryActivityStoreProvider).clear();
        _ref
          ..invalidate(memoryVersesProvider)
          ..invalidate(memoryProgressProvider)
          ..invalidate(memoryActivityProvider);
      case SyncDataType.settings:
        final prefs = _ref.read(sharedPreferencesProvider);
        for (final setting in syncedSettings) {
          await prefs.remove(setting.key);
          setting.reload(_ref, prefs);
        }
      case SyncDataType.readingPosition:
        await _ref
            .read(currentReferenceProvider.notifier)
            .setReference(
              const BibleReference(bookId: 'GEN', chapter: 1),
              focusVerse: false,
            );
        // After the move above, which the change tracker stamps: without a
        // stamp there is no position to sync.
        await _ref.read(readingPositionStoreProvider).clear();
        _ref.read(readingPositionOfferProvider.notifier).state = null;
      case SyncDataType.hymnFavorites:
        await _ref.read(hymnFavoritesStoreProvider).clear();
        _ref.invalidate(hymnFavoritesProvider);
      case SyncDataType.hymnBooks || SyncDataType.importedHymnBooks:
        await _ref.read(hymnalRepositoryProvider).deleteAllInstalled();
        // Otherwise the next sync would read the missing books as removed
        // here and take them off the account's list everywhere.
        await _ref.read(hymnLibrarySyncStoreProvider).clear();
        _ref
          ..invalidate(hymnalListProvider)
          ..invalidate(currentHymnalProvider)
          ..invalidate(hymnBooksFromOtherDevicesProvider);
    }
  }

  Future<void> _eraseFromDrive(Set<SyncDataType> types) async {
    final token = await _ref.read(googleAuthServiceProvider).getAccessToken();
    final api = _ref.read(driveAppDataFileApiProvider);
    final fileIds = <String>[];

    if (types.contains(SyncDataType.notes)) {
      final notes = await _ref.read(driveNotesApiProvider).listNoteFiles(token);
      fileIds.addAll(notes.map((file) => file.fileId));
    }
    final names = {for (final type in types) ..._fileNames(type)};
    if (names.isNotEmpty) {
      final found = await api.findAll(token, names);
      fileIds.addAll(found.values.map((file) => file.fileId));
    }
    if (types.contains(SyncDataType.hymnBooks)) {
      fileIds.addAll(
        await api.listIdsWithPrefix(token, AppDataFiles.importedHymnalPrefix),
      );
    }

    var next = 0;
    Future<void> worker() async {
      while (next < fileIds.length) {
        await api.delete(token, fileIds[next++]);
      }
    }

    await Future.wait([
      for (var i = 0; i < min(_maxConcurrentDeletes, fileIds.length); i++)
        worker(),
    ]);

    // The account's book list on this device came from Drive; keeping it
    // would upload it straight back on the next sync.
    if (types.contains(SyncDataType.hymnBooks)) {
      await _ref.read(hymnLibrarySyncStoreProvider).clear();
      _ref.invalidate(hymnBooksFromOtherDevicesProvider);
    }
  }

  /// The whole-document files of [type] (notes are one file per note).
  static List<String> _fileNames(SyncDataType type) => switch (type) {
    SyncDataType.notes => const [],
    SyncDataType.prayerList => const [AppDataFiles.prayerList],
    SyncDataType.memoryVerses => const [
      AppDataFiles.memoryVerses,
      AppDataFiles.memoryProgress,
      AppDataFiles.memoryActivity,
    ],
    SyncDataType.settings => const [AppDataFiles.settings],
    SyncDataType.readingPosition => const [AppDataFiles.readingPosition],
    SyncDataType.hymnFavorites => const [AppDataFiles.hymnFavorites],
    SyncDataType.hymnBooks ||
    SyncDataType.importedHymnBooks => const [AppDataFiles.hymnLibrary],
  };
}

/// Resets the main reader's position, which split view scopes, so Riverpod
/// requires the dependency to be declared.
final appDataEraserProvider = Provider<AppDataEraser>(
  AppDataEraser.new,
  dependencies: [currentReferenceProvider],
);
