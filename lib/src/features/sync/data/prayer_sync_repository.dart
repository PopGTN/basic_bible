import 'dart:convert';

import 'package:basic_bible/src/features/prayer/data/prayer_list_repository.dart';
import 'package:basic_bible/src/features/prayer/models/prayer_item.dart';
import 'package:basic_bible/src/features/sync/data/drive_prayer_api.dart';
import 'package:basic_bible/src/features/sync/data/google_auth_service.dart';
import 'package:basic_bible/src/features/sync/data/prayer_merge_engine.dart';
import 'package:basic_bible/src/features/sync/models/prayer_sync_codec.dart';
import 'package:crypto/crypto.dart';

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
    required GoogleAuthService auth,
    required DrivePrayerApi api,
    int Function()? clock,
  }) : _store = store,
       _auth = auth,
       _api = api,
       _clock = clock ?? (() => DateTime.now().millisecondsSinceEpoch);

  final PrayerListRepository _store;
  final GoogleAuthService _auth;
  final DrivePrayerApi _api;
  final int Function() _clock;

  /// Identifies the exact content of a list. The list is sorted and every
  /// entry has a fixed key order, so equal lists give equal digests on every
  /// device and platform.
  static String digestOf(List<PrayerItem> items) =>
      sha256.convert(utf8.encode(encodePrayerSyncDoc(items))).toString();

  Future<PrayerSyncSummary> syncOnce() async {
    final token = await _auth.getAccessToken();
    final file = await _api.findPrayerFile(token);

    final local = _store.readAll();
    if (file != null && file.digest == digestOf(local)) {
      return PrayerSyncSummary.none; // already identical to the cloud copy
    }

    var remote = const <PrayerItem>[];
    if (file != null) {
      final parsed = decodePrayerSyncDoc(
        await _api.downloadPrayerFile(token, file.fileId),
      );
      // An unreadable file is reported, never overwritten with our copy.
      if (parsed == null) {
        throw const FormatException(
          'The prayer list in Google Drive is '
          'not readable.',
        );
      }
      remote = parsed;
    }

    final merged = mergePrayerLists(local, remote, now: _clock());

    var uploaded = false;
    if (file == null || !samePrayerLists(merged, remote)) {
      await _api.uploadPrayerFile(
        accessToken: token,
        content: encodePrayerSyncDoc(merged),
        digest: digestOf(merged),
        existingFileId: file?.fileId,
      );
      uploaded = true;
    } else if (file.digest != digestOf(merged)) {
      // Same content, but written without (or with a stale) digest: stamp it
      // so the next pass can skip the download.
      await _api.uploadPrayerFile(
        accessToken: token,
        content: encodePrayerSyncDoc(merged),
        digest: digestOf(merged),
        existingFileId: file.fileId,
      );
    }

    final changedLocally = await _store.mergeIn(merged);
    return PrayerSyncSummary(
      changedLocally: changedLocally,
      uploaded: uploaded,
    );
  }
}
