import 'dart:convert';

import 'package:basic_bible/src/features/hymns/models/hymn_library_entry.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:basic_bible/src/services/trusted_clock.dart';

/// What an installed book looked like at the last hymn library sync, to
/// tell edits made here (install, remove, rename, re-import) from changes
/// that arrived from other devices.
typedef InstalledBookSnapshot = ({
  String title,
  String? shortTitle,
  String? sha256,
});

/// Device-side state of the hymn library sync, in SharedPreferences:
///
/// - the account's book list as agreed at the last sync (tombstones
///   included). Books on it that are not installed here are offered as
///   "From your other devices";
/// - the installed books as they were at the last sync.
class HymnLibrarySyncStore {
  HymnLibrarySyncStore(this._prefs);

  static const accountKey = 'hymn_library_account';
  static const baselineKey = 'hymn_library_baseline';

  final SharedPreferences _prefs;
  List<HymnLibraryEntry>? _account;

  List<HymnLibraryEntry> readAccount() =>
      _account ??= List.unmodifiable(_decodeList(_prefs.getString(accountKey)));

  Future<void> writeAccount(List<HymnLibraryEntry> entries) {
    _account = List.unmodifiable(entries);
    return _prefs.setString(
      accountKey,
      jsonEncode([for (final entry in entries) entry.toJson()]),
    );
  }

  /// Takes a book off the account's list (a tombstone the next sync
  /// spreads to the other devices). Installed copies are not touched.
  Future<void> markRemoved(String id, {int? at}) {
    final now = at ?? TrustedClock.instance.nowMillis();
    return writeAccount([
      for (final entry in readAccount())
        entry.id == id
            ? entry.copyWith(
                removed: true,
                clearContentFile: true,
                updatedAt: now,
              )
            : entry,
    ]);
  }

  /// Null until the first hymn library sync on this device.
  Map<String, InstalledBookSnapshot>? readBaseline() {
    final raw = _prefs.getString(baselineKey);
    if (raw == null) return null;
    try {
      return {
        for (final MapEntry(:key, :value)
            in (jsonDecode(raw) as Map<String, dynamic>).entries)
          if (value case {'title': final String title})
            key: (
              title: title,
              shortTitle: value['shortTitle'] as String?,
              sha256: value['sha256'] as String?,
            ),
      };
    } on Object {
      return null; // unreadable: behave like a first sync
    }
  }

  Future<void> writeBaseline(Map<String, InstalledBookSnapshot> installed) =>
      _prefs.setString(
        baselineKey,
        jsonEncode({
          for (final MapEntry(:key, :value) in installed.entries)
            key: {
              'title': value.title,
              'shortTitle': value.shortTitle,
              'sha256': value.sha256,
            },
        }),
      );

  /// Forgets the synced list and baseline. The next sync starts over from
  /// the books installed on this device.
  Future<void> clear() async {
    _account = const [];
    await _prefs.remove(accountKey);
    await _prefs.remove(baselineKey);
  }

  static List<HymnLibraryEntry> _decodeList(String? raw) {
    if (raw == null) return const [];
    try {
      return [
        for (final json in jsonDecode(raw) as List)
          if (HymnLibraryEntry.tryFromJson(json) case final entry?) entry,
      ];
    } on Object {
      return const [];
    }
  }
}
