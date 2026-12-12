import 'dart:convert';

import 'package:basic_bible/src/features/memory/models/memory_activity.dart';
import 'package:basic_bible/src/features/memory/models/memory_days.dart';
import 'package:basic_bible/src/features/memory/models/memory_progress.dart';
import 'package:basic_bible/src/features/memory/models/memory_verse.dart';
import 'package:flutter_test/flutter_test.dart';

MemoryVerse verse({
  String id = 'a',
  List<MemoryVerseLine>? lines,
  List<String> tags = const [],
}) => MemoryVerse(
  id: id,
  bookId: 'JHN',
  lines:
      lines ??
      const [MemoryVerseLine(chapter: 3, verse: 16, text: 'For God so loved')],
  translationId: 'kjv',
  translationName: 'King James Version',
  tags: tags,
  createdAt: 10,
  updatedAt: 20,
);

void main() {
  group('MemoryVerse', () {
    test('round-trips through JSON, keeping fields it does not know', () {
      final json = verse(tags: ['Love']).toJson()
        ..['audio'] = {'url': 'x'}
        ..['zz'] = 1;
      final parsed = MemoryVerse.tryParse(jsonEncode(json))!;
      expect(parsed.tags, ['Love']);
      expect(parsed.unknownFields, {
        'audio': {'url': 'x'},
        'zz': 1,
      });
      expect(jsonEncode(parsed.toJson()), jsonEncode(json));
    });

    test('rejects damaged records but keeps tombstones without text', () {
      expect(MemoryVerse.tryFromJson({'id': 'a'}), isNull);
      expect(MemoryVerse.tryFromJson(verse(lines: const []).toJson()), isNull);
      final tombstone = verse().tombstone(30);
      final parsed = MemoryVerse.tryFromJson(tombstone.toJson())!;
      expect(parsed.deleted, isTrue);
      expect(parsed.lines, isEmpty);
      expect(parsed.updatedAt, 30);
    });

    test('matches tags case-insensitively; no filter matches all', () {
      final v = verse(tags: ['Comfort', 'Psalms']);
      expect(v.hasAnyTag(const []), isTrue);
      expect(v.hasAnyTag(['comfort']), isTrue);
      expect(v.hasAnyTag(['Faith', 'PSALMS']), isTrue);
      expect(v.hasAnyTag(['Faith']), isFalse);
    });

    test('labels ranges, gaps and chapter changes', () {
      MemoryVerseLine l(int c, int v) =>
          MemoryVerseLine(chapter: c, verse: v, text: 'x');
      expect(memoryPassageLabel('John', [l(3, 16)]), 'John 3:16');
      expect(
        memoryPassageLabel('John', [l(3, 16), l(3, 17), l(3, 18)]),
        'John 3:16–18',
      );
      expect(memoryPassageLabel('John', [l(3, 16), l(3, 18)]), 'John 3:16, 18');
      expect(
        memoryPassageLabel('John', [l(3, 36), l(4, 1), l(4, 2)]),
        'John 3:36; 4:1–2',
      );
    });

    test('same passage ignores text and tags but not translation', () {
      final a = verse(id: 'a');
      final b = verse(id: 'b', tags: ['x']);
      expect(a.samePassageAs(b), isTrue);
      final c = MemoryVerse(
        id: 'c',
        bookId: 'JHN',
        lines: a.lines,
        translationId: 'asv',
        createdAt: 1,
        updatedAt: 1,
      );
      expect(a.samePassageAs(c), isFalse);
    });
  });

  group('MemoryProgress', () {
    test('round-trips and clamps a level from the future', () {
      final json = {
        'verse': 'a',
        'level': 99,
        'due': '2026-12-11',
        'reviews': 3,
        'lapses': 1,
        'updatedAt': 5,
        'deleted': false,
        'ease': 2.5,
      };
      final parsed = MemoryProgress.tryFromJson(json)!;
      expect(parsed.level, memoryMaxLevel);
      expect(parsed.dueDay, '2026-12-11');
      expect(parsed.unknownFields, {'ease': 2.5});
      expect(MemoryProgress.tryFromJson({'verse': 'a'}), isNull);
    });
  });

  group('days', () {
    test('keys sort as dates and parse back', () {
      const day = (year: 2026, month: 3, day: 9);
      expect(memoryDayKey(day), '2026-03-09');
      expect(parseMemoryDay('2026-03-09'), day);
      expect(parseMemoryDay('2026-13-01'), isNull);
      expect(parseMemoryDay('yesterday'), isNull);
      expect(
        memoryDaysBetween(day, addMemoryDays(day, 30)),
        30,
        reason: 'crosses a daylight-saving change in many zones',
      );
    });
  });

  group('activity and streak', () {
    MemoryActivityDay day(String key, {int xp = 10, String device = 'd1'}) =>
        MemoryActivityDay(day: key, deviceId: device, xp: xp, updatedAt: 1);
    const today = (year: 2026, month: 12, day: 10);

    test('XP of a day adds up every device', () {
      final activity = [
        day('2026-12-10', xp: 12),
        day('2026-12-10', xp: 5, device: 'd2'),
        day('2026-12-09', xp: 40),
      ];
      expect(memoryXpOn(activity, today), 17);
    });

    test('streak counts back from today', () {
      final streak = computeMemoryStreak([
        day('2026-12-10'),
        day('2026-12-09'),
        day('2026-12-08', device: 'd2'),
        day('2026-12-05'),
      ], today);
      expect(streak.current, 3);
      expect(streak.best, 3);
      expect(streak.practisedToday, isTrue);
    });

    test('a streak stays alive until today ends', () {
      final streak = computeMemoryStreak([
        day('2026-12-09'),
        day('2026-12-08'),
      ], today);
      expect(streak.current, 2);
      expect(streak.practisedToday, isFalse);
    });

    test('a missed day ends the streak but not the best', () {
      final streak = computeMemoryStreak([
        day('2026-12-08'),
        day('2026-12-07'),
        day('2026-12-06'),
        day('2026-12-01', xp: 0),
      ], today);
      expect(streak.current, 0);
      expect(streak.best, 3);
      expect(computeMemoryStreak(const [], today).current, 0);
    });

    test('records are keyed by day and device and survive JSON', () {
      final record = day('2026-12-10', device: 'phone');
      expect(record.key, '2026-12-10#phone');
      final parsed = MemoryActivityDay.tryParse(record.toJsonString())!;
      expect(parsed, record);
      expect(MemoryActivityDay.tryFromJson({'day': 'x'}), isNull);
    });
  });
}
