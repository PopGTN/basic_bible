import 'package:basic_bible/src/features/reader/data/reader_position_keys.dart';
import 'package:basic_bible/src/models/bible_models.dart';
import 'package:basic_bible/src/services/shared_preferences_provider.dart';
import 'package:basic_bible/src/utils/reference_utils.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';

final currentTranslationProvider =
    StateNotifierProvider<TranslationNotifier, String>((ref) {
      return TranslationNotifier(ref.read(sharedPreferencesProvider));
    }, dependencies: const []);

final currentReferenceProvider =
    StateNotifierProvider<ReferenceNotifier, BibleReference>((ref) {
      return ReferenceNotifier(ref.read(sharedPreferencesProvider));
    }, dependencies: const []);

final visibleReaderReferenceProvider = StateProvider<BibleReference?>(
  (ref) => null,
  dependencies: const [],
);

/// [keyPrefix] names where the translation is saved: `bible` for the main
/// reader, another prefix for a second reading pane (split view, #84).
class TranslationNotifier extends StateNotifier<String> {
  TranslationNotifier(this._prefs, {this.keyPrefix = 'bible', String? fallback})
    // KJV remains the built-in default translation so the app has a guaranteed
    // local Bible available on first launch even before any remote catalog or
    // downloads are configured.
    : super(_prefs.getString(storageKey(keyPrefix)) ?? fallback ?? 'kjv');

  final SharedPreferences _prefs;
  final String keyPrefix;

  /// Where a reader with [keyPrefix] saves its translation.
  static String storageKey(String keyPrefix) => '${keyPrefix}_translation';

  Future<void> setTranslation(
    String translationId, {
    bool persist = true,
  }) async {
    state = translationId;
    if (persist) {
      await _prefs.setString(storageKey(keyPrefix), translationId);
    }
  }
}

/// Returns the reference the reader will actually show for [reference] in
/// [books], or null when [reference] is already displayable as-is.
///
/// The reader falls back to the first book (and the first chapter) when a
/// translation lacks the requested book/chapter — e.g. switching to an
/// NT-only translation while in Genesis. Without writing that fallback back
/// into [currentReferenceProvider], the reference bar kept naming the old
/// book while the page showed another (issue #46).
BibleReference? readerFallbackReference(
  List<BibleBook> books,
  BibleReference reference,
) {
  if (books.isEmpty) return null;

  final resolvedBook = resolveBookFromReference(books, reference.bookId);
  final book =
      resolvedBook ??
      books.firstWhere(
        (candidate) => candidate.chapters.isNotEmpty,
        orElse: () => books.first,
      );
  final hasChapter = book.chapters.any((c) => c.number == reference.chapter);
  if (resolvedBook != null && hasChapter) return null;
  if (book.chapters.isEmpty) return null;

  return BibleReference(
    bookId: book.id,
    chapter: hasChapter ? reference.chapter : book.chapters.first.number,
  );
}

/// ViewModel for the reader's current translation and location.
class ReferenceNotifier extends StateNotifier<BibleReference> {
  /// The main reader's location, saved across launches.
  ReferenceNotifier(SharedPreferences this._prefs)
    : super(
        BibleReference(
          bookId: _prefs.getString(ReaderPositionKeys.book) ?? 'GEN',
          chapter: _prefs.getInt(ReaderPositionKeys.chapter) ?? 1,
          verse: _prefs.getInt(ReaderPositionKeys.verse),
        ),
      );

  /// A location that starts at [initial] and is never saved (the split-view
  /// pane, which always opens at a chapter it is given).
  ReferenceNotifier.unsaved(super.initial) : _prefs = null;

  final SharedPreferences? _prefs;

  /// A verse the user just navigated to and has not been shown yet.
  ///
  /// The reader emphasises (dims around, scrolls to) a target verse only in
  /// response to that navigation. It used to infer this from `state.verse`,
  /// which is persisted and survives leaving the Bible tab, so the old verse
  /// was re-emphasised on every return and after every restart (issue #22).
  /// References restored from preferences therefore never carry a request.
  BibleReference? _pendingVerseFocus;

  /// The verses to emphasise for [_pendingVerseFocus].
  VerseFocus? _pendingFocus;

  /// Returns the verses to emphasise exactly once for [reference] after it
  /// was set with `focusVerse: true`; null otherwise (e.g. returning to the
  /// tab).
  VerseFocus? takeVerseFocus(BibleReference reference) {
    if (_pendingVerseFocus == null || _pendingVerseFocus != reference) {
      return null;
    }
    final focus = _pendingFocus;
    _pendingVerseFocus = null;
    _pendingFocus = null;
    return focus;
  }

  /// Whether a focus request was pending for [reference] (and consumes it).
  bool takeVerseFocusRequest(BibleReference reference) =>
      takeVerseFocus(reference) != null;

  /// Moves the reader to [reference]. When it names a verse, the reader will
  /// emphasise that verse once, or every verse of [focus] when given (a
  /// passage or shared selection that starts at [reference]); pass
  /// `focusVerse: false` for bookkeeping updates that only re-anchor the
  /// position (layout/translation switches).
  Future<void> setReference(
    BibleReference reference, {
    bool focusVerse = true,
    VerseFocus? focus,
  }) async {
    final verse = reference.verse;
    if (focusVerse && verse != null) {
      _pendingVerseFocus = reference;
      // A focus that doesn't include the target verse would dim the very
      // verse the reader scrolls to; fall back to that verse alone.
      _pendingFocus =
          focus != null &&
              focus.contains(reference.bookId, reference.chapter, verse)
          ? focus
          : VerseFocus.single(reference);
    } else {
      _pendingVerseFocus = null;
      _pendingFocus = null;
    }
    // Update in-memory state first so Riverpod listeners (and the reader's
    // didUpdateWidget) see the new reference immediately — in the same
    // event-loop turn as this call. SharedPreferences writes are persistence
    // only; the UI must not wait for disk I/O before navigating.
    state = reference;
    final prefs = _prefs;
    if (prefs == null) return;
    // Persist all three fields in parallel rather than sequentially.
    await Future.wait<bool>([
      prefs.setString(ReaderPositionKeys.book, reference.bookId),
      prefs.setInt(ReaderPositionKeys.chapter, reference.chapter),
      reference.verse != null
          ? prefs.setInt(ReaderPositionKeys.verse, reference.verse!)
          : prefs.remove(ReaderPositionKeys.verse),
    ]);
  }

  void goToNextChapter(List<BibleBook> books) => _step(books, 1);

  void goToPreviousChapter(List<BibleBook> books) => _step(books, -1);

  void _step(List<BibleBook> books, int direction) {
    final target = adjacentChapterReference(books, state, direction);
    if (target != null) setReference(target);
  }
}
