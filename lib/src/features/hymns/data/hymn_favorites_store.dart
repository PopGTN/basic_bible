import 'dart:async';
import 'dart:convert';

import 'package:basic_bible/src/features/hymns/models/hymn_favorite.dart';
import 'package:basic_bible/src/features/sync/data/lww_document_sync.dart';
import 'package:basic_bible/src/features/sync/models/lww.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:basic_bible/src/services/trusted_clock.dart';

/// Favourite hymns of every book, with when each was starred or unstarred,
/// in one SharedPreferences entry. One instance is shared (a provider) by
/// the screens and the Drive sync, so the parsed list stays in memory.
class HymnFavoritesStore implements LwwStore<HymnFavorite> {
  HymnFavoritesStore(this._prefs, {int Function()? clock})
    : _clock = clock ?? (() => TrustedClock.instance.nowMillis());

  static const prefsKey = 'hymn_favorite_entries';

  /// Before sync, each book kept a plain list of numbers under
  /// `hymn_favorites_<bookId>`. Read once and moved into [prefsKey].
  static const legacyPrefix = 'hymn_favorites_';

  final SharedPreferences _prefs;
  final int Function() _clock;
  List<HymnFavorite>? _cache;

  @override
  List<HymnFavorite> readAll() => _cache ??= List.unmodifiable(_load());

  /// The starred numbers of one book.
  Set<int> numbersFor(String bookId) => {
    for (final favorite in readAll())
      if (favorite.starred && favorite.bookId == bookId) favorite.number,
  };

  Future<void> setStarred(String bookId, int number, bool starred) {
    final key = HymnFavorite.keyFor(bookId, number);
    return _write([
      for (final favorite in readAll())
        if (favorite.key != key) favorite,
      HymnFavorite(
        bookId: bookId,
        number: number,
        starred: starred,
        updatedAt: _clock(),
      ),
    ]);
  }

  @override
  Future<bool> mergeIn(List<HymnFavorite> remote) async {
    final current = readAll();
    final merged = mergeLww(current, remote, now: _clock());
    if (encodeLwwDoc(0, merged) == encodeLwwDoc(0, current)) return false;
    await _write(merged);
    return true;
  }

  /// Forgets every favourite on this device (no tombstones, so a sync
  /// brings the account's favourites back if favourites still sync).
  Future<void> clear() async {
    _cache = const [];
    await _prefs.remove(prefsKey);
  }

  Future<void> _write(List<HymnFavorite> favorites) async {
    final kept = purgeLwwTombstones(favorites, now: _clock());
    _cache = List.unmodifiable(kept);
    await _prefs.setString(
      prefsKey,
      jsonEncode([for (final favorite in kept) favorite.toJson()]),
    );
  }

  List<HymnFavorite> _load() {
    final raw = _prefs.getString(prefsKey);
    final favorites = <HymnFavorite>[];
    if (raw != null) {
      try {
        for (final entry in jsonDecode(raw) as List) {
          if (HymnFavorite.tryFromJson(entry) case final favorite?) {
            favorites.add(favorite);
          }
        }
      } on Object {
        // Unreadable: start over rather than fail the Hymns tab.
      }
    }
    return _migrateLegacy(favorites);
  }

  /// Moves pre-sync favourites over, stamped as changed "at the dawn of
  /// time": they merge in everywhere, but any real unstar on another device
  /// still wins.
  List<HymnFavorite> _migrateLegacy(List<HymnFavorite> favorites) {
    final legacyKeys = [
      for (final key in _prefs.getKeys())
        if (key.startsWith(legacyPrefix)) key,
    ];
    if (legacyKeys.isEmpty) return favorites;
    final byKey = {for (final favorite in favorites) favorite.key: favorite};
    for (final key in legacyKeys) {
      final bookId = key.substring(legacyPrefix.length);
      for (final value in _prefs.getStringList(key) ?? const <String>[]) {
        final number = int.tryParse(value);
        if (number == null) continue;
        byKey.putIfAbsent(
          HymnFavorite.keyFor(bookId, number),
          () => HymnFavorite(
            bookId: bookId,
            number: number,
            starred: true,
            updatedAt: 0,
          ),
        );
      }
    }
    final migrated = byKey.values.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    // Save the merged list before dropping the old keys, so nothing is lost
    // if the app is killed in between.
    unawaited(
      _prefs
          .setString(
            prefsKey,
            jsonEncode([for (final favorite in migrated) favorite.toJson()]),
          )
          .then((_) => Future.wait(legacyKeys.map(_prefs.remove))),
    );
    return migrated;
  }
}
