import 'package:basic_bible/src/features/reader/data/reader_position_keys.dart';
import 'package:basic_bible/src/features/sync/data/drive_app_data_file_api.dart';
import 'package:basic_bible/src/features/sync/models/reading_position.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The main reader's position as saved on this device, plus the sync's own
/// bookkeeping. The reader keeps saving book/chapter/verse/translation under
/// its existing keys; this only adds when the position last changed.
class ReadingPositionStore {
  ReadingPositionStore(this._prefs);

  static const changedAtKey = 'reading_position_changed_at';
  static const lastOfferedKey = 'reading_position_last_offered_at';
  static const syncedStateKey = 'reading_position_synced_state';

  final SharedPreferences _prefs;

  /// Null until the reader has moved at least once since this version (an
  /// untouched first-launch position must never be pushed to other devices).
  ReadingPosition? read() {
    final changedAt = _prefs.getInt(changedAtKey);
    final book = _prefs.getString(ReaderPositionKeys.book);
    final chapter = _prefs.getInt(ReaderPositionKeys.chapter);
    if (changedAt == null || book == null || chapter == null) return null;
    return ReadingPosition(
      translationId: _prefs.getString(ReaderPositionKeys.translation) ?? 'kjv',
      bookId: book,
      chapter: chapter,
      verse: _prefs.getInt(ReaderPositionKeys.verse),
      changedAt: changedAt,
    );
  }

  Future<void> recordMove(int at) => _prefs.setInt(changedAtKey, at);

  int? get lastOfferedAt => _prefs.getInt(lastOfferedKey);

  Future<void> recordOffered(int changedAt) =>
      _prefs.setInt(lastOfferedKey, changedAt);

  /// What the last pass left behind: the cloud file's digest and this
  /// device's position time. When both still match, nothing has moved on
  /// either side and the pass can stop after the lookup.
  String? get syncedState => _prefs.getString(syncedStateKey);

  Future<void> recordSyncedState(String state) =>
      _prefs.setString(syncedStateKey, state);
}

/// One reading-position sync pass against `reading_position.sync`.
class ReadingPositionSyncRepository {
  ReadingPositionSyncRepository({
    required ReadingPositionStore store,
    required Future<String> Function() accessToken,
    required DriveAppDataFileApi api,
  }) : _store = store,
       _accessToken = accessToken,
       _api = api;

  final ReadingPositionStore _store;
  final Future<String> Function() _accessToken;
  final DriveAppDataFileApi _api;

  static const fileName = AppDataFiles.readingPosition;

  /// Returns a newer position from another device to offer the user, or
  /// null.
  Future<ReadingPosition?> syncOnce() async {
    final token = await _accessToken();
    final file = await _api.find(token, fileName);
    final local = _store.read();

    if (file != null && _store.syncedState == _state(file.digest, local)) {
      return null; // nothing moved here or in the cloud since last time
    }

    // An unreadable file is treated as absent: a position is cheap to lose
    // and the next move overwrites it.
    final remote = file == null
        ? null
        : ReadingPosition.tryParse(await _api.download(token, file.fileId));

    final action = decideReadingPosition(
      local: local,
      remote: remote,
      lastOfferedAt: _store.lastOfferedAt,
    );
    var cloudDigest = file?.digest;
    if (action == ReadingPositionAction.upload) {
      final content = local!.toJsonString();
      await _api.upload(
        accessToken: token,
        name: fileName,
        content: content,
        existingFileId: file?.fileId,
      );
      cloudDigest = contentDigest(content);
    } else if (action == ReadingPositionAction.offer) {
      await _store.recordOffered(remote!.changedAt);
    }
    await _store.recordSyncedState(_state(cloudDigest, local));
    return action == ReadingPositionAction.offer ? remote : null;
  }

  static String _state(String? cloudDigest, ReadingPosition? local) =>
      '$cloudDigest|${local?.changedAt}';
}
