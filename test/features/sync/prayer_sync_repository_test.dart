import 'package:basic_bible/src/features/prayer/data/prayer_list_repository.dart';
import 'package:basic_bible/src/features/prayer/models/prayer_item.dart';
import 'package:basic_bible/src/features/sync/data/drive_prayer_api.dart';
import 'package:basic_bible/src/features/sync/data/google_auth_service.dart';
import 'package:basic_bible/src/features/sync/data/prayer_sync_repository.dart';
import 'package:basic_bible/src/features/sync/models/prayer_sync_codec.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAuth implements GoogleAuthService {
  @override
  bool get isSupported => true;
  @override
  bool get isConfigured => true;
  @override
  Future<GoogleAccount?> restoreExistingSignIn() async => null;
  @override
  Future<GoogleAccount> signIn() async =>
      const GoogleAccount(email: 'test@example.com');
  @override
  Future<String> getAccessToken() async => 'token';
  @override
  Future<void> signOut() async {}
}

class _FakeDrive implements DrivePrayerApi {
  String? content;
  String? digest;
  int finds = 0, downloads = 0, uploads = 0;

  @override
  Future<DrivePrayerFile?> findPrayerFile(String accessToken) async {
    finds++;
    return content == null
        ? null
        : DrivePrayerFile(fileId: 'file-1', digest: digest);
  }

  @override
  Future<String> downloadPrayerFile(String accessToken, String fileId) async {
    downloads++;
    return content!;
  }

  @override
  Future<void> uploadPrayerFile({
    required String accessToken,
    required String content,
    required String digest,
    String? existingFileId,
  }) async {
    uploads++;
    this.content = content;
    this.digest = digest;
  }
}

PrayerItem item(String id, String text, int created, {int? updated}) =>
    PrayerItem(
      id: id,
      text: text,
      createdAt: created,
      updatedAt: updated ?? created,
    );

void main() {
  const now = 5000000;
  late _FakeDrive drive;
  late PrayerListRepository store;
  late PrayerSyncRepository sync;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    drive = _FakeDrive();
    store = PrayerListRepository(
      await SharedPreferences.getInstance(),
      clock: () => now,
    );
    sync = PrayerSyncRepository(
      store: store,
      auth: _FakeAuth(),
      api: drive,
      clock: () => now,
    );
  });

  test('first sync uploads the local list', () async {
    await store.writeAll([item('a', 'Mary', 1)]);

    final summary = await sync.syncOnce();

    expect(summary.uploaded, isTrue);
    expect(decodePrayerSyncDoc(drive.content!)!.single.text, 'Mary');
    expect(drive.downloads, 0);
  });

  test('a new device receives the list from Drive', () async {
    drive.content = encodePrayerSyncDoc([item('a', 'Mary', 1)]);

    final summary = await sync.syncOnce();

    expect(summary.changedLocally, isTrue);
    expect(store.readAll().single.text, 'Mary');
    expect(summary.uploaded, isFalse);
  });

  test('both sides keep what only they had', () async {
    drive.content = encodePrayerSyncDoc([item('a', 'Mary', 1)]);
    await store.writeAll([item('b', 'John', 2)]);

    final summary = await sync.syncOnce();

    expect(store.readAll().map((i) => i.text), ['Mary', 'John']);
    expect(decodePrayerSyncDoc(drive.content!)!.map((i) => i.text), [
      'Mary',
      'John',
    ]);
    expect(summary.changedLocally, isTrue);
    expect(summary.uploaded, isTrue);
  });

  test('a removal on one device reaches the other', () async {
    final live = item('a', 'Mary', 1);
    drive.content = encodePrayerSyncDoc([
      live.copyWith(deleted: true, updatedAt: 10),
    ]);
    await store.writeAll([live]);

    await sync.syncOnce();

    expect(store.readAll().single.deleted, isTrue);
  });

  test('an unchanged list costs a single lookup', () async {
    await store.writeAll([item('a', 'Mary', 1)]);
    await sync.syncOnce();
    drive.finds = drive.downloads = drive.uploads = 0;

    final summary = await sync.syncOnce();

    expect(drive.finds, 1);
    expect(drive.downloads, 0);
    expect(drive.uploads, 0);
    expect(summary.changedLocally, isFalse);
    expect(summary.uploaded, isFalse);
  });

  test('a local edit after a sync is uploaded next time', () async {
    await store.writeAll([item('a', 'Mary', 1)]);
    await sync.syncOnce();
    await store.writeAll([...store.readAll(), item('b', 'John', 2)]);

    await sync.syncOnce();

    expect(decodePrayerSyncDoc(drive.content!)!.length, 2);
  });

  test('an unreadable Drive file is never overwritten', () async {
    drive.content = 'garbage';
    await store.writeAll([item('a', 'Mary', 1)]);

    await expectLater(sync.syncOnce(), throwsA(isA<FormatException>()));
    expect(drive.content, 'garbage');
    expect(drive.uploads, 0);
  });

  test('prayers added while the sync runs are kept', () async {
    drive.content = encodePrayerSyncDoc([item('a', 'Mary', 1)]);
    final racing = _RacingDrive(drive, () async {
      await store.writeAll([...store.readAll(), item('late', 'Late', 9)]);
    });
    final racingSync = PrayerSyncRepository(
      store: store,
      auth: _FakeAuth(),
      api: racing,
      clock: () => now,
    );

    await racingSync.syncOnce();

    expect(store.readAll().map((i) => i.id), containsAll(['a', 'late']));
  });
}

/// Runs [onDownload] (a local edit) in the middle of the sync.
class _RacingDrive implements DrivePrayerApi {
  _RacingDrive(this._inner, this._onDownload);
  final _FakeDrive _inner;
  final Future<void> Function() _onDownload;

  @override
  Future<DrivePrayerFile?> findPrayerFile(String t) => _inner.findPrayerFile(t);

  @override
  Future<String> downloadPrayerFile(String t, String id) async {
    final content = await _inner.downloadPrayerFile(t, id);
    await _onDownload();
    return content;
  }

  @override
  Future<void> uploadPrayerFile({
    required String accessToken,
    required String content,
    required String digest,
    String? existingFileId,
  }) => _inner.uploadPrayerFile(
    accessToken: accessToken,
    content: content,
    digest: digest,
    existingFileId: existingFileId,
  );
}
