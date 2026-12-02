import 'package:basic_bible/src/features/sync/data/drive_app_data_file_api.dart';
import 'package:basic_bible/src/features/sync/data/settings_sync_repository.dart';
import 'package:basic_bible/src/features/sync/data/settings_sync_store.dart';
import 'package:basic_bible/src/features/sync/models/settings_sync_codec.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_app_data_drive.dart';

const _keys = {'themeMode', 'languageCode', 'reader_font_size'};

/// One device: its own preferences, sharing [drive] with other devices.
class _Device {
  _Device(this.prefs, this.drive, {required int Function() clock})
    : store = SettingsSyncStore(prefs, keys: _keys) {
    sync = SettingsSyncRepository(
      store: store,
      api: drive,
      onApplied: (keys) => applied = keys,
      clock: clock,
    );
  }

  final FakeAppDataDrive drive;
  Set<String> applied = {};

  /// One pass, the way the runner does it; returns the keys applied here.
  Future<Set<String>> pass() async {
    applied = {};
    await sync.sync('token', await drive.find(AppDataFiles.settings));
    return applied;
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

    expect(await phone.pass(), isEmpty);

    final cloud =
        (decodeSettingsDoc(
                  drive.contents[AppDataFiles.settings]!,
                  allowedKeys: _keys,
                )
                as SettingsSyncDocEntries)
            .entries;
    expect(cloud.keys, ['themeMode']); // keys outside the list stay local
    expect(cloud['themeMode']!.value, 'dark');
  });

  test('a new device adopts the account settings', () async {
    drive.put(
      AppDataFiles.settings,
      encodeSettingsDoc({'themeMode': const SettingEntry('dark', 50)}),
    );
    final tablet = await device({'themeMode': 'light'});

    expect(await tablet.pass(), {'themeMode'});
    expect(tablet.prefs.getString('themeMode'), 'dark');
  });

  test('an edit reaches the other device, and the newest edit wins', () async {
    final phone = await device({'themeMode': 'light'});
    await phone.pass();
    // Second device (separate prefs instance, same Drive).
    SharedPreferences.setMockInitialValues({});
    final tablet = _Device(
      await SharedPreferences.getInstance(),
      drive,
      clock: clock,
    );
    await tablet.pass();
    expect(tablet.prefs.getString('themeMode'), 'light');

    await phone.edit('themeMode', 'dark', 2000);
    await phone.pass();
    expect(await tablet.pass(), {'themeMode'});
    expect(tablet.prefs.getString('themeMode'), 'dark');
  });

  test('settings from a newer app version survive an older device', () async {
    drive.put(
      AppDataFiles.settings,
      encodeSettingsDoc({
        'themeMode': const SettingEntry('dark', 50),
        'from_newer_version': const SettingEntry(true, 50),
      }),
    );
    final phone = await device({'themeMode': 'dark'});
    await phone.pass();
    await phone.edit('themeMode', 'light', 2000);

    expect(await phone.pass(), isEmpty);

    final cloud =
        (decodeSettingsDoc(drive.contents[AppDataFiles.settings]!)
                as SettingsSyncDocEntries)
            .entries;
    expect(cloud['themeMode']!.value, 'light');
    expect(cloud['from_newer_version']!.value, true);
    expect(phone.prefs.containsKey('from_newer_version'), isFalse);

    // And the carried-over key does not defeat the single-lookup fast path.
    drive.resetCounts();
    await phone.pass();
    expect((drive.lookups, drive.downloads, drive.uploads), (1, 0, 0));
  });

  test('an unchanged state costs a single lookup', () async {
    final phone = await device({'themeMode': 'dark'});
    await phone.pass();
    drive.resetCounts();

    await phone.pass();

    expect((drive.lookups, drive.downloads, drive.uploads), (1, 0, 0));
  });

  test(
    'a local edit after a sync is not mistaken for a synced value',
    () async {
      final phone = await device({'themeMode': 'light'});
      await phone.pass();
      await phone.edit('themeMode', 'dark', 3000);
      drive.resetCounts();

      await phone.pass();

      expect(drive.uploads, 1);
      expect(phone.store.readLocalChanges(), isEmpty);
    },
  );

  test('an edit made while the sync is running is kept', () async {
    drive.put(
      AppDataFiles.settings,
      encodeSettingsDoc({'themeMode': const SettingEntry('blue', 50)}),
    );
    final phone = await device({'themeMode': 'light'});
    drive.afterDownload = () => phone.edit('themeMode', 'dark', 4000);

    await phone.pass();

    expect(phone.prefs.getString('themeMode'), 'dark');
    // Still pending, so the next pass uploads it.
    expect(phone.store.readLocalChanges().keys, ['themeMode']);
  });

  test('a corrupt cloud file is replaced instead of failing forever', () async {
    drive.put(AppDataFiles.settings, 'garbage');
    final phone = await device({'themeMode': 'dark'});

    await phone.pass();
    expect(drive.contents[AppDataFiles.settings], contains('dark'));
  });

  test('a file from a newer app version is never overwritten', () async {
    const newer = '{"schema": 99}';
    drive.put(AppDataFiles.settings, newer);
    final phone = await device({'themeMode': 'dark'});

    await phone.pass();
    expect(drive.contents[AppDataFiles.settings], newer);
  });

  test('rapid edits (a slider) write one change stamp', () async {
    final phone = await device({'reader_font_size': 16.0});
    await phone.pass();
    await phone.edit('reader_font_size', 17.0, 5000);
    await phone.edit('reader_font_size', 18.0, 5300);
    await phone.edit('reader_font_size', 19.0, 5600);
    expect(phone.store.readLocalChanges(), {'reader_font_size': 5000});
  });

  test('a device that never had settings creates no file', () async {
    final phone = await device();
    await phone.pass();
    expect(drive.uploads, 0);
  });
}
