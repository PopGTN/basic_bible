import 'package:basic_bible/src/models/bible_models.dart';
import 'package:flutter_test/flutter_test.dart';

BibleReference _mrk(int chapter, int verse) =>
    BibleReference(bookId: 'MRK', chapter: chapter, verse: verse);

void main() {
  test('fromVerses merges runs within a chapter, in reading order', () {
    final focus = VerseFocus.fromVerses([
      _mrk(13, 12),
      _mrk(13, 11),
      _mrk(13, 11), // duplicate
      _mrk(13, 14),
      _mrk(12, 44),
      _mrk(13, 1),
    ])!;

    expect(focus.ranges, [
      BibleReferenceRange.single(_mrk(12, 44)),
      BibleReferenceRange.single(_mrk(13, 1)),
      BibleReferenceRange(start: _mrk(13, 11), endVerse: 12),
      BibleReferenceRange.single(_mrk(13, 14)),
    ]);
    expect(focus.start, _mrk(12, 44));
    expect(focus.isSingleVerse, isFalse);
  });

  test('contains checks the book and every range', () {
    final focus = VerseFocus.fromVerses([
      _mrk(13, 11),
      _mrk(13, 12),
      _mrk(13, 20),
    ])!;
    expect(focus.contains('MRK', 13, 11), isTrue);
    expect(focus.contains('MRK', 13, 12), isTrue);
    expect(focus.contains('MRK', 13, 13), isFalse);
    expect(focus.contains('MRK', 13, 20), isTrue);
    expect(focus.contains('MAT', 13, 11), isFalse);
  });

  test('fromVerses keeps only the first book and ignores chapter refs', () {
    final focus = VerseFocus.fromVerses([
      const BibleReference(bookId: 'MRK', chapter: 1),
      _mrk(1, 1),
      const BibleReference(bookId: 'LUK', chapter: 1, verse: 1),
    ])!;
    expect(focus.isSingleVerse, isTrue);
    expect(focus.bookId, 'MRK');
    expect(VerseFocus.fromVerses(const []), isNull);
  });
}
