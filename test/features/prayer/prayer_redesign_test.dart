import 'package:basic_bible/src/features/prayer/application/prayer_list_view_model.dart';
import 'package:basic_bible/src/features/prayer/application/prayer_reminder.dart';
import 'package:basic_bible/src/features/prayer/data/prayer_activity_store.dart';
import 'package:basic_bible/src/features/prayer/data/prayer_list_repository.dart';
import 'package:basic_bible/src/features/prayer/models/prayer_item.dart';
import 'package:flutter/material.dart' show TimeOfDay;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_10y.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

const _john316 = PrayerVerse(bookId: 'JHN', chapter: 3, verse: 16);

class _FakeScheduler implements PrayerReminderScheduler {
  bool allowed = true;
  TimeOfDay? scheduled;
  bool? askedPermission;
  int cancels = 0;

  @override
  bool get isSupported => true;

  @override
  Future<bool> scheduleDaily(
    TimeOfDay time,
    PrayerReminderText text, {
    bool askPermission = true,
  }) async {
    askedPermission = askPermission;
    if (!allowed) return false;
    scheduled = time;
    return true;
  }

  @override
  Future<void> cancel() async {
    cancels++;
    scheduled = null;
  }
}

const _text = (title: 't', body: 'b', channelName: 'c', openAction: 'o');

void main() {
  late SharedPreferences prefs;
  var now = 1000;
  var ids = 0;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    now = 1000;
    ids = 0;
  });

  PrayerListNotifier notifier() => PrayerListNotifier(
    PrayerListRepository(prefs, clock: () => now),
    clock: () => now,
    newId: () => 'p${ids++}',
  );

  group('PrayerItem', () {
    test('round trips every field', () {
      final item = PrayerItem(
        id: 'a',
        title: 'Mary',
        details: 'Surgery on Friday',
        verse: const PrayerVerse(
          bookId: 'PSA',
          chapter: 23,
          verse: 1,
          endVerse: 6,
        ),
        answeredAt: 9,
        answerNote: 'Went well',
        createdAt: 1,
        updatedAt: 9,
      );
      expect(PrayerItem.tryParse(item.toJsonString()), item);
    });

    test('reads prayers saved before titles and details existed', () {
      final item = PrayerItem.tryParse(
        '{"id":"a","text":"Mary","createdAt":1,"updatedAt":2,"deleted":false}',
      )!;
      expect(
        (item.title, item.details, item.verse, item.isAnswered),
        ('Mary', '', null, false),
      );
    });

    test('keeps fields from a newer app version', () {
      const raw =
          '{"id":"a","text":"Mary","createdAt":1,"updatedAt":2,'
          '"deleted":false,"mood":{"colour":"blue"}}';
      final item = PrayerItem.tryParse(raw)!;
      expect(item.toJson()['mood'], {'colour': 'blue'});
      // Comparing nested JSON by content, so a sync sees no change.
      expect(PrayerItem.tryParse(item.toJsonString()), item);
    });
  });

  group('PrayerListNotifier', () {
    test('adds with details and verse, and edits them', () async {
      final list = notifier();
      final item = await list.add(
        title: ' Mary ',
        details: ' Surgery ',
        verse: _john316,
      );
      expect(
        (item!.title, item.details, item.verse),
        ('Mary', 'Surgery', _john316),
      );

      now = 2000;
      expect(
        await list.edit(item.id, title: 'Mary', details: '', verse: null),
        isTrue,
      );
      expect((list.state.single.details, list.state.single.verse), ('', null));
      expect(list.state.single.updatedAt, 2000);

      expect(
        await list.edit(item.id, title: 'Mary', details: '', verse: null),
        isFalse,
        reason: 'nothing changed: no write, no sync',
      );
    });

    test('clips long text by characters, never splitting an emoji', () async {
      final list = notifier();
      final item = await list.add(
        title: '🙏' * (PrayerListRepository.maxTitleLength + 5),
      );
      expect(item!.title, '🙏' * PrayerListRepository.maxTitleLength);
    });

    test('answering keeps the date when only the note changes', () async {
      final list = notifier();
      final item = (await list.add(title: 'Job'))!;
      now = 5000;
      await list.markAnswered(item.id, note: 'Got the job');
      now = 9000;
      await list.markAnswered(item.id, note: 'Started Monday');
      expect(list.state.single.answeredAt, 5000);
      expect(list.state.single.answerNote, 'Started Monday');

      await list.markUnanswered(item.id);
      expect(list.state.single.isAnswered, isFalse);
      expect(list.state.single.answerNote, isEmpty);
    });
  });

  test('pray order: never prayed first, then least recently', () async {
    final list = notifier();
    final a = (await list.add(title: 'A'))!;
    final b = (await list.add(title: 'B'))!;
    final c = (await list.add(title: 'C'))!;
    final store = PrayerActivityStore(prefs);
    await store.recordPrayed(a.id, 50);
    await store.recordPrayed(b.id, 10);

    expect(store.prayingOrder(list.state).map((p) => p.title), ['C', 'B', 'A']);
    // Remembered across restarts.
    expect(PrayerActivityStore(prefs).prayingOrder([a, b, c]).first.title, 'C');
  });

  group('daily reminder', () {
    test('is off until enabled, then remembers its time', () async {
      final scheduler = _FakeScheduler();
      final reminder = PrayerReminderNotifier(prefs, scheduler);
      expect(reminder.state.enabled, isFalse);

      const seven = TimeOfDay(hour: 7, minute: 30);
      expect(await reminder.enable(_text, time: seven), isTrue);
      expect(scheduler.scheduled, seven);

      final reopened = PrayerReminderNotifier(prefs, _FakeScheduler());
      expect((reopened.state.enabled, reopened.state.time), (true, seven));

      await reminder.disable();
      expect((reminder.state.enabled, scheduler.cancels), (false, 1));
    });

    test('stays off when notifications are not allowed', () async {
      final scheduler = _FakeScheduler()..allowed = false;
      final reminder = PrayerReminderNotifier(prefs, scheduler);
      expect(await reminder.enable(_text), isFalse);
      expect(reminder.state.enabled, isFalse);
    });

    test('refreshing at app start never asks for permission', () async {
      final scheduler = _FakeScheduler();
      final reminder = PrayerReminderNotifier(prefs, scheduler);
      await reminder.enable(_text);
      expect(scheduler.askedPermission, isTrue);
      await reminder.refresh(_text);
      expect(scheduler.askedPermission, isFalse);
    });

    test('refreshing does nothing while it is off', () async {
      final scheduler = _FakeScheduler();
      await PrayerReminderNotifier(prefs, scheduler).refresh(_text);
      expect(scheduler.scheduled, isNull);
    });

    test('the next reminder is later today or tomorrow', () {
      tz_data.initializeTimeZones();
      final morning = tz.TZDateTime.utc(2026, 12, 1, 6);
      const eight = TimeOfDay(hour: 8, minute: 0);
      expect(nextOccurrence(morning, eight), tz.TZDateTime.utc(2026, 12, 1, 8));
      final evening = tz.TZDateTime.utc(2026, 12, 1, 20);
      expect(nextOccurrence(evening, eight), tz.TZDateTime.utc(2026, 12, 2, 8));

      // Clocks go back overnight: still 8:00 the next morning, not 7:00.
      final toronto = tz.getLocation('America/Toronto');
      final beforeChange = tz.TZDateTime(toronto, 2026, 10, 31, 20);
      final next = nextOccurrence(beforeChange, eight);
      expect((next.day, next.hour, next.minute), (1, 8, 0));
      // Month end rolls over too.
      final lastOfMonth = tz.TZDateTime.utc(2026, 12, 31, 20);
      expect(
        nextOccurrence(lastOfMonth, eight),
        tz.TZDateTime.utc(2027, 1, 1, 8),
      );
    });
  });
}
