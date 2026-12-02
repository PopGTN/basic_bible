import 'dart:convert';

import 'package:basic_bible/src/features/prayer/models/prayer_item.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// When each prayer was last prayed for in Pray mode, on this device only.
///
/// Kept out of the synced prayer on purpose: it changes every session, and
/// as part of the synced record a session on one device could overwrite an
/// edit made on another (newest whole record wins).
class PrayerActivityStore {
  PrayerActivityStore(this._prefs);

  static const prefsKey = 'prayer_last_prayed';

  final SharedPreferences _prefs;
  Map<String, int>? _cache;

  Map<String, int> _all() => _cache ??= _load();

  Map<String, int> _load() {
    try {
      final decoded = jsonDecode(_prefs.getString(prefsKey) ?? '{}');
      return {
        for (final MapEntry(:key, :value) in (decoded as Map).entries)
          if (key is String && value is int) key: value,
      };
    } on Object {
      return {};
    }
  }

  int? lastPrayedAt(String id) => _all()[id];

  Future<void> recordPrayed(String id, int at) {
    _cache = {..._all(), id: at};
    return _prefs.setString(prefsKey, jsonEncode(_cache));
  }

  /// The order to pray in: never prayed for first, then least recently,
  /// then oldest.
  List<PrayerItem> prayingOrder(Iterable<PrayerItem> prayers) {
    final last = _all();
    return prayers.toList()..sort((a, b) {
      final byPrayed = (last[a.id] ?? 0).compareTo(last[b.id] ?? 0);
      return byPrayed != 0 ? byPrayed : comparePrayerItems(a, b);
    });
  }

  /// Drops entries for prayers that no longer exist.
  Future<void> forgetAllExcept(Set<String> ids) async {
    final all = _all();
    if (all.keys.every(ids.contains)) return;
    _cache = {
      for (final MapEntry(:key, :value) in all.entries)
        if (ids.contains(key)) key: value,
    };
    await _prefs.setString(prefsKey, jsonEncode(_cache));
  }

  Future<void> clear() async {
    _cache = {};
    await _prefs.remove(prefsKey);
  }
}
