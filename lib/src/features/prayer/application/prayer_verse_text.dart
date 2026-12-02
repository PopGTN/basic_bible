import 'package:basic_bible/src/features/prayer/models/prayer_item.dart';
import 'package:basic_bible/src/utils/reference_utils.dart';

/// "John 3:16–18", in the app's book-name style.
String prayerVerseLabel(PrayerVerse verse) {
  final book = displayBookNameForReference(const [], verse.bookId);
  final start = verse.verse;
  if (start == null) return chapterReferenceLabel(book, verse.chapter);
  final end = verse.endVerse;
  return '$book ${verse.chapter}:$start${end == null ? '' : '–$end'}';
}
