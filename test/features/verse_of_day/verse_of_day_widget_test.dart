import 'dart:convert';

import 'package:basic_bible/src/features/verse_of_day/application/local_date_view_model.dart';
import 'package:basic_bible/src/features/verse_of_day/application/verse_of_day_view_model.dart';
import 'package:basic_bible/src/features/verse_of_day/application/verse_of_day_widget_sync.dart';
import 'package:basic_bible/src/features/verse_of_day/data/verse_of_day_schedule.dart';
import 'package:basic_bible/src/features/verse_of_day/data/verse_of_day_widget_payload.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeStore implements VerseOfDayWidgetStore {
  String? saved;
  int writes = 0;
  int refreshes = 0;

  @override
  Future<String?> readPayload() async => saved;

  @override
  Future<void> writePayload(String payload) async {
    saved = payload;
    writes++;
  }

  @override
  Future<void> refreshWidget() async => refreshes++;
}

VerseOfDay _verse(LocalDate date) {
  final entry = verseForDate(date.month, date.day);
  return VerseOfDay(
    entry: entry,
    translationId: 'kjv',
    bookName: entry.bookId,
    text: 'Text for ${date.month}/${date.day}',
  );
}

List<Map<String, dynamic>> _verses(String payload) =>
    (jsonDecode(payload)['verses'] as List).cast<Map<String, dynamic>>();

void main() {
  group('widget payload', () {
    test('pads the date key the way the native widget formats it', () {
      const verse = WidgetVerse(
        year: 2027,
        month: 1,
        day: 5,
        text: 't',
        reference: 'John 3:16',
        translation: 'KJV',
      );
      expect(verse.dateKey, '2027-01-05');
      final decoded = jsonDecode(encodeWidgetPayload([verse]));
      expect(decoded['version'], kWidgetPayloadVersion);
      expect(decoded['verses'], [
        {
          'date': '2027-01-05',
          'text': 't',
          'reference': 'John 3:16',
          'translation': 'KJV',
        },
      ]);
    });

    test('recognises the widget link in both of its forms', () {
      expect(
        isVerseOfDayLink(Uri.parse('basicbible://app/verse-of-the-day')),
        isTrue,
      );
      expect(isVerseOfDayLink(Uri.parse('/verse-of-the-day')), isTrue);
      expect(isVerseOfDayLink(Uri.parse('/home/verse-of-the-day')), isFalse);
      expect(isVerseOfDayLink(Uri.parse('basicbible://bible/JHN/3')), isFalse);
    });
  });

  group('VerseOfDayWidgetSync', () {
    late _FakeStore store;
    setUp(() => store = _FakeStore());

    test('writes a week of verses and refreshes the widget', () async {
      final sync = VerseOfDayWidgetSync(
        store: store,
        loadVerse: (date) async => _verse(date),
      );
      expect(await sync.sync((year: 2026, month: 12, day: 3)), isTrue);
      final verses = _verses(store.saved!);
      expect(verses.map((v) => v['date']), [
        '2026-12-03',
        '2026-12-04',
        '2026-12-05',
        '2026-12-06',
        '2026-12-07',
        '2026-12-08',
        '2026-12-09',
      ]);
      expect(verses.first['translation'], 'KJV');
      expect(store.refreshes, 1);
    });

    test('crosses year ends and leap days', () async {
      final sync = VerseOfDayWidgetSync(
        store: store,
        loadVerse: (date) async => _verse(date),
        days: 3,
      );
      await sync.sync((year: 2027, month: 12, day: 31));
      expect(_verses(store.saved!).map((v) => v['date']), [
        '2027-12-31',
        '2028-01-01',
        '2028-01-02',
      ]);
      await sync.sync((year: 2028, month: 2, day: 28));
      expect(_verses(store.saved!).map((v) => v['date']), [
        '2028-02-28',
        '2028-02-29',
        '2028-03-01',
      ]);
    });

    test('does not touch the widget when nothing changed', () async {
      final sync = VerseOfDayWidgetSync(
        store: store,
        loadVerse: (date) async => _verse(date),
      );
      const today = (year: 2026, month: 12, day: 3);
      await sync.sync(today);
      expect(await sync.sync(today), isFalse);
      expect(store.writes, 1);
      expect(store.refreshes, 1);
    });

    test(
      'skips days it cannot load and keeps the old data if none load',
      () async {
        final sync = VerseOfDayWidgetSync(
          store: store,
          loadVerse: (date) async => date.day.isEven ? null : _verse(date),
          days: 4,
        );
        await sync.sync((year: 2026, month: 12, day: 3));
        expect(_verses(store.saved!).map((v) => v['date']), [
          '2026-12-03',
          '2026-12-05',
        ]);

        final saved = store.saved;
        final none = VerseOfDayWidgetSync(
          store: store,
          loadVerse: (_) async => null,
        );
        expect(await none.sync((year: 2026, month: 12, day: 3)), isFalse);
        expect(store.saved, saved);
      },
    );

    test('never throws, even if loading or the platform fails', () async {
      final sync = VerseOfDayWidgetSync(
        store: store,
        loadVerse: (_) async => throw StateError('db closed'),
      );
      expect(await sync.sync((year: 2026, month: 12, day: 3)), isFalse);
      expect(store.writes, 0);
    });
  });
}
