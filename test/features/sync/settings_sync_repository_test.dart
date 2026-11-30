import 'package:basic_bible/src/features/sync/data/settings_sync_repository.dart';
import 'package:basic_bible/src/features/sync/data/settings_sync_store.dart';
import 'package:basic_bible/src/features/sync/models/settings_sync_codec.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_app_data_drive.dart';

const _keys = {'themeMode', 'languageCode', 'reader_font_size'};

/// One device: its own preferences, sharing [drive] with other devices.
class _Device {
  _Device(this.prefs, FakeAppDataDrive drive, {required int Function() clock})
    : store = SettingsSyncStore(prefs, keys: _keys) {
    sync = SettingsSyncRepository(
      store: store,
      accessToken: () async => 'token',
      api: drive,
      clock: clock,
    );
  }

  final SharedPreferences prefs;
  final SettingsSyncStore store;
  late final SettingsSyncRepository sync;

  /// What the change tracker does when the user edits a setting.
  Future<void> edit(String key, Object value, int at) async {
    await store.writeLocalValue(key, value);
    if (store.differsFromBaseline(key)) await store.recordLocalChange(key, at);
  }
}

void main() {
  var time = 1000;
  int clock() => time;
  late FakeAppDataDrive drive;

  setUp(() => drive = FakeAppDataDrive());

  Future<_Device> device([Map<String, Object> values = const {}]) async {
    SharedPreferences.setMockInitialValues(values);
    return _Device(await SharedPreferences.getInstance(), drive, clock: clock);
  }

  test('the first device uploads its settings', () async {
    final phone = await device({'themeMode': 'dark', 'unsynced': true});

    expect(await phone.sync.syncOnce(), isEmpty);

    final cloud = decodeSettingsDoc(
      drive.contents[SettingsSyncRepository.fileName]!,
      allowedKeys: _keys,
    )!;
    expect(cloud.keys, ['themeMode']); // keys outside the list stay local
    expect(cloud['themeMode']!.value, 'dark');
  });

  test('a new device adopts the account settings', () async {
    drive.put(
      SettingsSyncRepository.fileName,
      encodeSettingsDoc({'themeMode': const SettingEntry('dark', 50)}),
    );
    final tablet = await device({'themeMode': 'light'});

    expect(await tablet.sync.syncOnce(), {'themeMode'});
    expect(tablet.prefs.getString('themeMode'), 'dark');
  });

  test('an edit reaches the other device, and the newest edit wins', () async {
    final phone = await device({'themeMode': 'light'});
    await phone.sync.syncOnce();
    // Second device (separate prefs instance, same Drive).
    SharedPreferences.setMockInitialValues({});
    final tablet = _Device(
      await SharedPreferences.getInstance(),
      drive,
      clock: clock,
    );
    await tablet.sync.syncOnce();
    expect(tablet.prefs.getString('themeMode'), 'light');

    await phone.edit('themeMode', 'dark', 2000);
    await phone.sync.syncOnce();
    expect(await tablet.sync.syncOnce(), {'themeMode'});
    expect(tablet.prefs.getString('themeMode'), 'dark');
  });

  test('an unchanged state costs a single lookup', () async {
    final phone = await device({'themeMode': 'dark'});
    await phone.sync.syncOnce();
    drive.resetCounts();

    await phone.sync.syncOnce();

    expect((drive.finds, drive.downloads, drive.uploads), (1, 0, 0));
  });

  test(
    'a local edit after a sync is not mistaken for a synced value',
    () async {
      final phone = await device({'themeMode': 'light'});
      await phone.sync.syncOnce();
      await phone.edit('themeMode', 'dark', 3000);
      drive.resetCounts();

      await phone.sync.syncOnce();

      expect(drive.uploads, 1);
      expect(phone.store.readLocalChanges(), isEmpty);
    },
  );

  test('an edit made while the sync is running is kept', () async {
    drive.put(
      SettingsSyncRepository.fileName,
      encodeSettingsDoc({'themeMode': const SettingEntry('blue', 50)}),
    );
    final phone = await device({'themeMode': 'light'});
    drive.afterDownload = () => phone.edit('themeMode', 'dark', 4000);

    await phone.sync.syncOnce();

    expect(phone.prefs.getString('themeMode'), 'dark');
    // Still pending, so the next pass uploads it.
    expect(phone.store.readLocalChanges().keys, ['themeMode']);
  });

  test('an unreadable cloud file is reported, not overwritten', () async {
    drive.put(SettingsSyncRepository.fileName, 'garbage');
    final phone = await device({'themeMode': 'dark'});

    await expectLater(phone.sync.syncOnce(), throwsFormatException);
    expect(drive.contents[SettingsSyncRepository.fileName], 'garbage');
  });
}
