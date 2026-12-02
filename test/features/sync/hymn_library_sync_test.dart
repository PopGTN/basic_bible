import 'dart:convert';
import 'dart:typed_data';

import 'package:basic_bible/src/features/hymns/data/hymnal_repository.dart';
import 'package:basic_bible/src/features/hymns/data/hymnal_store.dart';
import 'package:basic_bible/src/features/hymns/models/hymn_library_entry.dart';
import 'package:basic_bible/src/features/hymns/models/hymnal.dart';
import 'package:basic_bible/src/features/sync/data/drive_app_data_file_api.dart';
import 'package:basic_bible/src/features/sync/data/hymn_library_sync_repository.dart';
import 'package:basic_bible/src/features/sync/data/hymn_library_sync_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_app_data_drive.dart';

const _repoUrl = 'https://example.org/hymns/index.json';

final _bookBytes = Uint8List.fromList(
  utf8.encode(
    jsonEncode([
      {
        'id': 1,
        'title': 'Amazing grace',
        'verses': [
          ['Amazing grace! How sweet the sound'],
        ],
      },
    ]),
  ),
);

/// One device: its own installed books and sync state, sharing [drive].
class _Device {
  _Device._(this.hymnals, this.repository, this.state, this.sync);

  static Future<_Device> create(
    FakeAppDataDrive drive,
    int Function() clock, {
    bool uploadImported = false,
  }) async {
    SharedPreferences.setMockInitialValues({});
    final state = HymnLibrarySyncStore(await SharedPreferences.getInstance());
    final hymnals = InMemoryHymnalStore();
    final repository = HymnalRepository(store: hymnals, bundled: const []);
    return _Device._(
      hymnals,
      repository,
      state,
      HymnLibrarySyncRepository(
        hymnals: hymnals,
        repository: repository,
        state: state,
        api: drive,
        uploadImportedFiles: () => uploadImported,
        clock: clock,
      ),
    );
  }

  final InMemoryHymnalStore hymnals;
  final HymnalRepository repository;
  final HymnLibrarySyncStore state;
  final HymnLibrarySyncRepository sync;

  Future<void> pass(FakeAppDataDrive drive) async =>
      sync.sync('token', await drive.find(AppDataFiles.hymnLibrary));

  Future<void> installFromRepo(String entryId, String title) => hymnals.save(
    StoredHymnal(
      info: HymnalInfo(
        id: 'repo/$entryId',
        title: title,
        sourceKind: HymnalSourceKind.repository,
        repoId: 'repo',
        repoUrl: _repoUrl,
      ),
      content: _bookBytes,
    ),
  );

  Future<void> import(String slug, String title, {String sha = 'sha-1'}) =>
      hymnals.save(
        StoredHymnal(
          info: HymnalInfo(id: 'local/$slug', title: title),
          content: _bookBytes,
          sha256: sha,
        ),
      );

  /// The books offered as "From your other devices".
  Future<List<String>> offered() async {
    final installed = {for (final i in await hymnals.listInfos()) i.id};
    return [
      for (final entry in state.readAccount())
        if (!entry.removed && !installed.contains(entry.id)) entry.id,
    ];
  }

  Future<String> titleOf(String id) async =>
      (await hymnals.read(id))!.info.title;
}

void main() {
  late FakeAppDataDrive drive;
  var time = 1000;
  int clock() => time;

  setUp(() {
    drive = FakeAppDataDrive();
    time = 1000;
  });

  test('a book installed on one device is offered on the other', () async {
    final phone = await _Device.create(drive, clock);
    final tablet = await _Device.create(drive, clock);
    await phone.pass(drive);
    await tablet.pass(drive);

    time = 2000;
    await phone.installFromRepo('ghb', 'Gospel Hymns');
    await phone.pass(drive);
    await tablet.pass(drive);

    expect(await tablet.offered(), ['repo/ghb']);
    final entry = tablet.state.readAccount().single;
    expect(entry.repoUrl, _repoUrl);
    expect(entry.repoEntryId, 'ghb');
    expect(await tablet.hymnals.listInfos(), isEmpty, reason: 'not fetched');
  });

  test('removing a book elsewhere never deletes the copy here', () async {
    final phone = await _Device.create(drive, clock);
    final tablet = await _Device.create(drive, clock);
    await phone.installFromRepo('ghb', 'Gospel Hymns');
    await tablet.installFromRepo('ghb', 'Gospel Hymns');
    await phone.pass(drive);
    await tablet.pass(drive);

    time = 2000;
    await phone.repository.delete('repo/ghb');
    await phone.pass(drive);
    await tablet.pass(drive);

    expect(tablet.state.readAccount().single.removed, isTrue);
    expect(await tablet.hymnals.read('repo/ghb'), isNotNull);
    // And the tablet's next pass does not put it back on the list.
    await tablet.pass(drive);
    await phone.pass(drive);
    expect(phone.state.readAccount().single.removed, isTrue);
  });

  test('a rename on one device is applied on the other', () async {
    final phone = await _Device.create(drive, clock);
    final tablet = await _Device.create(drive, clock);
    await phone.import('my-book', 'My book');
    await tablet.import('my-book', 'My book');
    await phone.pass(drive);
    await tablet.pass(drive);

    time = 2000;
    await phone.repository.rename('local/my-book', title: 'Choir book');
    await phone.pass(drive);
    await tablet.pass(drive);

    expect(await tablet.titleOf('local/my-book'), 'Choir book');
    // Applying it is not itself an edit that bounces back.
    drive.resetCounts();
    await tablet.pass(drive);
    expect(drive.uploads, 0);
  });

  test('clearing the short title syncs and is not undone', () async {
    final phone = await _Device.create(drive, clock);
    final tablet = await _Device.create(drive, clock);
    for (final device in [phone, tablet]) {
      await device.import('my-book', 'My book');
      await device.repository.rename(
        'local/my-book',
        title: 'My book',
        shortTitle: 'MB',
      );
      await device.pass(drive);
    }

    time = 2000;
    await phone.repository.rename(
      'local/my-book',
      title: 'My book',
      shortTitle: '',
    );
    await phone.pass(drive);
    await tablet.pass(drive);
    await phone.pass(drive);

    for (final device in [phone, tablet]) {
      final info = (await device.hymnals.read('local/my-book'))!.info;
      expect(info.shortTitle ?? '', isEmpty);
    }
  });

  test('imported files upload only when that is turned on', () async {
    final off = await _Device.create(drive, clock);
    await off.import('my-book', 'My book');
    await off.pass(drive);
    expect(drive.binaries, isEmpty);
    expect(await (await _Device.create(drive, clock)).offered(), isEmpty);

    final on = await _Device.create(drive, clock, uploadImported: true);
    await on.import('my-book', 'My book');
    await on.pass(drive);
    expect(drive.binaries, hasLength(1));
    expect(
      drive.binaryNames.values.single,
      startsWith(AppDataFiles.importedHymnalPrefix),
    );

    // Another device can install it from Drive under the same id.
    final tablet = await _Device.create(drive, clock);
    await tablet.pass(drive);
    final entry = tablet.state.readAccount().single;
    expect(entry.kind, HymnLibraryEntryKind.imported);
    final bytes = await tablet.sync.downloadImportedFile('token', entry);
    final info = await tablet.repository.installSyncedImport(
      id: entry.id,
      title: entry.title,
      content: bytes,
      sha256: entry.sha256,
    );
    expect(info.id, 'local/my-book');

    // Already uploaded: the next pass does not upload it again.
    drive.resetCounts();
    await on.pass(drive);
    expect(drive.uploads, 0);
  });

  test('removing an imported book deletes its synced file', () async {
    final phone = await _Device.create(drive, clock, uploadImported: true);
    await phone.import('my-book', 'My book');
    await phone.pass(drive);
    expect(drive.binaries, hasLength(1));

    time = 2000;
    await phone.repository.delete('local/my-book');
    await phone.pass(drive);
    expect(drive.binaries, isEmpty);
  });

  test('an unchanged library costs a single lookup', () async {
    final phone = await _Device.create(drive, clock);
    await phone.installFromRepo('ghb', 'Gospel Hymns');
    await phone.pass(drive);
    drive.resetCounts();
    await phone.pass(drive);
    expect((drive.lookups, drive.downloads, drive.uploads), (1, 0, 0));
  });
}
