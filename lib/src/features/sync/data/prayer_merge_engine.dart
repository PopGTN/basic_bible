import 'package:basic_bible/src/features/prayer/models/prayer_item.dart';
import 'package:basic_bible/src/features/sync/models/lww.dart';

// The prayer list merges like every other keyed list (see `mergeLww`); these
// only add its display order (oldest first).

const Duration prayerTombstoneRetention = lwwTombstoneRetention;

/// Merges two copies of the prayer list, in display order.
List<PrayerItem> mergePrayerLists(
  List<PrayerItem> a,
  List<PrayerItem> b, {
  required int now,
}) => mergeLww(a, b, now: now)..sort(comparePrayerItems);

/// Drops expired removals, in display order.
List<PrayerItem> purgeExpiredTombstones(
  List<PrayerItem> items, {
  required int now,
  Duration keepFor = prayerTombstoneRetention,
}) =>
    purgeLwwTombstones(items, now: now, keepFor: keepFor)
      ..sort(comparePrayerItems);

/// Whether two already-sorted lists hold exactly the same entries.
bool samePrayerLists(List<PrayerItem> a, List<PrayerItem> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
