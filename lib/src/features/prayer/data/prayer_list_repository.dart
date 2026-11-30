import 'package:basic_bible/src/features/prayer/models/prayer_item.dart';
import 'package:basic_bible/src/features/sync/data/prayer_merge_engine.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Where the prayer list lives on the device: a string list in
/// SharedPreferences, one JSON entry per element, tombstones included.
///
/// Both the screen's view model and the Drive sync go through this class, so
/// there is one place that knows the storage format.
class PrayerListRepository {
  PrayerListRepository(this._prefs, {int Function()? clock})
    : _clock = clock ?? (() => DateTime.now().millisecondsSinceEpoch);

  static const String prefsKey = 'prayer_list';

  final SharedPreferences _prefs;
  final int Function() _clock;

  /// Every stored entry (removed ones too), in display order. Unreadable
  /// entries are skipped rather than failing the whole list.
  List<PrayerItem> readAll() {
    final items = <PrayerItem>[];
    for (final raw in _prefs.getStringList(prefsKey) ?? const <String>[]) {
      final item = PrayerItem.tryParse(raw);
      if (item != null) items.add(item);
    }
    return items..sort(comparePrayerItems);
  }

  Future<void> writeAll(List<PrayerItem> items) async {
    final kept = purgeExpiredTombstones(items, now: _clock())
      ..sort(comparePrayerItems);
    await _prefs.setStringList(prefsKey, [
      for (final item in kept) item.toJsonString(),
    ]);
  }

  /// Folds entries that came from Drive into what is stored *now* (not what
  /// was read when the sync started), so a name added while a sync was in
  /// flight is never lost. Returns whether anything on the device changed.
  Future<bool> mergeIn(List<PrayerItem> remote) async {
    final current = readAll();
    final merged = mergePrayerLists(current, remote, now: _clock());
    if (samePrayerLists(current, merged)) return false;
    await writeAll(merged);
    return true;
  }
}
