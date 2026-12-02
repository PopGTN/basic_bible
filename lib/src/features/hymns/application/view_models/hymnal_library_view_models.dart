import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:basic_bible/src/features/sync/application/view_models/sync_choices_view_models.dart';
import 'package:basic_bible/src/features/sync/application/view_models/sync_view_models.dart';
import 'package:basic_bible/src/features/sync/models/sync_choices.dart';

import '../../data/hymnal_json_codec.dart' show HymnalFormatException;
import '../../data/hymnal_repository.dart';
import '../../models/content_repository.dart';
import '../../models/hymn_library_entry.dart';
import '../../models/hymnal.dart';
import 'hymnal_view_models.dart';

/// Tells the hymn library sync that the installed books changed. The sync
/// itself works out what changed, so this only schedules it.
void _libraryChanged(Ref ref) =>
    ref.read(localChangeSyncTriggerProvider(SyncDataType.hymnBooks)).schedule();

/// The user's repositories (official first).
final contentReposProvider =
    NotifierProvider<ContentReposNotifier, List<ContentRepository>>(
      ContentReposNotifier.new,
    );

class ContentReposNotifier extends Notifier<List<ContentRepository>> {
  @override
  List<ContentRepository> build() =>
      ref.read(contentRepoServiceProvider).loadRepositories();

  /// Validates [url] by fetching its index; throws a user-readable error.
  Future<RepoIndex> probe(String url) =>
      ref.read(contentRepoServiceProvider).probe(url);

  Future<void> add(String url, RepoIndex index) async {
    await ref.read(contentRepoServiceProvider).addRepository(url, index);
    _reload();
  }

  /// Removes the repository and every book installed from it.
  Future<void> remove(ContentRepository repo) async {
    await ref.read(contentRepoServiceProvider).removeRepository(repo.id);
    await ref.read(hymnalRepositoryProvider).removeAllFromRepository(repo.id);
    _afterLibraryChange();
    _reload();
    _libraryChanged(ref);
  }

  /// The repository at [url], adding it first if it is not on this device
  /// (books synced from another device name their repository by address).
  Future<ContentRepository> ensure(String url) async {
    final service = ref.read(contentRepoServiceProvider);
    final existing = state.where((r) => r.url == url).firstOrNull;
    if (existing != null) {
      if (existing.enabled) return existing;
      await service.setEnabled(existing.id, true);
      _reload();
      return state.firstWhere((r) => r.id == existing.id);
    }
    final repo = await service.addRepository(url, await service.probe(url));
    _reload();
    return repo;
  }

  Future<void> setEnabled(ContentRepository repo, bool enabled) async {
    await ref.read(contentRepoServiceProvider).setEnabled(repo.id, enabled);
    _reload();
  }

  void refresh() => ref.invalidate(repoIndexesProvider);

  void _reload() {
    state = ref.read(contentRepoServiceProvider).loadRepositories();
    ref.invalidate(repoIndexesProvider);
  }

  void _afterLibraryChange() {
    ref.invalidate(hymnalListProvider);
    ref.invalidate(currentHymnalProvider);
  }
}

/// One enabled repository's index, or why it couldn't be loaded.
typedef RepoIndexResult = ({
  ContentRepository repo,
  RepoIndex? index,
  String? error,
});

/// Indexes of all enabled repositories. Loading them also applies takedowns:
/// installed books a repository has withdrawn are deleted.
final repoIndexesProvider = FutureProvider<List<RepoIndexResult>>((ref) async {
  final service = ref.watch(contentRepoServiceProvider);
  final repository = ref.watch(hymnalRepositoryProvider);
  final repos = ref.watch(contentReposProvider).where((r) => r.enabled);
  final results = await Future.wait([
    for (final repo in repos)
      service
          .fetchIndex(repo)
          .then<RepoIndexResult>(
            (index) => (repo: repo, index: index, error: null),
          )
          .catchError((Object e) => (repo: repo, index: null, error: '$e')),
  ]);
  var removedAny = false;
  for (final result in results) {
    final index = result.index;
    if (index == null) continue;
    final removed = await repository.removeWithdrawn(
      result.repo.id,
      index.withdrawn,
    );
    removedAny = removedAny || removed.isNotEmpty;
  }
  if (removedAny) {
    ref.invalidate(hymnalListProvider);
    ref.invalidate(currentHymnalProvider);
  }
  return results;
});

/// Downloads in progress, keyed by installed id (`repoId/entryId`), with
/// a 0–1 fraction or null when the size is unknown.
final hymnalInstallsProvider =
    NotifierProvider<HymnalInstallsNotifier, Map<String, double?>>(
      HymnalInstallsNotifier.new,
    );

class HymnalInstallsNotifier extends Notifier<Map<String, double?>> {
  @override
  Map<String, double?> build() => const {};

  Future<HymnalInfo> install(
    ContentRepository repo,
    RepoHymnalEntry entry,
  ) async {
    final key = '${repo.id}/${entry.id}';
    state = {...state, key: null};
    // Rebuild the library at most once per whole percent, not once per
    // network chunk.
    var lastPercent = -1;
    try {
      final info = await ref
          .read(hymnalRepositoryProvider)
          .installFromRepository(
            repo,
            entry,
            onProgress: (received, total) {
              if (total == null || total == 0) return;
              final percent = (received * 100) ~/ total;
              if (percent == lastPercent) return;
              lastPercent = percent;
              state = {...state, key: received / total};
            },
          );
      ref.invalidate(hymnalListProvider);
      _libraryChanged(ref);
      return info;
    } finally {
      state = {...state}..remove(key);
    }
  }

  /// Installs a book from the user's other devices: a repository book from
  /// its repository (added first if needed), an imported book from the
  /// user's own Google Drive.
  Future<HymnalInfo> installFromOtherDevice(HymnLibraryEntry entry) async {
    switch (entry.kind) {
      case HymnLibraryEntryKind.repository:
        final repo = await ref
            .read(contentReposProvider.notifier)
            .ensure(entry.repoUrl!);
        final index = await ref
            .read(contentRepoServiceProvider)
            .fetchIndex(repo, forceRefresh: true);
        final item = index.hymnals
            .where((h) => h.id == entry.repoEntryId)
            .firstOrNull;
        if (item == null || index.withdrawn.contains(item.id)) {
          throw HymnalFormatException(
            '"${entry.title}" is no longer offered by its repository.',
          );
        }
        return install(repo, item);
      case HymnLibraryEntryKind.imported:
        state = {...state, entry.id: null};
        try {
          final token = await ref
              .read(googleAuthServiceProvider)
              .getAccessToken();
          final bytes = await ref
              .read(hymnLibrarySyncRepositoryProvider)
              .downloadImportedFile(token, entry);
          final info = await ref
              .read(hymnalRepositoryProvider)
              .installSyncedImport(
                id: entry.id,
                title: entry.title,
                shortTitle: entry.shortTitle,
                content: bytes,
                sha256: entry.sha256,
              );
          _afterChange(info.id);
          return info;
        } finally {
          state = {...state}..remove(entry.id);
        }
    }
  }

  /// Takes a book off the list offered from other devices, everywhere.
  Future<void> dismissFromOtherDevices(HymnLibraryEntry entry) async {
    // Its synced file is nobody's any more; best effort, the list entry
    // goes either way.
    if (entry.contentFileId case final fileId?) {
      try {
        final token = await ref
            .read(googleAuthServiceProvider)
            .getAccessToken();
        await ref.read(driveAppDataFileApiProvider).delete(token, fileId);
      } on Object {
        // Offline or signed out: an unreferenced file costs only storage.
      }
    }
    await ref.read(hymnLibrarySyncStoreProvider).markRemoved(entry.id);
    ref.invalidate(hymnBooksFromOtherDevicesProvider);
    _libraryChanged(ref);
  }

  /// Checks a picked file; nothing is saved until [completeImport].
  Future<PreparedHymnalImport> prepareImport(
    Uint8List bytes,
    String fileName,
  ) => ref
      .read(hymnalRepositoryProvider)
      .prepareImport(bytes, fileName: fileName);

  Future<HymnalInfo> completeImport(
    PreparedHymnalImport prepared, {
    required String title,
    String? shortTitle,
  }) async {
    final info = await ref
        .read(hymnalRepositoryProvider)
        .completeImport(prepared, title: title, shortTitle: shortTitle);
    _afterChange(info.id);
    return info;
  }

  Future<HymnalInfo> rename(
    HymnalInfo book, {
    required String title,
    String? shortTitle,
  }) async {
    final info = await ref
        .read(hymnalRepositoryProvider)
        .rename(book.id, title: title, shortTitle: shortTitle);
    _afterChange(info.id);
    return info;
  }

  void _afterChange(String id) {
    ref.invalidate(hymnalListProvider);
    _libraryChanged(ref);
    if (ref.read(selectedHymnalIdProvider) == id) {
      ref.invalidate(currentHymnalProvider);
    }
  }

  Future<void> delete(HymnalInfo info) async {
    await ref.read(hymnalRepositoryProvider).delete(info.id);
    ref.invalidate(hymnalListProvider);
    ref.invalidate(currentHymnalProvider);
    _libraryChanged(ref);
  }
}

/// Books on the account's hymn book list (synced from the user's other
/// devices) that are not installed here and can be: repository books, and
/// imported books whose file was synced. Empty when hymn books do not sync.
final FutureProvider<List<HymnLibraryEntry>> hymnBooksFromOtherDevicesProvider =
    FutureProvider<List<HymnLibraryEntry>>((ref) async {
      if (!ref.watch(syncChoicesProvider).isOn(SyncDataType.hymnBooks) ||
          !ref.watch(syncControllerProvider.select((s) => s.isSignedIn))) {
        return const [];
      }
      final installed = {
        for (final info in await ref.watch(hymnalListProvider.future)) info.id,
      };
      return [
        for (final entry
            in ref.read(hymnLibrarySyncStoreProvider).readAccount())
          if (!entry.removed &&
              !installed.contains(entry.id) &&
              (entry.kind == HymnLibraryEntryKind.repository ||
                  entry.contentFileId != null))
            entry,
      ]..sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
    });
