import 'package:basic_bible/src/features/memory/data/memory_stores.dart';
import 'package:basic_bible/src/features/memory/data/memory_sync.dart';
import 'package:basic_bible/src/features/memory/models/memory_progress.dart';
import 'package:basic_bible/src/features/memory/models/memory_verse.dart';
import 'package:basic_bible/src/features/sync/data/app_data_sync.dart';
import 'package:basic_bible/src/features/sync/data/drive_app_data_file_api.dart';
import 'package:basic_bible/src/features/sync/models/sync_choices.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../sync/fake_app_data_drive.dart';

var time = 1000;
int clock() => time += 10;

MemoryVerse john316({List<String> tags = const ['Love']}) => MemoryVerse(
  id: 'v1',
  bookId: 'JHN',
  lines: const [
    MemoryVerseLine(chapter: 3, verse: 16, text: 'For God so loved the world'),
  ],
  translationId: 'kjv',
  tags: tags,
  createdAt: 5,
  updatedAt: clock(),
);

/// One device: its own preferences and stores, sharing the fake Drive.
class _Device {
  _Device._(this.verses, this.progress, this.activity, this.runner);

  static Future<_Device> create(FakeAppDataDrive drive, String id) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final verses = MemoryVerseStore(prefs, clock: clock);
    final progress = MemoryProgressStore(prefs, clock: clock);
    final activity = MemoryActivityStore(prefs, clock: clock, newId: () => id);
    final runner = AppDataSyncRunner(
      accessToken: () async => 'token',
      api: drive,
      documents: memoryDocumentSyncs(
        api: drive,
        verses: verses,
        progress: progress,
        activity: activity,
        clock: clock,
      ),
    );
    return _Device._(verses, progress, activity, runner);
  }

  final MemoryVerseStore verses;
  final MemoryProgressStore progress;
  final MemoryActivityStore activity;
  final AppDataSyncRunner runner;

  Future<void> pass() => runner.syncAll(only: {SyncDataType.memoryVerses});
}

const today = (year: 2026, month: 12, day: 10);

void main() {
  test('three files, none of which notes sync would mistake for a note', () {
    for (final name in [
      AppDataFiles.memoryVerses,
      AppDataFiles.memoryProgress,
      AppDataFiles.memoryActivity,
    ]) {
      expect(name.endsWith('.json'), isFalse);
    }
  });

  test('nothing saved creates no files', () async {
    final drive = FakeAppDataDrive();
    final phone = await _Device.create(drive, 'phone');
    await phone.pass();
    expect(drive.contents, isEmpty);
    expect(drive.uploads, 0);
  });

  test('a new device receives passages, progress and practice', () async {
    final drive = FakeAppDataDrive();
    final phone = await _Device.create(drive, 'phone');
    await phone.verses.put(john316());
    await phone.progress.put(
      const MemoryProgress(verseId: 'v1', level: 2, updatedAt: 2000),
    );
    await phone.activity.record(today, xp: 12, exercises: 2);
    await phone.pass();
    expect(drive.contents.keys, {
      AppDataFiles.memoryVerses,
      AppDataFiles.memoryProgress,
      AppDataFiles.memoryActivity,
    });

    final tablet = await _Device.create(drive, 'tablet');
    await tablet.pass();
    expect(tablet.verses.live().single.text, 'For God so loved the world');
    expect(tablet.progress.byVerse()['v1']!.level, 2);
    expect(tablet.activity.readAll().single.xp, 12);
  });

  test('a tag edit on one device and a game on another both survive', () async {
    final drive = FakeAppDataDrive();
    final phone = await _Device.create(drive, 'phone');
    await phone.verses.put(john316());
    await phone.pass();
    final tablet = await _Device.create(drive, 'tablet');
    await tablet.pass();

    // Offline: the phone retags, the tablet plays.
    await phone.verses.put(
      phone.verses.live().single.copyWith(
        tags: ['Love', 'Gospel'],
        updatedAt: clock(),
      ),
    );
    await tablet.progress.put(
      MemoryProgress(verseId: 'v1', level: 1, reviews: 1, updatedAt: clock()),
    );
    await tablet.activity.record(today, xp: 7, exercises: 1);
    await phone.activity.record(today, xp: 5, exercises: 1);

    await phone.pass();
    await tablet.pass();
    await phone.pass();

    for (final device in [phone, tablet]) {
      expect(device.verses.live().single.tags, ['Love', 'Gospel']);
      expect(device.progress.byVerse()['v1']!.level, 1);
      // Each device's practice counts: the day's XP is the sum.
      expect(
        device.activity.readAll().fold<int>(0, (sum, r) => sum + r.xp),
        12,
      );
    }
  });

  test('a removal reaches the other device as a tombstone', () async {
    final drive = FakeAppDataDrive();
    final phone = await _Device.create(drive, 'phone');
    await phone.verses.put(john316());
    await phone.pass();
    final tablet = await _Device.create(drive, 'tablet');
    await tablet.pass();

    await phone.verses.put(phone.verses.live().single.tombstone(clock()));
    await phone.pass();
    await tablet.pass();
    expect(tablet.verses.live(), isEmpty);
    expect(tablet.verses.readAll().single.deleted, isTrue);
    expect(tablet.verses.readAll().single.lines, isEmpty);
  });

  test('an unchanged game costs only the lookup', () async {
    final drive = FakeAppDataDrive();
    final phone = await _Device.create(drive, 'phone');
    await phone.verses.put(john316());
    await phone.activity.record(today, xp: 3);
    await phone.pass();
    drive.resetCounts();
    await phone.pass();
    expect((drive.lookups, drive.downloads, drive.uploads), (1, 0, 0));
  });

  test('turned off, memory verses make no network call', () async {
    final drive = FakeAppDataDrive();
    final phone = await _Device.create(drive, 'phone');
    await phone.verses.put(john316());
    await phone.runner.syncAll(only: {SyncDataType.notes});
    expect(drive.lookups, 0);
  });
}
