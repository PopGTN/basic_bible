import 'package:basic_bible/src/features/prayer/data/prayer_list_repository.dart';
import 'package:basic_bible/src/features/prayer/models/prayer_item.dart';
import 'package:basic_bible/src/features/sync/data/drive_app_data_file_api.dart';
import 'package:basic_bible/src/features/sync/data/prayer_merge_engine.dart';
import 'package:basic_bible/src/features/sync/models/prayer_sync_codec.dart';

class PrayerSyncSummary {
  const PrayerSyncSummary({this.changedLocally = false, this.uploaded = false});

  static const none = PrayerSyncSummary();

  /// Entries from another device were written to this one (the screen must
  /// reload).
  final bool changedLocally;

  /// The list in Drive was updated.
  final bool uploaded;
}

/// One prayer-list sync pass against the Drive appDataFolder.
///
/// The whole list is a single small file, so a pass is: look the file up
/// (one request, which also tells us whether anything changed through its
/// digest), and only when it differs download, merge and upload. An
/// unchanged list therefore costs one HTTP call, like notes.
class PrayerSyncRepository {
  PrayerSyncRepository({
    required PrayerListRepository store,
    required Future<String> Function() accessToken,
    required DriveAppDataFileApi api,
    int Function()? clock,
  }) : _store = store,
       _accessToken = accessToken,
       _api = api,
       _clock = clock ?? (() => DateTime.now().millisecondsSinceEpoch);

  final PrayerListRepository _store;
  final Future<String> Function() _accessToken;
  final DriveAppDataFileApi _api;
  final int Function() _clock;

  static const fileName = AppDataFiles.prayerList;

  Future<PrayerSyncSummary> syncOnce() async {
    final token = await _accessToken();
    final file = await _api.find(token, fileName);

    final local = _store.readAll();
    if (file != null &&
        file.digest == contentDigest(encodePrayerSyncDoc(local))) {
      return PrayerSyncSummary.none; // already identical to the cloud copy
    }

    var remote = const <PrayerItem>[];
    if (file != null) {
      // An unreadable file is reported, never overwritten with our copy.
      remote =
          decodePrayerSyncDoc(await _api.download(token, file.fileId)) ??
          (throw const FormatException(
            'The prayer list in Google Drive is not readable.',
          ));
    }

    final merged = mergePrayerLists(local, remote, now: _clock());
    final mergedDoc = encodePrayerSyncDoc(merged);

    final contentChanged = file == null || !samePrayerLists(merged, remote);
    // Same content but no (or a stale) digest stamp: re-upload anyway, it is
    // cheap and lets the next pass skip the download.
    if (contentChanged || file.digest != contentDigest(mergedDoc)) {
      await _api.upload(
        accessToken: token,
        name: fileName,
        content: mergedDoc,
        existingFileId: file?.fileId,
      );
    }

    final changedLocally = await _store.mergeIn(merged);
    return PrayerSyncSummary(
      changedLocally: changedLocally,
      uploaded: contentChanged,
    );
  }
}
