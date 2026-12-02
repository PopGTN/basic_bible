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
/// One instance is shared (a provider) by the change tracker and the sync,
/// so both are cached in memory: checking whether an edit is real costs no
/// JSON decoding.
class SettingsSyncStore {
  SettingsSyncStore(this._prefs, {required this.keys});

  static const baselineKey = 'settings_sync_baseline';
  static const localChangesKey = 'settings_sync_local_changes';

  /// Edits closer together than this keep the first stamp instead of
  /// rewriting it, so dragging a slider does not write to disk on every
  /// tick. The stamp is only used to order edits across devices, where a
  /// couple of seconds do not matter.
  static const _stampCoalescing = Duration(seconds: 2);

  final SharedPreferences _prefs;
  final Set<String> keys;

  Map<String, SettingEntry>? _baseline;
  bool _baselineLoaded = false;
  Map<String, int>? _localChanges;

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
  ///
  /// Mirrors the cloud file, so it can also hold settings this app version
  /// does not know (synced by a newer version); they are only carried along.
  Map<String, SettingEntry>? readBaseline() {
    if (!_baselineLoaded) {
      _baselineLoaded = true;
      final raw = _prefs.getString(baselineKey);
      _baseline = raw == null
          ? null
          : switch (decodeSettingsDoc(raw)) {
              SettingsSyncDocEntries(:final entries) => entries,
              _ => null, // unreadable: behave like a first sync
            };
    }
    return _baseline;
  }

  Future<void> writeBaseline(Map<String, SettingEntry> baseline) {
    _baseline = Map.unmodifiable(baseline);
    _baselineLoaded = true;
    return _prefs.setString(baselineKey, encodeSettingsDoc(baseline));
  }

  Map<String, int> readLocalChanges() => _localChanges ??= _loadLocalChanges();

  Map<String, int> _loadLocalChanges() {
    try {
      final decoded = jsonDecode(_prefs.getString(localChangesKey) ?? '{}');
      return {
        for (final MapEntry(:key, :value) in (decoded as Map).entries)
          if (key is String && value is int) key: value,
      };
    } on Object {
      return {};
    }
  }

  Future<void> _writeLocalChanges(Map<String, int> changes) {
    _localChanges = Map.unmodifiable(changes);
    return _prefs.setString(localChangesKey, jsonEncode(changes));
  }

  /// Whether [key]'s saved value differs from the baseline, i.e. is a real
  /// edit on this device rather than a value a sync just applied.
  bool differsFromBaseline(String key) {
    final current = _prefs.get(key);
    if (current == null) return false;
    final base = readBaseline()?[key];
    return base == null || !settingValuesEqual(base.value, current);
  }

  /// Whether any synced setting was edited here since the last sync.
  bool get hasLocalEdits => keys.any(differsFromBaseline);

  /// Records that [key] was changed on this device at [at].
  Future<void> recordLocalChange(String key, int at) async {
    final changes = readLocalChanges();
    final previous = changes[key];
    if (previous != null &&
        at - previous < _stampCoalescing.inMilliseconds &&
        at >= previous) {
      return;
    }
    await _writeLocalChanges({...changes, key: at});
  }

  /// Drops change records for settings that now match [baseline]. Records
  /// for settings edited again while the sync was running are kept, so the
  /// next pass uploads them.
  Future<void> clearSettledChanges(Map<String, SettingEntry> baseline) async {
    final changes = readLocalChanges();
    if (changes.isEmpty) return;
    final local = readLocalValues();
    final remaining = {
      for (final MapEntry(:key, :value) in changes.entries)
        if (!settingValuesEqual(local[key], baseline[key]?.value)) key: value,
    };
    if (remaining.length != changes.length) {
      await _writeLocalChanges(remaining);
    }
  }
}
