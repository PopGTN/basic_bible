import 'package:basic_bible/src/features/sync/data/drive_app_data_file_api.dart';
import 'package:basic_bible/src/features/sync/data/settings_merge_engine.dart';
import 'package:basic_bible/src/features/sync/data/settings_sync_store.dart';
import 'package:basic_bible/src/features/sync/models/settings_sync_codec.dart';

/// One settings sync pass (#103) against `settings.sync` in the Drive
/// appDataFolder.
///
/// Like the prayer list, an unchanged state costs one lookup: when nothing
/// changed on this device since the last sync and the cloud file's digest
/// still matches the baseline, nothing is downloaded.
class SettingsSyncRepository {
  SettingsSyncRepository({
    required SettingsSyncStore store,
    required Future<String> Function() accessToken,
    required DriveAppDataFileApi api,
    int Function()? clock,
  }) : _store = store,
       _accessToken = accessToken,
       _api = api,
       _clock = clock ?? (() => DateTime.now().millisecondsSinceEpoch);

  final SettingsSyncStore _store;
  final Future<String> Function() _accessToken;
  final DriveAppDataFileApi _api;
  final int Function() _clock;

  static const fileName = AppDataFiles.settings;

  /// Returns the keys whose value on this device changed (their in-app
  /// state must be reloaded).
  Future<Set<String>> syncOnce() async {
    final token = await _accessToken();
    final file = await _api.find(token, fileName);
    final baseline = _store.readBaseline();
    final local = _store.readLocalValues();

    final unchangedHere =
        baseline != null &&
        local.keys.every((key) => !_store.differsFromBaseline(key));
    if (unchangedHere &&
        file != null &&
        file.digest == contentDigest(encodeSettingsDoc(baseline))) {
      return const {};
    }

    var remote = const <String, SettingEntry>{};
    if (file != null) {
      remote =
          decodeSettingsDoc(
            await _api.download(token, file.fileId),
            allowedKeys: _store.keys,
          ) ??
          (throw const FormatException(
            'The settings file in Google Drive is not readable.',
          ));
    }

    final result = mergeSettings(
      local: local,
      baseline: baseline,
      localChanges: _store.readLocalChanges(),
      remote: remote,
      fallbackNow: _clock(),
    );
    final mergedDoc = encodeSettingsDoc(result.merged);

    if (file == null || file.digest != contentDigest(mergedDoc)) {
      await _api.upload(
        accessToken: token,
        name: fileName,
        content: mergedDoc,
        existingFileId: file?.fileId,
      );
    }

    // Baseline first: the change tracker compares against it, so the values
    // written next are seen as synced, not as new local edits.
    await _store.writeBaseline(result.merged);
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
    return applied;
  }
}
