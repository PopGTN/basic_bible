import 'package:basic_bible/src/features/sync/models/settings_sync_codec.dart';

class SettingsMergeResult {
  const SettingsMergeResult({
    required this.merged,
    required this.toApplyLocally,
  });

  /// The agreed value and change time of every setting. Becomes the new
  /// "last synced" baseline on this device and the content of the cloud
  /// file.
  final Map<String, SettingEntry> merged;

  /// Settings whose agreed value differs from this device (write to prefs).
  final Map<String, Object> toApplyLocally;
}

/// Three-way, per-setting merge. Pure: no I/O, no clock.
///
/// - [local]: values currently saved on this device (unset keys absent).
/// - [baseline]: what was agreed at this device's last successful sync, or
///   null if it has never synced.
/// - [localChanges]: when each setting was changed on this device (recorded
///   at edit time by the change tracker).
/// - [remote]: the cloud copy (empty if there is none yet).
///
/// A setting counts as changed here only if its value differs from the
/// baseline; its change time is then the recorded edit time ([fallbackNow]
/// if none was recorded). Otherwise it carries the baseline's time. The
/// newer change wins, per setting; on a tie the cloud wins, so devices
/// converge.
///
/// On the very first sync there is no baseline: the cloud wins every
/// setting it has, so a new device adopts the account's settings instead of
/// overwriting them with its defaults, and settings the cloud lacks are
/// uploaded.
SettingsMergeResult mergeSettings({
  required Map<String, Object> local,
  required Map<String, SettingEntry>? baseline,
  required Map<String, int> localChanges,
  required Map<String, SettingEntry> remote,
  required int fallbackNow,
}) {
  final merged = <String, SettingEntry>{};
  final toApply = <String, Object>{};

  for (final key in {...local.keys, ...remote.keys}) {
    final remoteEntry = remote[key];
    final localEntry = _localEntry(
      local[key],
      baseline,
      key,
      localChanges[key],
      fallbackNow,
    );

    final SettingEntry winner;
    if (localEntry == null) {
      winner = remoteEntry!;
    } else if (remoteEntry == null) {
      winner = localEntry;
    } else if (settingValuesEqual(localEntry.value, remoteEntry.value)) {
      winner = remoteEntry.changedAt >= localEntry.changedAt
          ? remoteEntry
          : localEntry;
    } else {
      winner = localEntry.changedAt > remoteEntry.changedAt
          ? localEntry
          : remoteEntry;
    }

    merged[key] = winner;
    if (!settingValuesEqual(local[key], winner.value)) {
      toApply[key] = winner.value;
    }
  }
  return SettingsMergeResult(merged: merged, toApplyLocally: toApply);
}

SettingEntry? _localEntry(
  Object? value,
  Map<String, SettingEntry>? baseline,
  String key,
  int? recordedChange,
  int fallbackNow,
) {
  if (value == null) return null;
  // First sync: the device's values only fill gaps in the cloud copy.
  if (baseline == null) return SettingEntry(value, 0);
  final base = baseline[key];
  if (base != null && settingValuesEqual(base.value, value)) return base;
  return SettingEntry(value, recordedChange ?? fallbackNow);
}
