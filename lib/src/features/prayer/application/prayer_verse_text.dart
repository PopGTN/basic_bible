import 'package:basic_bible/src/features/prayer/models/prayer_item.dart';
import 'package:basic_bible/src/models/bible_models.dart';
import 'package:basic_bible/src/utils/reference_utils.dart';

/// "John 3:16–18", in the app's book-name style. Pass the translation's
/// [books] when available: books outside the standard list (Greek Esther,
/// say) are then named as the translation names them, not by their code.
String prayerVerseLabel(PrayerVerse verse, {List<BibleBook> books = const []}) {
  final book = displayBookNameForReference(books, verse.bookId);
  final start = verse.verse;
  if (start == null) return chapterReferenceLabel(book, verse.chapter);
  final end = verse.endVerse;
  return '$book ${verse.chapter}:$start${end == null ? '' : '–$end'}';
}
