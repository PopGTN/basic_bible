import 'package:basic_bible/src/features/sync/data/app_data_sync.dart';
import 'package:basic_bible/src/features/sync/data/drive_app_data_file_api.dart';
import 'package:basic_bible/src/features/sync/models/lww.dart';
import 'package:basic_bible/src/features/sync/models/sync_choices.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:basic_bible/src/services/trusted_clock.dart';

/// Where a device keeps an LWW document.
abstract interface class LwwStore<T extends LwwRecord> {
  /// Every record, tombstones included.
  List<T> readAll();

  /// Folds [remote] into what is stored *now* (not what was read when the
  /// sync started), so an edit made while a sync was in flight is never
  /// lost. Returns whether anything on the device changed.
  Future<bool> mergeIn(List<T> remote);
}

/// Keeps an LWW document in sync as one file in the Drive app-data folder.
///
/// A pass downloads only when the cloud file's digest differs from this
/// device's copy, and uploads only when the merged document differs from the
/// cloud copy. A document that never had an entry never creates a file. A
/// damaged file is replaced (every device merges its own entries back in on
/// its next pass); a file from a newer app version is left alone.
class LwwDocumentSync<T extends LwwRecord> implements AppDataDocumentSync {
  LwwDocumentSync({
    required this.fileName,
    required this.dataType,
    required this.schema,
    required this.fromJson,
    required LwwStore<T> store,
    required DriveAppDataFileApi api,
    this.onChangedLocally,
    int Function()? clock,
  }) : _store = store,
       _api = api,
       _clock = clock ?? (() => TrustedClock.instance.nowMillis());

  @override
  final String fileName;
  @override
  final SyncDataType dataType;
  final int schema;
  final T? Function(Object? json) fromJson;
  final LwwStore<T> _store;
  final DriveAppDataFileApi _api;
  final int Function() _clock;

  /// Called when entries from another device were written to this one.
  final void Function()? onChangedLocally;

  @override
  Future<void> sync(String accessToken, DriveAppDataFile? file) async {
    // Canonical form (sorted by key, expired tombstones dropped), which is
    // what the cloud copy holds; a store may keep its own display order.
    final local = purgeLwwTombstones(_store.readAll(), now: _clock());
    if (file == null && local.isEmpty) return; // nothing anywhere yet
    if (file != null &&
        file.digest == contentDigest(encodeLwwDoc(schema, local))) {
      return; // identical to the cloud copy
    }

    var remote = <T>[];
    if (file != null) {
      switch (decodeLwwDoc<T>(
        await _api.download(accessToken, file.fileId),
        schema: schema,
        fromJson: fromJson,
      )) {
        case LwwDocItems(:final items):
          remote = items;
        case LwwDocTooNew():
          debugPrint('$fileName sync skipped: file needs a newer app.');
          return;
        case LwwDocCorrupt():
          debugPrint('$fileName in Drive was unreadable; replacing it.');
      }
    }

    final merged = mergeLww(local, remote, now: _clock());
    final mergedDoc = encodeLwwDoc(schema, merged);
    // Also re-upload equal content whose digest stamp is missing or stale:
    // one small request once, and later passes skip the download.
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
