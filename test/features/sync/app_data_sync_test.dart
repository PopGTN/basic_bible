import 'package:basic_bible/src/features/sync/data/app_data_sync.dart';
import 'package:basic_bible/src/features/sync/data/drive_app_data_file_api.dart';
import 'package:basic_bible/src/features/sync/data/google_auth_service.dart';
import 'package:basic_bible/src/features/sync/models/sync_choices.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_app_data_drive.dart';

class _Doc implements AppDataDocumentSync {
  _Doc(this.fileName, {this.error, this.dataType = SyncDataType.prayerList});
  @override
  final String fileName;
  @override
  final SyncDataType dataType;
  final Object? error;
  DriveAppDataFile? seen;
  int runs = 0;

  @override
  Future<void> sync(String accessToken, DriveAppDataFile? file) async {
    runs++;
    seen = file;
    if (error != null) throw error!;
  }
}

void main() {
  late FakeAppDataDrive drive;
  var tokenCalls = 0;
  setUp(() {
    drive = FakeAppDataDrive();
    tokenCalls = 0;
  });

  AppDataSyncRunner runner(List<AppDataDocumentSync> docs) => AppDataSyncRunner(
    accessToken: () async {
      tokenCalls++;
      return 'token';
    },
    api: drive,
    documents: docs,
  );

  test('one token and one lookup for all documents', () async {
    drive.put('a.sync', 'x');
    final a = _Doc('a.sync'), b = _Doc('b.sync');
    await runner([a, b]).syncAll();
    expect((tokenCalls, drive.lookups), (1, 1));
    expect(a.seen?.fileId, 'a.sync');
    expect(b.seen, isNull);
  });

  test(
    'every document runs even if one fails; the failure is reported',
    () async {
      final broken = _Doc('a.sync', error: Exception('boom'));
      final fine = _Doc('b.sync');
      await expectLater(runner([broken, fine]).syncAll(), throwsException);
      expect(fine.runs, 1);
    },
  );

  test('a lost sign-in stops the pass at once', () async {
    final first = _Doc(
      'a.sync',
      error: const GoogleSignInRequiredException('sign in'),
    );
    final second = _Doc('b.sync');
    await expectLater(
      runner([first, second]).syncAll(),
      throwsA(isA<GoogleSignInRequiredException>()),
    );
    expect(second.runs, 0);
  });

  test('only the chosen types run', () async {
    final prayer = _Doc('a.sync');
    final settings = _Doc('b.sync', dataType: SyncDataType.settings);
    await runner([prayer, settings]).syncAll(only: {SyncDataType.settings});
    expect((prayer.runs, settings.runs), (0, 1));
  });

  test('with every type turned off, a pass makes no network call', () async {
    final prayer = _Doc('a.sync');
    await runner([prayer]).syncAll(only: const {});
    expect((tokenCalls, drive.lookups, prayer.runs), (0, 0, 0));
  });
}
