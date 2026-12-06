import 'package:basic_bible/src/features/prayer/models/prayer_item.dart';
import 'package:basic_bible/src/features/sync/data/lww_document_sync.dart';
import 'package:basic_bible/src/features/sync/data/prayer_merge_engine.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:basic_bible/src/services/trusted_clock.dart';

/// Where the prayer list lives on the device: a string list in
/// SharedPreferences, one JSON entry per element, tombstones included.
///
/// Both the screen's view model and the Drive sync go through this one
/// instance (it is a provider), so it can keep the parsed list in memory
/// and nothing is re-parsed on each edit or sync pass.
class PrayerListRepository implements LwwStore<PrayerItem> {
  PrayerListRepository(this._prefs, {int Function()? clock})
    : _clock = clock ?? (() => TrustedClock.instance.nowMillis());

  static const String prefsKey = 'prayer_list';

  /// Longest title and details accepted, so a stray paste cannot bloat
  /// storage and every sync upload.
  static const int maxTitleLength = 200;
  static const int maxDetailsLength = 2000;

  final SharedPreferences _prefs;
  final int Function() _clock;
  List<PrayerItem>? _cache;

  /// Every stored entry (removed ones too), in display order. Unreadable
  /// entries are skipped rather than failing the whole list.
  @override
  List<PrayerItem> readAll() => _cache ??= List.unmodifiable(_load());

  List<PrayerItem> _load() {
    final items = <PrayerItem>[];
    for (final raw in _prefs.getStringList(prefsKey) ?? const <String>[]) {
      final item = PrayerItem.tryParse(raw);
      if (item != null) items.add(item);
    }
    return items..sort(comparePrayerItems);
  }

  /// Replaces the stored list. The in-memory copy is updated at once, so
  /// [readAll] reflects it before the disk write finishes.
  Future<void> writeAll(List<PrayerItem> items) async {
    final kept = purgeExpiredTombstones(items, now: _clock())
      ..sort(comparePrayerItems);
    _cache = List.unmodifiable(kept);
    await _prefs.setStringList(prefsKey, [
      for (final item in kept) item.toJsonString(),
    ]);
  }

  /// Forgets the whole list on this device, removals included (so a sync
  /// brings the account's list back if the prayer list still syncs).
  Future<void> clear() async {
    _cache = const [];
    await _prefs.remove(prefsKey);
  }

  /// Folds entries that came from Drive into what is stored *now* (not what
  /// was read when the sync started), so a name added while a sync was in
  /// flight is never lost. Returns whether anything on the device changed.
  @override
  Future<bool> mergeIn(List<PrayerItem> remote) async {
    final current = readAll();
    final merged = mergePrayerLists(current, remote, now: _clock());
    if (samePrayerLists(current, merged)) return false;
    await writeAll(merged);
    return true;
  }
}
