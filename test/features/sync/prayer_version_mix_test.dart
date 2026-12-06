import 'package:basic_bible/src/features/prayer/application/prayer_list_view_model.dart';
import 'package:basic_bible/src/features/prayer/data/prayer_list_repository.dart';
import 'package:basic_bible/src/features/prayer/models/prayer_item.dart';
import 'package:basic_bible/src/features/sync/data/drive_app_data_file_api.dart';
import 'package:basic_bible/src/features/sync/data/lww_document_sync.dart';
import 'package:basic_bible/src/features/sync/models/sync_choices.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_app_data_drive.dart';

/// How an app version from before prayer details read a prayer: title and
/// bookkeeping only, everything else silently dropped.
PrayerItem? _readAsOldVersion(Object? json) {
  final item = PrayerItem.tryFromJson(json);
  return item == null
      ? null
      : PrayerItem(
          id: item.id,
          title: item.title,
          createdAt: item.createdAt,
          updatedAt: item.updatedAt,
          deleted: item.deleted,
        );
}

void main() {
  late FakeAppDataDrive drive;
  var now = 1000;

  setUp(() {
    drive = FakeAppDataDrive();
    now = 1000;
  });

  Future<(PrayerListNotifier, LwwDocumentSync<PrayerItem>)> device({
    bool oldVersion = false,
  }) async {
    SharedPreferences.setMockInitialValues({});
    final repository = PrayerListRepository(
      await SharedPreferences.getInstance(),
      clock: () => now,
    );
    late final PrayerListNotifier list;
    final sync = LwwDocumentSync<PrayerItem>(
      fileName: AppDataFiles.prayerList,
      dataType: SyncDataType.prayerList,
      // The old app only knew schema 1.
      schema: oldVersion ? 1 : prayerSyncSchema,
      fromJson: oldVersion ? _readAsOldVersion : PrayerItem.tryFromJson,
      store: repository,
      api: drive,
      clock: () => now,
      onChangedLocally: () => list.reload(),
    );
    list = PrayerListNotifier(repository, clock: () => now);
    return (list, sync);
  }

  Future<void> pass(LwwDocumentSync<PrayerItem> sync) async =>
      sync.sync('token', await drive.find(AppDataFiles.prayerList));

  test('answered prayers reach the other device', () async {
    final (phone, phoneSync) = await device();
    final (tablet, tabletSync) = await device();
    final item = (await phone.add(title: 'New job'))!;
    await pass(phoneSync);
    await pass(tabletSync);

    now = 5000;
    await phone.markAnswered(item.id, note: 'Started Monday');
    await pass(phoneSync);
    await pass(tabletSync);

    expect(tablet.state.single.isAnswered, isTrue);
    expect(tablet.state.single.answerNote, 'Started Monday');
  });

  test('an older app version cannot strip answers from Drive', () async {
    final (phone, phoneSync) = await device();
    final (_, oldSync) = await device(oldVersion: true);
    final item = (await phone.add(title: 'New job'))!;
    now = 5000;
    await phone.markAnswered(item.id, note: 'Started Monday');
    await pass(phoneSync);

    // The old version sees a format newer than it knows and leaves the
    // file alone instead of rewriting it without the new fields.
    await pass(oldSync);
    await pass(phoneSync);

    expect(phone.state.single.isAnswered, isTrue);
    expect(drive.contents[AppDataFiles.prayerList], contains('answeredAt'));
  });
}
