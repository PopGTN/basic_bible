import 'package:basic_bible/src/features/sync/data/settings_merge_engine.dart';
import 'package:basic_bible/src/features/sync/models/settings_sync_codec.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const now = 9000;

  SettingsMergeResult merge({
    Map<String, Object> local = const {},
    Map<String, SettingEntry>? baseline = const {},
    Map<String, int> changes = const {},
    Map<String, SettingEntry> remote = const {},
  }) => mergeSettings(
    local: local,
    baseline: baseline,
    localChanges: changes,
    remote: remote,
    fallbackNow: now,
  );

  test('first sync: the cloud wins over a new device\'s values', () {
    final result = merge(
      local: {'themeMode': 'light', 'reader_font_size': 18.0},
      baseline: null,
      changes: {'themeMode': 8000}, // e.g. a default written at first launch
      remote: {'themeMode': const SettingEntry('dark', 100)},
    );
    expect(result.toApplyLocally, {'themeMode': 'dark'});
    // Settings the cloud lacks are uploaded.
    expect(result.merged['reader_font_size']!.value, 18.0);
  });

  test('an edit made here since the last sync is uploaded', () {
    final result = merge(
      local: {'themeMode': 'dark'},
      baseline: {'themeMode': const SettingEntry('light', 100)},
      changes: {'themeMode': 500},
      remote: {'themeMode': const SettingEntry('light', 100)},
    );
    expect(result.toApplyLocally, isEmpty);
    expect(result.merged['themeMode'], const SettingEntry('dark', 500));
  });

  test('an edit from another device is applied here', () {
    final result = merge(
      local: {'themeMode': 'light'},
      baseline: {'themeMode': const SettingEntry('light', 100)},
      remote: {'themeMode': const SettingEntry('dark', 600)},
    );
    expect(result.toApplyLocally, {'themeMode': 'dark'});
  });

  test('both changed: the later edit wins, per setting', () {
    final baseline = {
      'themeMode': const SettingEntry('light', 100),
      'languageCode': const SettingEntry('en', 100),
    };
    final result = merge(
      local: {'themeMode': 'dark', 'languageCode': 'fr'},
      baseline: baseline,
      changes: {'themeMode': 700, 'languageCode': 300},
      remote: {
        'themeMode': const SettingEntry('blue', 500),
        'languageCode': const SettingEntry('de', 500),
      },
    );
    expect(result.merged['themeMode']!.value, 'dark'); // ours is newer
    expect(result.toApplyLocally, {'languageCode': 'de'}); // theirs is newer
  });

  test('a change with no recorded time counts as made now', () {
    final result = merge(
      local: {'themeMode': 'dark'},
      baseline: {'themeMode': const SettingEntry('light', 100)},
      remote: {'themeMode': const SettingEntry('blue', 5000)},
    );
    expect(result.merged['themeMode'], const SettingEntry('dark', now));
  });

  test('ties go to the cloud so devices converge', () {
    final result = merge(
      local: {'themeMode': 'dark'},
      baseline: {'themeMode': const SettingEntry('light', 100)},
      changes: {'themeMode': 500},
      remote: {'themeMode': const SettingEntry('blue', 500)},
    );
    expect(result.toApplyLocally, {'themeMode': 'blue'});
  });

  group('codec', () {
    const keys = {'a', 'b', 'c', 'd', 'e'};

    test('round trips every value type', () {
      final entries = {
        'a': const SettingEntry(true, 1),
        'b': const SettingEntry(3, 2),
        'c': const SettingEntry(16.0, 3),
        'd': const SettingEntry('dark', 4),
        'e': const SettingEntry(['x', 'y'], 5),
      };
      final decoded =
          (decodeSettingsDoc(encodeSettingsDoc(entries), allowedKeys: keys)
                  as SettingsSyncDocEntries)
              .entries;
      expect(decoded, entries);
      expect(decoded['c']!.value, isA<double>());
    });

    test('unknown keys and bad entries are skipped, bad files rejected', () {
      expect(
        decodeSettingsDoc('nope', allowedKeys: keys),
        isA<SettingsSyncDocCorrupt>(),
      );
      expect(
        decodeSettingsDoc('{"schema": 9}', allowedKeys: keys),
        isA<SettingsSyncDocTooNew>(),
      );
      final doc = decodeSettingsDoc(
        '{"settings":{"a":{"type":"bool","value":true,"changedAt":1},'
        '"zzz":{"type":"bool","value":true,"changedAt":1},'
        '"b":{"type":"int","value":"x","changedAt":1}}}',
        allowedKeys: keys,
      );
      expect((doc as SettingsSyncDocEntries).entries.keys, ['a']);
    });

    test('encoding is canonical (key order does not matter)', () {
      expect(
        encodeSettingsDoc({
          'a': const SettingEntry(true, 1),
          'b': const SettingEntry(2, 1),
        }),
        encodeSettingsDoc({
          'b': const SettingEntry(2, 1),
          'a': const SettingEntry(true, 1),
        }),
      );
    });
  });
}
