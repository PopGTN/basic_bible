import 'package:basic_bible/src/features/prayer/data/prayer_list_repository.dart';
import 'package:basic_bible/src/features/prayer/models/prayer_item.dart';
import 'package:basic_bible/src/features/sync/data/drive_app_data_file_api.dart';
import 'package:basic_bible/src/features/sync/data/lww_document_sync.dart';
import 'package:basic_bible/src/features/sync/models/lww.dart';
import 'package:basic_bible/src/features/sync/models/sync_choices.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_app_data_drive.dart';

PrayerItem item(String id, String text, int created, {int? updated}) =>
    PrayerItem(
      id: id,
      title: text,
      createdAt: created,
      updatedAt: updated ?? created,
    );

const _file = AppDataFiles.prayerList;

List<PrayerItem> cloudItems(FakeAppDataDrive drive) =>
    (decodeLwwDoc<PrayerItem>(
              drive.contents[_file]!,
              schema: prayerSyncSchema,
              fromJson: PrayerItem.tryFromJson,
            )
            as LwwDocItems<PrayerItem>)
        .items;

void main() {
  const now = 5000000;
  late FakeAppDataDrive drive;
  late PrayerListRepository store;
  late LwwDocumentSync<PrayerItem> sync;
  late int localChanges;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    drive = FakeAppDataDrive();
    localChanges = 0;
    store = PrayerListRepository(
      await SharedPreferences.getInstance(),
      clock: () => now,
    );
    sync = LwwDocumentSync<PrayerItem>(
      fileName: _file,
      dataType: SyncDataType.prayerList,
      schema: prayerSyncSchema,
      fromJson: PrayerItem.tryFromJson,
      store: store,
      api: drive,
      onChangedLocally: () => localChanges++,
      clock: () => now,
    );
  });

  Future<void> pass() async => sync.sync('token', await drive.find(_file));

  test('first sync uploads the local list', () async {
    await store.writeAll([item('a', 'Mary', 1)]);
    await pass();
    expect(cloudItems(drive).single.title, 'Mary');
    expect(drive.downloads, 0);
  });

  test('an empty list never creates a file', () async {
    await pass();
    expect(drive.uploads, 0);
    expect(drive.contents, isEmpty);
  });

  test('a new device receives the list from Drive', () async {
    drive.put(_file, encodeLwwDoc(prayerSyncSchema, [item('a', 'Mary', 1)]));
    await pass();
    expect(store.readAll().single.title, 'Mary');
    expect(localChanges, 1);
    expect(drive.uploads, 0);
  });

  test('a file from before prayer details is upgraded once', () async {
    drive.put(_file, encodeLwwDoc(1, [item('a', 'Mary', 1)]));
    await pass();
    expect(store.readAll().single.title, 'Mary');
    // Rewritten with the current version, so app versions that would drop
    // the new fields now leave it alone…
    expect(drive.uploads, 1);
    expect(drive.contents[_file], contains('"schema":$prayerSyncSchema'));
    // …and only once.
    drive.resetCounts();
    await pass();
    expect((drive.downloads, drive.uploads), (0, 0));
  });

  test('both sides keep what only they had', () async {
    drive.put(_file, encodeLwwDoc(prayerSyncSchema, [item('a', 'Mary', 1)]));
    await store.writeAll([item('b', 'John', 2)]);
    await pass();
    expect(store.readAll().map((i) => i.title), ['Mary', 'John']);
    expect(cloudItems(drive).map((i) => i.title), ['Mary', 'John']);
  });

  test('a removal on one device reaches the other', () async {
    final live = item('a', 'Mary', 1);
    drive.put(
      _file,
      encodeLwwDoc(prayerSyncSchema, [
        live.copyWith(deleted: true, updatedAt: 10),
      ]),
    );
    await store.writeAll([live]);
    await pass();
    expect(store.readAll().single.deleted, isTrue);
  });

  test('an unchanged list costs nothing beyond the shared lookup', () async {
    await store.writeAll([item('a', 'Mary', 1)]);
    await pass();
    drive.resetCounts();
    await pass();
    expect((drive.lookups, drive.downloads, drive.uploads), (1, 0, 0));
    expect(localChanges, 0);
  });

  test('an unstamped cloud file is stamped once, then skipped', () async {
    drive.put(_file, encodeLwwDoc(prayerSyncSchema, [item('a', 'Mary', 1)]));
    drive.digests.remove(_file);
    await pass();
    drive.resetCounts();
    await pass();
    expect((drive.downloads, drive.uploads), (0, 0));
  });

  test('a corrupt cloud file is replaced instead of failing forever', () async {
    drive.put(_file, 'garbage');
    await store.writeAll([item('a', 'Mary', 1)]);
    await pass();
    expect(cloudItems(drive).single.title, 'Mary');
  });

  test('a file from a newer app version is never overwritten', () async {
    const newer = '{"schema": 99, "entries": []}';
    drive.put(_file, newer);
    await store.writeAll([item('a', 'Mary', 1)]);
    await pass();
    expect(drive.contents[_file], newer);
    expect(store.readAll().single.title, 'Mary');
  });

  test('prayers added while the sync runs are kept', () async {
    drive.put(_file, encodeLwwDoc(prayerSyncSchema, [item('a', 'Mary', 1)]));
    drive.afterDownload = () async {
      await store.writeAll([...store.readAll(), item('late', 'Late', 9)]);
    };
    await pass();
    expect(store.readAll().map((i) => i.id), containsAll(['a', 'late']));
  });
}
