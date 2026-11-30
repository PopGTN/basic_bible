import 'package:basic_bible/src/features/sync/data/drive_app_data_file_api.dart';
import 'package:basic_bible/src/features/sync/data/reading_position_sync_repository.dart';
import 'package:basic_bible/src/features/sync/models/reading_position.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_app_data_drive.dart';

ReadingPosition pos(String book, int chapter, int at, {int? verse}) =>
    ReadingPosition(
      translationId: 'kjv',
      bookId: book,
      chapter: chapter,
      verse: verse,
      changedAt: at,
    );

void main() {
  group('decideReadingPosition', () {
    test('uploads a newer local position', () {
      expect(
        decideReadingPosition(
          local: pos('JHN', 3, 20),
          remote: pos('GEN', 1, 10),
          lastOfferedAt: null,
        ),
        ReadingPositionAction.upload,
      );
    });

    test('offers a newer remote position once', () {
      final remote = pos('JHN', 3, 20);
      expect(
        decideReadingPosition(
          local: pos('GEN', 1, 10),
          remote: remote,
          lastOfferedAt: null,
        ),
        ReadingPositionAction.offer,
      );
      expect(
        decideReadingPosition(
          local: pos('GEN', 1, 10),
          remote: remote,
          lastOfferedAt: 20,
        ),
        ReadingPositionAction.none,
      );
    });

    test('the same place needs nothing', () {
      expect(
        decideReadingPosition(
          local: pos('JHN', 3, 10),
          remote: pos('JHN', 3, 20),
          lastOfferedAt: null,
        ),
        ReadingPositionAction.none,
      );
    });
  });

  group('sync', () {
    late FakeAppDataDrive drive;
    setUp(() => drive = FakeAppDataDrive());

    Future<(ReadingPositionStore, Future<ReadingPosition?> Function())> device(
      Map<String, Object> values,
    ) async {
      SharedPreferences.setMockInitialValues(values);
      final store = ReadingPositionStore(await SharedPreferences.getInstance());
      final repository = ReadingPositionSyncRepository(
        store: store,
        api: drive,
      );
      ReadingPosition? offered;
      final withOffer = ReadingPositionSyncRepository(
        store: store,
        api: drive,
        onOffer: (p) => offered = p,
      );
      assert(repository.fileName == AppDataFiles.readingPosition);
      // One pass, the way the runner does it; returns any offer.
      Future<ReadingPosition?> pass() async {
        offered = null;
        await withOffer.sync(
          'token',
          await drive.find(AppDataFiles.readingPosition),
        );
        return offered;
      }

      return (store, pass);
    }

    test('a device that never moved costs nothing', () async {
      final (_, sync) = await device({});
      await sync();
      expect((drive.downloads, drive.uploads), (0, 0));
    });

    test('an untouched first-launch position is never uploaded', () async {
      final (_, sync) = await device({'bible_book': 'GEN', 'bible_chapter': 1});
      await sync();
      expect(drive.uploads, 0);
    });

    test('a move is uploaded and offered on the other device', () async {
      final (_, phone) = await device({
        'bible_book': 'JHN',
        'bible_chapter': 3,
        'bible_verse': 16,
        'bible_translation': 'web',
        ReadingPositionStore.changedAtKey: 500,
      });
      await phone();

      final (_, tablet) = await device({
        'bible_book': 'GEN',
        'bible_chapter': 1,
        ReadingPositionStore.changedAtKey: 100,
      });
      final offer = await tablet();
      expect(offer?.bookId, 'JHN');
      expect(offer?.verse, 16);
      expect(offer?.translationId, 'web');

      // Offered once only, and the next pass is a single lookup.
      drive.resetCounts();
      expect(await tablet(), isNull);
      expect((drive.lookups, drive.downloads, drive.uploads), (1, 0, 0));
    });

    test('the reader is never moved by sync', () async {
      drive.put(
        AppDataFiles.readingPosition,
        pos('JHN', 3, 500).toJsonString(),
      );
      final (store, sync) = await device({
        'bible_book': 'GEN',
        'bible_chapter': 1,
        ReadingPositionStore.changedAtKey: 100,
      });
      await sync();
      expect(store.read()!.bookId, 'GEN');
    });
  });
}
