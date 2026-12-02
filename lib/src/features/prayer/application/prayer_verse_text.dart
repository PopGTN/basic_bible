import 'package:basic_bible/src/features/prayer/models/prayer_item.dart';
import 'package:basic_bible/src/utils/reference_range_parser.dart';
import 'package:basic_bible/src/utils/reference_utils.dart';

/// Reads what the user typed ("John 3:16", "Ps 23:1-6", "Psalm 23") with
/// the reader's own reference parser. Only the first passage is kept, and
/// only within one chapter (a prayer holds one passage). Null when nothing
/// is recognised.
PrayerVerse? parsePrayerVerse(String input) {
  final range = parseReferenceRangeList(input.trim()).firstOrNull;
  if (range == null) return null;
  final start = range.start;
  final end = range.endVerse;
  return PrayerVerse(
    bookId: start.bookId,
    chapter: start.chapter,
    verse: start.verse,
    endVerse:
        start.verse != null &&
            end != null &&
            range.endChapter == start.chapter &&
            end > start.verse!
        ? end
        : null,
  );
}

/// "John 3:16–18", in the app's book-name style.
String prayerVerseLabel(PrayerVerse verse) {
  final book = displayBookNameForReference(const [], verse.bookId);
  final start = verse.verse;
  if (start == null) return chapterReferenceLabel(book, verse.chapter);
  final end = verse.endVerse;
  return '$book ${verse.chapter}:$start${end == null ? '' : '–$end'}';
}
