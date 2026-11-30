import 'package:basic_bible/src/features/prayer/models/prayer_item.dart';

/// How long a removal marker is kept. By then every device that syncs at
/// least occasionally has seen it.
const Duration prayerTombstoneRetention = Duration(days: 60);

/// Merges two copies of the prayer list (tombstones included).
///
/// Pure function, deterministic, no I/O — the prayer counterpart of
/// `mergeNotes`. Each entry is decided on its own:
///
/// - only on one side → kept.
/// - on both sides → the newer `updatedAt` wins (a removal is just an edit,
///   so deletes propagate with no special casing).
/// - same `updatedAt`, different content → a removal wins (the only outcome
///   that never resurrects something the user removed), otherwise the
///   canonical JSON decides, so all devices converge instead of ping-ponging.
///
/// The result is sorted into display order and has expired tombstones
/// dropped, so both sides end up with identical lists.
List<PrayerItem> mergePrayerLists(
  List<PrayerItem> a,
  List<PrayerItem> b, {
  required int now,
}) {
  final byId = <String, PrayerItem>{for (final item in a) item.id: item};
  for (final item in b) {
    final existing = byId[item.id];
    byId[item.id] = existing == null ? item : _winner(existing, item);
  }
  return purgeExpiredTombstones(byId.values.toList(), now: now)
    ..sort(comparePrayerItems);
}

PrayerItem _winner(PrayerItem a, PrayerItem b) {
  if (a.updatedAt != b.updatedAt) return a.updatedAt > b.updatedAt ? a : b;
  if (a.deleted != b.deleted) return a.deleted ? a : b;
  return a.toJsonString().compareTo(b.toJsonString()) >= 0 ? a : b;
}

List<PrayerItem> purgeExpiredTombstones(
  List<PrayerItem> items, {
  required int now,
  Duration keepFor = prayerTombstoneRetention,
}) {
  final cutoff = now - keepFor.inMilliseconds;
  return [
    for (final item in items)
      if (!(item.deleted && item.updatedAt < cutoff)) item,
  ];
}

/// Whether two already-sorted lists hold exactly the same entries.
bool samePrayerLists(List<PrayerItem> a, List<PrayerItem> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
