import 'package:basic_bible/src/features/verse_of_day/application/verse_of_day_view_model.dart';
import 'package:basic_bible/src/features/verse_of_day/data/verse_of_day_schedule.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Verse of the Day list', () {
    test('has one valid reference for each of the 366 calendar dates', () {
      expect(kVerseOfTheDayReferences, hasLength(366));
      for (final reference in kVerseOfTheDayReferences) {
        final entry = VerseOfDayEntry.parse(reference);
        expect(entry.chapter, greaterThan(0), reason: reference);
        expect(entry.lastVerse, greaterThanOrEqualTo(entry.firstVerse));
      }
    });

    test('never repeats a verse, even inside a range', () {
      final seen = <String>{};
      for (final reference in kVerseOfTheDayReferences) {
        final entry = VerseOfDayEntry.parse(reference);
        for (var v = entry.firstVerse; v <= entry.lastVerse; v++) {
          final key = '${entry.bookId} ${entry.chapter}:$v';
          expect(seen.add(key), isTrue, reason: 'repeated: $key');
        }
      }
    });

    test('maps calendar dates to positions, with February 29 included', () {
      expect(verseDayIndex(1, 1), 0);
      expect(verseDayIndex(2, 29), 59);
      expect(verseDayIndex(3, 1), 60);
      expect(verseDayIndex(12, 31), 365);
      expect(() => verseDayIndex(2, 30), throwsRangeError);
      expect(() => verseDayIndex(13, 1), throwsRangeError);
    });

    test('some dates are chosen on purpose', () {
      expect(verseForDate(1, 1).toString(), '2CO 5:17');
      expect(verseForDate(9, 1).toString(), 'MAT 18:20');
      expect(verseForDate(12, 25).toString(), 'LUK 2:11');
      // One-chapter books are stored without a chapter number.
      final jude = verseForDate(11, 30);
      expect(jude.bookId, 'JUD');
      expect(jude.chapter, 1);
      expect(jude.firstVerse, 24);
      expect(jude.lastVerse, 25);
    });

    test('rejects a malformed reference', () {
      expect(() => VerseOfDayEntry.parse('John 3:16'), throwsFormatException);
    });
  });

  group('timeUntilNextLocalDay', () {
    test('counts to the next local midnight', () {
      expect(
        timeUntilNextLocalDay(DateTime(2026, 7, 1, 23, 59, 59)),
        const Duration(seconds: 1),
      );
      expect(
        timeUntilNextLocalDay(DateTime(2026, 7, 1)),
        const Duration(days: 1),
      );
    });

    test('rolls over month and year ends', () {
      expect(
        timeUntilNextLocalDay(DateTime(2026, 12, 31, 12)),
        const Duration(hours: 12),
      );
      expect(
        timeUntilNextLocalDay(DateTime(2028, 2, 28, 18)),
        const Duration(hours: 6),
      );
    });
  });
}
