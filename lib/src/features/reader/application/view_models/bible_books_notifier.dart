import 'package:bible_parser_flutter/bible_parser_flutter.dart';
import 'package:basic_bible/src/features/library/data/app_bible_repository.dart';
import 'package:basic_bible/src/models/bible_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

/// Full-load notifier: holds the translation's books *on request*. For a
/// session-only read that is every verse; an installed translation is only
/// kept as its shell, its verses staying in its database.
///
/// The reader renders from the shell provider plus per-chapter hydration, so
/// nothing watches this state. It is used as the command object for
/// download / import / session-open / delete. It used to start a full load
/// (every verse of the Bible, ~1.2 s on a fast machine, several seconds and
/// the whole text in memory on a phone) as soon as anything read its
/// `.notifier`, and again on every translation switch. Now it only loads when
/// [loadBible] is called explicitly.
///
/// Uses [_loadGeneration] to discard stale async results when the requested
/// translation changes while a load is in progress.
/// Why a Bible failed to load. Kept as data (not a pre-written English
/// sentence) so the reader can show the message in the app's language.
enum BibleLoadFailure { parse, openForSession, importFile, load }

/// Error stored in the books state when loading fails for a known reason.
/// [toString] stays English for logs; the UI localizes by [kind].
class BibleLoadError implements Exception {
  const BibleLoadError(this.kind);

  final BibleLoadFailure kind;

  @override
  String toString() => switch (kind) {
    BibleLoadFailure.parse =>
      'There was an error parsing the Bible file. Please try a different translation or contact support.',
    BibleLoadFailure.openForSession =>
      'There was an error opening the Bible file for this session.',
    BibleLoadFailure.importFile =>
      'There was an error importing the Bible file. Please make sure the selected file is a valid XML Bible or exported SQLite translation database.',
    BibleLoadFailure.load =>
      'There was an error loading the Bible. Please try a different translation or contact support.',
  };
}

class BibleBooksNotifier extends StateNotifier<AsyncValue<List<BibleBook>>> {
  BibleBooksNotifier(
    this.repository,
    this._currentTranslationId, {
    required this.onResolvedTranslationChanged,
  }) : super(initialBibleBooksState(repository, _currentTranslationId));

  final AppBibleRepository repository;
  String _currentTranslationId;
  final Future<void> Function(String translationId, {bool persist})
  onResolvedTranslationChanged;
  int _loadGeneration = 0;

  // ---------------------------------------------------------------------------
  // Load
  // ---------------------------------------------------------------------------

  Future<void> loadBible({bool showLoading = true}) async {
    var requestedTranslationId = _currentTranslationId;
    final loadGeneration = ++_loadGeneration;
    if (showLoading || !state.hasValue) {
      state = const AsyncValue.loading();
    }

    try {
      List<BibleBook> books;

      try {
        books = await repository.loadBibleForReading(requestedTranslationId);
      } on BibleParserException catch (e, st) {
        if (mounted && loadGeneration == _loadGeneration) {
          state = AsyncValue.error(
            const BibleLoadError(BibleLoadFailure.parse),
            st,
          );
        }
        return;
      } catch (e) {
        // Local load failed — try resolving a fallback translation.
        final fallbackId = await repository.resolveReadableTranslationId(
          requestedTranslationId,
        );
        if (fallbackId == requestedTranslationId) rethrow;
        requestedTranslationId = fallbackId;
        _currentTranslationId = fallbackId;
        await onResolvedTranslationChanged(fallbackId, persist: false);
        books = await repository.loadBibleForReading(fallbackId);
      }

      if (mounted &&
          loadGeneration == _loadGeneration &&
          requestedTranslationId == _currentTranslationId) {
        state = AsyncValue.data(books);
      }
    } on BibleParserException catch (e, st) {
      if (mounted && loadGeneration == _loadGeneration) {
        state = AsyncValue.error(
          const BibleLoadError(BibleLoadFailure.parse),
          st,
        );
      }
    } catch (e, st) {
      if (mounted && loadGeneration == _loadGeneration) {
        state = AsyncValue.error(e, st);
      }
    }
  }

  Future<void> preloadCurrentTranslation() async {
    if (state.isLoading || state.hasValue) return;
    await loadBible(showLoading: false);
  }

  // ---------------------------------------------------------------------------
  // Translation switching
  // ---------------------------------------------------------------------------

  /// Tracks the current translation without loading it (see the class doc).
  Future<void> changeTranslation(String translationId) async {
    if (_currentTranslationId == translationId) return;
    _currentTranslationId = translationId;

    final inMemoryBooks = repository.peekLoadedTranslation(translationId);
    if (inMemoryBooks != null) {
      // FIX #1: explicitly activate the cached translation in the repository
      // so getBook() / getAllBooks() return the correct data after this switch.
      repository.activateLoadedTranslation(translationId);
      if (mounted) state = AsyncValue.data(inMemoryBooks);
    } else if (mounted) {
      state = const AsyncValue.loading();
    }
  }

  // ---------------------------------------------------------------------------
  // Download / import / session (background operations)
  // ---------------------------------------------------------------------------

  /// Downloads without blanking the reader. After this returns, call
  /// setTranslation() so changeTranslation() picks up the cached books.
  Future<void> downloadTranslation(
    String translationId, {
    DownloadProgressCallback? onProgress,
  }) => repository.downloadBible(translationId, onProgress: onProgress);

  // FIX #3: bump _loadGeneration so a concurrent loadBible() cannot overwrite
  // the result of openTranslationForSession after it completes.
  Future<void> openTranslationForSession(
    String translationId, {
    DownloadProgressCallback? onProgress,
  }) async {
    final loadGeneration = ++_loadGeneration;
    state = const AsyncValue.loading();

    try {
      final books = await repository.openTranslationForSession(
        translationId,
        onProgress: onProgress,
      );
      _currentTranslationId = translationId;
      if (mounted && loadGeneration == _loadGeneration) {
        state = AsyncValue.data(books);
      }
    } on BibleParserException catch (e, st) {
      if (mounted && loadGeneration == _loadGeneration) {
        state = AsyncValue.error(
          const BibleLoadError(BibleLoadFailure.openForSession),
          st,
        );
      }
    } catch (e, st) {
      if (mounted && loadGeneration == _loadGeneration) {
        state = AsyncValue.error(e, st);
      }
    }
  }

  // FIX #3: bump _loadGeneration on import operations too.
  Future<BibleTranslation> importTranslation(String filePath) async {
    final loadGeneration = ++_loadGeneration;
    state = const AsyncValue.loading();

    try {
      final translation = await repository.importBibleFromFile(filePath);
      _currentTranslationId = translation.id;
      final books = repository.getAllBooks();
      if (mounted && loadGeneration == _loadGeneration) {
        state = AsyncValue.data(books);
      }
      return translation;
    } on BibleParserException catch (e, st) {
      if (mounted && loadGeneration == _loadGeneration) {
        state = AsyncValue.error(
          const BibleLoadError(BibleLoadFailure.importFile),
          st,
        );
      }
      rethrow;
    } catch (e, st) {
      if (mounted && loadGeneration == _loadGeneration) {
        state = AsyncValue.error(e, st);
      }
      rethrow;
    }
  }

  Future<BibleImportDraft> prepareImportTranslation(String filePath) =>
      repository.prepareBibleImport(filePath);

  // FIX #3: bump _loadGeneration on prepared import too.
  Future<BibleTranslation> importPreparedTranslation(
    BibleImportRequest request,
  ) async {
    final loadGeneration = ++_loadGeneration;
    state = const AsyncValue.loading();

    try {
      final translation = await repository.importPreparedBible(request);
      _currentTranslationId = translation.id;
      final books = repository.getAllBooks();
      if (mounted && loadGeneration == _loadGeneration) {
        state = AsyncValue.data(books);
      }
      return translation;
    } on BibleParserException catch (e, st) {
      if (mounted && loadGeneration == _loadGeneration) {
        state = AsyncValue.error(
          const BibleLoadError(BibleLoadFailure.importFile),
          st,
        );
      }
      rethrow;
    } catch (e, st) {
      if (mounted && loadGeneration == _loadGeneration) {
        state = AsyncValue.error(e, st);
      }
      rethrow;
    }
  }

  // ---------------------------------------------------------------------------
  // Delete / remove
  // ---------------------------------------------------------------------------

  Future<void> deleteImportedTranslation(String translationId) async {
    await repository.deleteImportedTranslation(translationId);
    if (_currentTranslationId == translationId && mounted) {
      state = const AsyncValue.loading();
    }
  }

  Future<void> removeDownloadedTranslation(String translationId) async {
    await repository.removeDownloadedTranslation(translationId);
    if (_currentTranslationId == translationId && mounted) {
      state = const AsyncValue.loading();
    }
  }

  Future<void> clearAllTranslationCache() async {
    await repository.clearAllCache();
    if (mounted) {
      state = const AsyncValue.loading();
    }
  }
}

/// Returns a synchronous initial state if the translation is already in memory,
/// avoiding a flash of the loading indicator on provider creation.
AsyncValue<List<BibleBook>> initialBibleBooksState(
  AppBibleRepository repository,
  String translationId,
) {
  final books = repository.peekLoadedTranslation(translationId);
  if (books != null && books.isNotEmpty) return AsyncValue.data(books);
  return const AsyncValue.loading();
}
