/// SharedPreferences keys under which the main reader saves where it is.
/// Shared by the reader and reading-position sync so they cannot drift.
abstract final class ReaderPositionKeys {
  static const book = 'bible_book';
  static const chapter = 'bible_chapter';
  static const verse = 'bible_verse';

  /// Same as `TranslationNotifier.storageKey('bible')`.
  static const translation = 'bible_translation';
}
