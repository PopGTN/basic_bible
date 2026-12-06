import 'package:basic_bible/src/features/prayer/models/prayer_item.dart';
import 'package:basic_bible/src/features/sync/data/prayer_merge_engine.dart';
import 'package:basic_bible/src/features/sync/models/lww.dart';
import 'package:flutter_test/flutter_test.dart';

PrayerItem item(
  String id, {
  String text = 'x',
  int created = 1,
  int updated = 1,
  bool deleted = false,
}) => PrayerItem(
  id: id,
  title: text,
  createdAt: created,
  updatedAt: updated,
  deleted: deleted,
);

void main() {
  const now = 1000000;

  test('entries only on one side are kept', () {
    final merged = mergePrayerLists(
      [item('a', created: 1)],
      [item('b', created: 2)],
      now: now,
    );
    expect(merged.map((i) => i.id), ['a', 'b']);
  });

  test('the newer change wins, including a removal', () {
    final merged = mergePrayerLists(
      [item('a', text: 'old', updated: 5)],
      [item('a', text: 'old', updated: 9, deleted: true)],
      now: now,
    );
    expect(merged.single.deleted, isTrue);

    final restored = mergePrayerLists(
      [item('a', updated: 20)],
      [item('a', updated: 9, deleted: true)],
      now: now,
    );
    expect(restored.single.deleted, isFalse);
  });

  test('a removal beats an edit made at the same instant', () {
    final merged = mergePrayerLists(
      [item('a', text: 'edited', updated: 5)],
      [item('a', text: 'edited', updated: 5, deleted: true)],
      now: now,
    );
    expect(merged.single.deleted, isTrue);
  });

  test('merging is order independent', () {
    final a = [item('a', text: 'one', updated: 5), item('c', created: 3)];
    final b = [item('a', text: 'two', updated: 5), item('b', created: 2)];
    expect(mergePrayerLists(a, b, now: now), mergePrayerLists(b, a, now: now));
  });

  test('old removal markers are dropped, recent ones kept', () {
    final old = now - prayerTombstoneRetention.inMilliseconds - 1;
    final merged = mergePrayerLists(
      [
        item('old', updated: old, deleted: true),
        item('recent', updated: now - 5, deleted: true),
      ],
      const [],
      now: now,
    );
    expect(merged.map((i) => i.id), ['recent']);
  });

  group('codec', () {
    LwwDoc<PrayerItem> decode(String raw) => decodeLwwDoc(
      raw,
      schema: prayerSyncSchema,
      fromJson: PrayerItem.tryFromJson,
    );

    test('round trips', () {
      final items = [item('a', text: 'Mary', created: 2, updated: 3)];
      final doc = decode(encodeLwwDoc(prayerSyncSchema, items));
      expect((doc as LwwDocItems<PrayerItem>).items, items);
    });

    test('tells corrupt files from newer-version files', () {
      expect(decode('nope'), isA<LwwDocCorrupt<PrayerItem>>());
      expect(decode('{"items": 3}'), isA<LwwDocCorrupt<PrayerItem>>());
      expect(
        decode('{"schema": 99, "whatever": true}'),
        isA<LwwDocTooNew<PrayerItem>>(),
      );
    });

    test('bad entries are skipped, the rest kept', () {
      final doc = decode(
        '{"schema":1,"items":[{"id":"a","text":"Mary","createdAt":1},5]}',
      );
      expect((doc as LwwDocItems<PrayerItem>).items.map((i) => i.title), [
        'Mary',
      ]);
    });
  });
}
