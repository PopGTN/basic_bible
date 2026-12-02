import 'package:basic_bible/src/features/hymns/data/hymn_favorites_store.dart';
import 'package:basic_bible/src/features/hymns/models/hymn_favorite.dart';
import 'package:basic_bible/src/features/sync/data/drive_app_data_file_api.dart';
import 'package:basic_bible/src/features/sync/data/lww_document_sync.dart';
import 'package:basic_bible/src/features/sync/models/lww.dart';
import 'package:basic_bible/src/features/sync/models/sync_choices.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_app_data_drive.dart';

HymnFavorite fav(int number, int at, {bool starred = true}) => HymnFavorite(
  bookId: 'bhb',
  number: number,
  starred: starred,
  updatedAt: at,
);

/// One device: its own preferences and favourites, sharing [drive].
class _Device {
  _Device._(this.prefs, this.store, this.sync);

  static Future<_Device> create(
    FakeAppDataDrive drive,
    int Function() clock, [
    Map<String, Object> values = const {},
  ]) async {
    SharedPreferences.setMockInitialValues(values);
    final prefs = await SharedPreferences.getInstance();
    final store = HymnFavoritesStore(prefs, clock: clock);
    final sync = LwwDocumentSync<HymnFavorite>(
      fileName: AppDataFiles.hymnFavorites,
      dataType: SyncDataType.hymnFavorites,
      schema: 1,
      fromJson: HymnFavorite.tryFromJson,
      store: store,
      api: drive,
      clock: clock,
    );
    return _Device._(prefs, store, sync);
  }

  final SharedPreferences prefs;
  final HymnFavoritesStore store;
  final LwwDocumentSync<HymnFavorite> sync;

  Future<void> pass(FakeAppDataDrive drive) async =>
      sync.sync('token', await drive.find(AppDataFiles.hymnFavorites));
}

void main() {
  group('mergeLww', () {
    test('the newer change wins and a removal wins a tie', () {
      final merged = mergeLww(
        [fav(1, 10), fav(2, 20)],
        [fav(1, 30, starred: false), fav(2, 20, starred: false)],
        now: 100,
      );
      expect(merged.map((f) => (f.number, f.starred)), [
        (1, false),
        (2, false),
      ]);
    });

    test('old removals are dropped, old stars are kept', () {
      final day = const Duration(days: 1).inMilliseconds;
      final merged = mergeLww(
        [fav(1, 0, starred: false), fav(2, 0)],
        const <HymnFavorite>[],
        now: 61 * day,
      );
      expect(merged.map((f) => f.number), [2]);
    });
  });

  group('HymnFavoritesStore', () {
    test('moves the old per-book lists over and drops their keys', () async {
      SharedPreferences.setMockInitialValues({
        'hymn_favorites_bhb': ['3', '12'],
        'hymn_favorites_nbhb': ['7'],
      });
      final prefs = await SharedPreferences.getInstance();
      final store = HymnFavoritesStore(prefs);

      expect(store.numbersFor('bhb'), {3, 12});
      expect(store.numbersFor('nbhb'), {7});
      await pumpEventQueue();
      expect(prefs.getKeys(), {HymnFavoritesStore.prefsKey});
      // Reopening reads the new key only.
      expect(HymnFavoritesStore(prefs).numbersFor('bhb'), {3, 12});
    });

    test('unstarring keeps a tombstone so the removal can sync', () async {
      SharedPreferences.setMockInitialValues({});
      final store = HymnFavoritesStore(
        await SharedPreferences.getInstance(),
        clock: () => 50,
      );
      await store.setStarred('bhb', 5, true);
      await store.setStarred('bhb', 5, false);
      expect(store.numbersFor('bhb'), isEmpty);
      expect(store.readAll().single.removed, isTrue);
    });
  });

  group('sync between devices', () {
    late FakeAppDataDrive drive;
    var time = 1000;
    int clock() => time;
    setUp(() => drive = FakeAppDataDrive());

    test('a star and then an unstar reach the other device', () async {
      final phone = await _Device.create(drive, clock);
      await phone.store.setStarred('bhb', 5, true);
      await phone.pass(drive);

      final tablet = await _Device.create(drive, clock);
      await tablet.pass(drive);
      expect(tablet.store.numbersFor('bhb'), {5});

      time = 2000;
      await tablet.store.setStarred('bhb', 5, false);
      await tablet.pass(drive);
      await phone.pass(drive);
      expect(phone.store.numbersFor('bhb'), isEmpty, reason: 'not revived');
    });

    test('favourites from before sync merge in on every device', () async {
      final phone = await _Device.create(drive, clock, {
        'hymn_favorites_bhb': ['1'],
      });
      await phone.pass(drive);
      final tablet = await _Device.create(drive, clock, {
        'hymn_favorites_bhb': ['2'],
      });
      await tablet.pass(drive);
      await phone.pass(drive);
      expect(phone.store.numbersFor('bhb'), {1, 2});
      expect(tablet.store.numbersFor('bhb'), {1, 2});
    });

    test('an unchanged state costs a single lookup', () async {
      final phone = await _Device.create(drive, clock);
      await phone.store.setStarred('bhb', 5, true);
      await phone.pass(drive);
      drive.resetCounts();
      await phone.pass(drive);
      expect((drive.lookups, drive.downloads, drive.uploads), (1, 0, 0));
    });
  });
}
