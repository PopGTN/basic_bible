import 'package:basic_bible/src/features/prayer/data/prayer_list_repository.dart';
import 'package:basic_bible/src/features/prayer/models/prayer_item.dart';
import 'package:basic_bible/src/features/sync/data/prayer_sync_repository.dart';
import 'package:basic_bible/src/features/sync/models/prayer_sync_codec.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_app_data_drive.dart';

PrayerItem item(String id, String text, int created, {int? updated}) =>
    PrayerItem(
      id: id,
      text: text,
      createdAt: created,
      updatedAt: updated ?? created,
    );

void main() {
  const now = 5000000;
  late FakeAppDataDrive drive;
  late PrayerListRepository store;
  late PrayerSyncRepository sync;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    drive = FakeAppDataDrive();
    store = PrayerListRepository(
      await SharedPreferences.getInstance(),
      clock: () => now,
    );
    sync = PrayerSyncRepository(
      store: store,
      accessToken: () async => 'token',
      api: drive,
      clock: () => now,
    );
  });

  test('first sync uploads the local list', () async {
    await store.writeAll([item('a', 'Mary', 1)]);

    final summary = await sync.syncOnce();

    expect(summary.uploaded, isTrue);
    expect(
      decodePrayerSyncDoc(
        drive.contents[PrayerSyncRepository.fileName]!,
      )!.single.text,
      'Mary',
    );
    expect(drive.downloads, 0);
  });

  test('a new device receives the list from Drive', () async {
    drive.put(
      PrayerSyncRepository.fileName,
      encodePrayerSyncDoc([item('a', 'Mary', 1)]),
    );

    final summary = await sync.syncOnce();

    expect(summary.changedLocally, isTrue);
    expect(store.readAll().single.text, 'Mary');
    expect(summary.uploaded, isFalse);
  });

  test('both sides keep what only they had', () async {
    drive.put(
      PrayerSyncRepository.fileName,
      encodePrayerSyncDoc([item('a', 'Mary', 1)]),
    );
    await store.writeAll([item('b', 'John', 2)]);

    final summary = await sync.syncOnce();

    expect(store.readAll().map((i) => i.text), ['Mary', 'John']);
    expect(
      decodePrayerSyncDoc(
        drive.contents[PrayerSyncRepository.fileName]!,
      )!.map((i) => i.text),
      ['Mary', 'John'],
    );
    expect(summary.changedLocally, isTrue);
    expect(summary.uploaded, isTrue);
  });

  test('a removal on one device reaches the other', () async {
    final live = item('a', 'Mary', 1);
    drive.put(
      PrayerSyncRepository.fileName,
      encodePrayerSyncDoc([live.copyWith(deleted: true, updatedAt: 10)]),
    );
    await store.writeAll([live]);

    await sync.syncOnce();

    expect(store.readAll().single.deleted, isTrue);
  });

  test('an unchanged list costs a single lookup', () async {
    await store.writeAll([item('a', 'Mary', 1)]);
    await sync.syncOnce();
    drive.resetCounts();

    final summary = await sync.syncOnce();

    expect(drive.finds, 1);
    expect(drive.downloads, 0);
    expect(drive.uploads, 0);
    expect(summary.changedLocally, isFalse);
    expect(summary.uploaded, isFalse);
  });

  test('a local edit after a sync is uploaded next time', () async {
    await store.writeAll([item('a', 'Mary', 1)]);
    await sync.syncOnce();
    await store.writeAll([...store.readAll(), item('b', 'John', 2)]);

    await sync.syncOnce();

    expect(
      decodePrayerSyncDoc(
        drive.contents[PrayerSyncRepository.fileName]!,
      )!.length,
      2,
    );
  });

  test('an unreadable Drive file is never overwritten', () async {
    drive.put(PrayerSyncRepository.fileName, 'garbage');
    await store.writeAll([item('a', 'Mary', 1)]);

    await expectLater(sync.syncOnce(), throwsA(isA<FormatException>()));
    expect(drive.contents[PrayerSyncRepository.fileName], 'garbage');
    expect(drive.uploads, 0);
  });

  test('prayers added while the sync runs are kept', () async {
    drive.put(
      PrayerSyncRepository.fileName,
      encodePrayerSyncDoc([item('a', 'Mary', 1)]),
    );
    drive.afterDownload = () async {
      await store.writeAll([...store.readAll(), item('late', 'Late', 9)]);
    };

    await sync.syncOnce();

    expect(store.readAll().map((i) => i.id), containsAll(['a', 'late']));
  });
}
