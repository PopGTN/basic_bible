import 'package:basic_bible/src/features/library/data/app_bible_repository.dart';
import 'package:basic_bible/src/features/memory/models/memory_verse.dart';
import 'package:basic_bible/src/models/bible_models.dart';
import 'package:flutter/foundation.dart' show debugPrint;

/// Reads the text of the verses to memorize from a Bible on the device
/// (no network), the way the Verse of the Day does.
class MemoryPassageLoader {
  const MemoryPassageLoader(this._repository);

  final AppBibleRepository _repository;

  /// The lines for [references] (one book, any order) in [translationId],
  /// in reading order. Verses the translation lacks or leaves empty are
  /// skipped; null when it has none of them or cannot be read.
  Future<List<MemoryVerseLine>?> load(
    String translationId,
    List<BibleReference> references,
  ) async {
    final wanted = [
      for (final reference in references)
        if (reference.verse != null) reference,
    ]..sort(_byChapterAndVerse);
    if (wanted.isEmpty) return null;
    final chapters = <int, BibleChapter?>{};
    final lines = <MemoryVerseLine>[];
    try {
      for (final reference in wanted) {
        final chapter = chapters.containsKey(reference.chapter)
            ? chapters[reference.chapter]
            : chapters[reference.chapter] = await _repository.loadChapterVerses(
                translationId,
                reference.bookId,
                reference.chapter,
                // A one-off read: keep it out of the reader's cache.
                remember: false,
              );
        final verse = chapter?.verses
            .where((v) => v.number == reference.verse)
            .firstOrNull;
        final text = cleanMemoryLineText(verse?.text ?? '');
        if (text.isEmpty) continue;
        lines.add(
          MemoryVerseLine(
            chapter: reference.chapter,
            verse: reference.verse!,
            text: text,
          ),
        );
      }
    } catch (error) {
      // A missing or unreadable translation is not an error here: the
      // caller offers another one.
      debugPrint('Memory verses: $translationId unavailable: $error');
      return null;
    }
    return lines.isEmpty ? null : lines;
  }

  /// The verse numbers of one chapter, for "Through verse"; empty when the
  /// translation cannot be read.
  Future<List<int>> verseNumbers(
    String translationId,
    String bookId,
    int chapter,
  ) async {
    try {
      final loaded = await _repository.loadChapterVerses(
        translationId,
        bookId,
        chapter,
        remember: false,
      );
      return [
        for (final verse in loaded?.verses ?? const <BibleVerse>[])
          if (verse.text.trim().isNotEmpty) verse.number,
      ];
    } catch (_) {
      return const [];
    }
  }

  static int _byChapterAndVerse(BibleReference a, BibleReference b) {
    final byChapter = a.chapter.compareTo(b.chapter);
    return byChapter != 0 ? byChapter : a.verse!.compareTo(b.verse!);
  }
}

/// Verse text as stored: whitespace tidied, clipped to
/// [maxMemoryLineLength] characters.
String cleanMemoryLineText(String text) {
  final tidy = text.replaceAll(RegExp(r'\s+'), ' ').trim();
  final runes = tidy.runes;
  return runes.length <= maxMemoryLineLength
      ? tidy
      : String.fromCharCodes(runes.take(maxMemoryLineLength));
}
