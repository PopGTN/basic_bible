import 'dart:convert';

import 'package:basic_bible/src/features/sync/models/settings_sync_codec.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Device-side bookkeeping for settings sync, kept in SharedPreferences next
/// to the settings themselves:
///
/// - the baseline: every synced setting as agreed at the last successful
///   sync (value and change time);
/// - local change times: when each setting was changed on this device since
///   then, recorded at edit time so the newest edit wins across devices.
///
/// [keys] is the set of settings that sync (see `syncedSettings`).
class SettingsSyncStore {
  SettingsSyncStore(this._prefs, {required this.keys});

  static const baselineKey = 'settings_sync_baseline';
  static const localChangesKey = 'settings_sync_local_changes';

  final SharedPreferences _prefs;
  final Set<String> keys;

  /// The synced settings' current values (unset ones absent).
  Map<String, Object> readLocalValues() => {
    for (final key in keys)
      if (_prefs.get(key) case final Object value) key: value,
  };

  Future<void> writeLocalValue(String key, Object value) => switch (value) {
    bool v => _prefs.setBool(key, v),
    int v => _prefs.setInt(key, v),
    double v => _prefs.setDouble(key, v),
    String v => _prefs.setString(key, v),
    List<String> v => _prefs.setStringList(key, v),
    _ => throw ArgumentError('Unsupported setting type ${value.runtimeType}'),
  };

  /// Null until the first successful settings sync on this device.
  Map<String, SettingEntry>? readBaseline() {
    final raw = _prefs.getString(baselineKey);
    return raw == null ? null : decodeSettingsDoc(raw, allowedKeys: keys);
  }

  Future<void> writeBaseline(Map<String, SettingEntry> baseline) =>
      _prefs.setString(baselineKey, encodeSettingsDoc(baseline));

  Map<String, int> readLocalChanges() {
    try {
      final decoded = jsonDecode(_prefs.getString(localChangesKey) ?? '{}');
      return {
        for (final MapEntry(:key, :value) in (decoded as Map).entries)
          if (key is String && value is int) key: value,
      };
    } catch (_) {
      return {};
    }
  }

  /// Whether [key]'s saved value differs from the baseline, i.e. is a real
  /// edit on this device rather than a value a sync just applied.
  bool differsFromBaseline(String key) {
    final current = _prefs.get(key);
    if (current == null) return false;
    final base = readBaseline()?[key];
    return base == null || !settingValuesEqual(base.value, current);
  }

  /// Records that [key] was changed on this device at [at].
  Future<void> recordLocalChange(String key, int at) async {
    final changes = readLocalChanges()..[key] = at;
    await _prefs.setString(localChangesKey, jsonEncode(changes));
  }

  /// Drops change records for settings that now match [baseline]. Records
  /// for settings edited again while the sync was running are kept, so the
  /// next pass uploads them.
  Future<void> clearSettledChanges(Map<String, SettingEntry> baseline) async {
    final local = readLocalValues();
    final remaining = {
      for (final MapEntry(:key, :value) in readLocalChanges().entries)
        if (!settingValuesEqual(local[key], baseline[key]?.value)) key: value,
    };
    await _prefs.setString(localChangesKey, jsonEncode(remaining));
  }
}
