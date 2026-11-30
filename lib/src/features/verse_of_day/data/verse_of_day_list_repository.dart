import 'dart:convert';

import 'package:basic_bible/src/features/verse_of_day/data/verse_of_day_schedule.dart';
import 'package:basic_bible/src/services/verified_download.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Keeps the Verse of the Day list up to date without an app update.
///
/// The list is a small JSON file in the bible-data repository. The app:
///
/// 1. always has the list bundled in the app, so it works on first launch and
///    offline;
/// 2. downloads the published list at most once a day and keeps the last good
///    copy on the device;
/// 3. refuses anything that is not a complete, valid list (wrong size, bad
///    reference, newer format) and keeps what it had.
///
/// A failed download is never shown to the reader; they simply keep seeing the
/// verse from the cached or bundled list.
class VerseOfDayListRepository {
  VerseOfDayListRepository({
    required SharedPreferences prefs,
    http.Client? client,
    Uri? url,
    DateTime Function() now = DateTime.now,
  }) : _prefs = prefs,
       _client = client ?? http.Client(),
       _url = url ?? Uri.parse(defaultUrl),
       _now = now;

  static const String defaultUrl = String.fromEnvironment(
    'VERSE_OF_DAY_URL',
    defaultValue:
        'https://raw.githubusercontent.com/PopGTN/bible-data/main/catalog/production/verse-of-the-day.json',
  );

  /// How often a new copy is requested. The file changes about once a year, so
  /// this only has to be often enough to pick up a correction quickly.
  static const Duration refreshInterval = Duration(hours: 24);

  /// The real file is about 5 KB; anything near this size is not our file.
  static const int maxBytes = 256 * 1024;

  static const String _bodyKey = 'verse_of_day_list_body';
  static const String _fetchedAtKey = 'verse_of_day_list_fetched_at';

  final SharedPreferences _prefs;
  final http.Client _client;
  final Uri _url;
  final DateTime Function() _now;

  /// The last good downloaded list, or null if there is none (or the saved
  /// copy no longer passes validation, in which case it is discarded).
  VerseOfDaySchedule? loadCached() {
    final body = _prefs.getString(_bodyKey);
    if (body == null) return null;
    try {
      return VerseOfDaySchedule.fromJson(jsonDecode(body));
    } on FormatException {
      _prefs.remove(_bodyKey);
      _prefs.remove(_fetchedAtKey);
      return null;
    }
  }

  /// Whether it is time to look for a newer list.
  bool get isStale {
    final millis = _prefs.getInt(_fetchedAtKey);
    if (millis == null) return true;
    final age = _now().difference(DateTime.fromMillisecondsSinceEpoch(millis));
    // A negative age means the clock moved backwards; refresh to be safe.
    return age.isNegative || age >= refreshInterval;
  }

  /// Downloads the published list. Returns true if it differs from the saved
  /// copy (so the caller should rebuild), false if it is the same or could not
  /// be used. Never throws: this runs in the background.
  Future<bool> refresh() async {
    try {
      final bytes = await fetchVerifiedHttps(
        _url,
        client: _client,
        maxBytes: maxBytes,
      );
      final body = utf8.decode(bytes);
      // Validate before saving, so a bad file can never replace a good one.
      VerseOfDaySchedule.fromJson(jsonDecode(body));
      final changed = body != _prefs.getString(_bodyKey);
      await _prefs.setString(_bodyKey, body);
      await _prefs.setInt(_fetchedAtKey, _now().millisecondsSinceEpoch);
      return changed;
    } on Object {
      // Offline, server error, corrupt or unsupported file: keep what we have.
      return false;
    }
  }
}
