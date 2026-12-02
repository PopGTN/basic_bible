import 'package:basic_bible/src/features/reader/data/reader_position_keys.dart';
import 'package:basic_bible/src/features/sync/data/app_data_sync.dart';
import 'package:basic_bible/src/features/sync/data/drive_app_data_file_api.dart';
import 'package:basic_bible/src/features/sync/models/sync_choices.dart';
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

  /// Forgets the position's change time and the sync's bookkeeping, so
  /// there is nothing to send until the reader moves again.
  Future<void> clear() async {
    await _prefs.remove(changedAtKey);
    await _prefs.remove(lastOfferedKey);
    await _prefs.remove(syncedStateKey);
  }
}

/// Keeps the reading position in sync as `reading_position.sync`.
///
/// The reader is never moved: a newer position from another device is
/// handed to [onOffer] once, for the app to offer ("Continue reading").
/// When neither side moved since the last pass, nothing is downloaded.
class ReadingPositionSyncRepository implements AppDataDocumentSync {
  ReadingPositionSyncRepository({
    required ReadingPositionStore store,
    required DriveAppDataFileApi api,
    this.onOffer,
  }) : _store = store,
       _api = api;

  final ReadingPositionStore _store;
  final DriveAppDataFileApi _api;
  final void Function(ReadingPosition position)? onOffer;

  @override
  String get fileName => AppDataFiles.readingPosition;

  @override
  SyncDataType get dataType => SyncDataType.readingPosition;

  @override
  Future<void> sync(String accessToken, DriveAppDataFile? file) async {
    final local = _store.read();
    if (file == null && local == null) return; // never moved anywhere
    final state = _state(file?.digest, local);
    if (file != null && _store.syncedState == state) {
      return; // nothing moved here or in the cloud since last time
    }

    // An unreadable file is treated as absent: the next move replaces it.
    final remote = file == null
        ? null
        : ReadingPosition.tryParse(
            await _api.download(accessToken, file.fileId),
          );

    final action = decideReadingPosition(
      local: local,
      remote: remote,
      lastOfferedAt: _store.lastOfferedAt,
    );
    var cloudDigest = file?.digest;
    switch (action) {
      case ReadingPositionAction.upload:
        final content = local!.toJsonString();
        await _api.upload(
          accessToken: accessToken,
          name: fileName,
          content: content,
          existingFileId: file?.fileId,
        );
        cloudDigest = contentDigest(content);
      case ReadingPositionAction.offer:
        await _store.recordOffered(remote!.changedAt);
        onOffer?.call(remote);
      case ReadingPositionAction.none:
        break;
    }
    await _store.recordSyncedState(_state(cloudDigest, local));
  }

  static String _state(String? cloudDigest, ReadingPosition? local) =>
      '$cloudDigest|${local?.changedAt}';
}
