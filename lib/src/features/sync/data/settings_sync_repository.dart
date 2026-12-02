import 'package:basic_bible/src/features/sync/data/app_data_sync.dart';
import 'package:basic_bible/src/features/sync/data/drive_app_data_file_api.dart';
import 'package:basic_bible/src/features/sync/models/sync_choices.dart';
import 'package:basic_bible/src/features/sync/data/settings_merge_engine.dart';
import 'package:basic_bible/src/features/sync/data/settings_sync_store.dart';
import 'package:basic_bible/src/features/sync/models/settings_sync_codec.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:basic_bible/src/services/trusted_clock.dart';

/// Keeps settings in sync (#103) as `settings.sync`.
///
/// When nothing was edited here since the last sync and the cloud file's
/// digest still matches the baseline, a pass does no work beyond the shared
/// lookup.
class SettingsSyncRepository implements AppDataDocumentSync {
  SettingsSyncRepository({
    required SettingsSyncStore store,
    required DriveAppDataFileApi api,
    this.onApplied,
    int Function()? clock,
  }) : _store = store,
       _api = api,
       _clock = clock ?? (() => TrustedClock.instance.nowMillis());

  final SettingsSyncStore _store;
  final DriveAppDataFileApi _api;
  final int Function() _clock;

  /// Called with the keys a pass wrote on this device, so the running app
  /// can show the new values.
  final void Function(Set<String> keys)? onApplied;

  @override
  String get fileName => AppDataFiles.settings;

  @override
  SyncDataType get dataType => SyncDataType.settings;

  @override
  Future<void> sync(String accessToken, DriveAppDataFile? file) async {
    final baseline = _store.readBaseline();
    if (baseline != null &&
        !_store.hasLocalEdits &&
        file?.digest == contentDigest(encodeSettingsDoc(baseline))) {
      return; // nothing changed on either side
    }

    // Snapshot before going to the network: anything that differs from it
    // afterwards was edited mid-pass and must not be overwritten below.
    final local = _store.readLocalValues();
    final remote = <String, SettingEntry>{};
    // Settings a newer app version syncs that this one does not know. They
    // go back to the cloud untouched: dropping them would delete them for
    // every device on the newer version.
    final unknownRemote = <String, SettingEntry>{};
    if (file != null) {
      final raw = await _api.download(accessToken, file.fileId);
      switch (decodeSettingsDoc(raw)) {
        case SettingsSyncDocEntries(:final entries):
          for (final MapEntry(:key, :value) in entries.entries) {
            (_store.keys.contains(key) ? remote : unknownRemote)[key] = value;
          }
        case SettingsSyncDocTooNew():
          // A newer app version owns this format; never overwrite it.
          debugPrint('Settings sync skipped: file needs a newer app.');
          return;
        case SettingsSyncDocCorrupt():
          // Replace it rather than fail every pass forever; each device
          // still has its own settings and merges them back in.
          debugPrint('Settings file in Drive was unreadable; replacing it.');
      }
    }

    final result = mergeSettings(
      local: local,
      baseline: baseline,
      localChanges: _store.readLocalChanges(),
      remote: remote,
      fallbackNow: _clock(),
    );
    final cloudEntries = {...unknownRemote, ...result.merged};
    final mergedDoc = encodeSettingsDoc(cloudEntries);
    if (cloudEntries.isNotEmpty &&
        (file == null || file.digest != contentDigest(mergedDoc))) {
      await _api.upload(
        accessToken: accessToken,
        name: fileName,
        content: mergedDoc,
        existingFileId: file?.fileId,
      );
    }

    // Baseline first: the change tracker compares against it, so the values
    // written next are seen as synced, not as new local edits.
    await _store.writeBaseline(cloudEntries);
    final current = _store.readLocalValues();
    final applied = <String>{};
    for (final MapEntry(:key, :value) in result.toApplyLocally.entries) {
      // Changed again while this pass was on the network: keep the user's
      // newer edit; it differs from the baseline, so the next pass sends it.
      if (!settingValuesEqual(current[key], local[key])) continue;
      await _store.writeLocalValue(key, value);
      applied.add(key);
    }
    await _store.clearSettledChanges(result.merged);
    if (applied.isNotEmpty) onApplied?.call(applied);
  }
}
