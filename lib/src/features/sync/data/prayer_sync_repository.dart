import 'package:basic_bible/src/features/prayer/data/prayer_list_repository.dart';
import 'package:basic_bible/src/features/prayer/models/prayer_item.dart';
import 'package:basic_bible/src/features/sync/data/app_data_sync.dart';
import 'package:basic_bible/src/features/sync/data/drive_app_data_file_api.dart';
import 'package:basic_bible/src/features/sync/data/prayer_merge_engine.dart';
import 'package:basic_bible/src/features/sync/models/prayer_sync_codec.dart';
import 'package:flutter/foundation.dart' show debugPrint;

/// Keeps the prayer list in sync as `prayer_list.sync`, one small file
/// holding the whole list (tombstones included).
///
/// A pass downloads only when the cloud file's digest differs from this
/// device's list, and uploads only when the merged list differs from the
/// cloud copy. A list that never had an entry never creates a file.
class PrayerSyncRepository implements AppDataDocumentSync {
  PrayerSyncRepository({
    required PrayerListRepository store,
    required DriveAppDataFileApi api,
    this.onChangedLocally,
    int Function()? clock,
  }) : _store = store,
       _api = api,
       _clock = clock ?? (() => DateTime.now().millisecondsSinceEpoch);

  final PrayerListRepository _store;
  final DriveAppDataFileApi _api;
  final int Function() _clock;

  /// Called when entries from another device were written to this one, so
  /// the screen can reload.
  final void Function()? onChangedLocally;

  @override
  String get fileName => AppDataFiles.prayerList;

  @override
  Future<void> sync(String accessToken, DriveAppDataFile? file) async {
    final local = _store.readAll();
    if (file == null && local.isEmpty) return; // nothing anywhere yet
    if (file != null &&
        file.digest == contentDigest(encodePrayerSyncDoc(local))) {
      return; // identical to the cloud copy
    }

    var remote = const <PrayerItem>[];
    if (file != null) {
      switch (decodePrayerSyncDoc(
        await _api.download(accessToken, file.fileId),
      )) {
        case PrayerSyncDocItems(:final items):
          remote = items;
        case PrayerSyncDocTooNew():
          // A newer app version owns this format; never overwrite it. This
          // device keeps its own list until the app is updated.
          debugPrint('Prayer list sync skipped: file needs a newer app.');
          return;
        case PrayerSyncDocCorrupt():
          // Replacing it is safe: every device still has its own entries
          // and merges them back in on its next pass. Failing instead would
          // fail (and retry) every sync forever.
          debugPrint('Prayer list in Drive was unreadable; replacing it.');
      }
    }

    final merged = mergePrayerLists(local, remote, now: _clock());
    final mergedDoc = encodePrayerSyncDoc(merged);
    // Also re-upload equal content whose digest stamp is missing or stale:
    // it costs one small request once and lets later passes skip the
    // download.
    if (file == null || file.digest != contentDigest(mergedDoc)) {
      await _api.upload(
        accessToken: accessToken,
        name: fileName,
        content: mergedDoc,
        existingFileId: file?.fileId,
      );
    }

    if (await _store.mergeIn(merged)) onChangedLocally?.call();
  }
}
