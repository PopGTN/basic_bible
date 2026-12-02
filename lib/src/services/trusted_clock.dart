import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// The device clock, corrected by Google's.
///
/// Sync resolves conflicts by "newest change wins", so every change is
/// stamped with a time. A device whose clock is wrong (a month ahead, say)
/// would otherwise win every conflict until real time caught up. Each Drive
/// response carries Google's time in its `Date` header; the difference from
/// the device clock is remembered (also across restarts) and added to every
/// stamp.
///
/// App-wide like [FontSizeService]: stamps are taken in places (the
/// database, stores) that have no Riverpod `ref`. Call [load] before
/// `runApp`.
class TrustedClock {
  TrustedClock._();

  static final TrustedClock instance = TrustedClock._();

  static const prefsKey = 'trusted_clock_offset_ms';

  /// Smaller differences are ordinary clock drift and network delay; the
  /// device clock is then trusted as is.
  static const ignoreBelow = Duration(minutes: 2);

  /// Smaller changes to a known offset are not worth a disk write.
  static const _minChange = Duration(seconds: 30);

  SharedPreferences? _prefs;
  int _offsetMs = 0;

  /// How far the device clock is behind Google's (negative: ahead).
  Duration get offset => Duration(milliseconds: _offsetMs);

  void load(SharedPreferences prefs) {
    _prefs = prefs;
    _offsetMs = prefs.getInt(prefsKey) ?? 0;
  }

  DateTime now() => DateTime.now().add(offset);

  int nowMillis() => DateTime.now().millisecondsSinceEpoch + _offsetMs;

  /// Learns the offset from an HTTP `Date` header ([httpDate]) received at
  /// [receivedAt] on the device clock.
  void observeServerTime(String? httpDate, {DateTime? receivedAt}) {
    final server = parseHttpDate(httpDate);
    if (server == null) return;
    final device = receivedAt ?? DateTime.now();
    var skew = server.difference(device).inMilliseconds;
    if (skew.abs() < ignoreBelow.inMilliseconds) skew = 0;
    if ((skew - _offsetMs).abs() < _minChange.inMilliseconds) return;
    _offsetMs = skew;
    _prefs?.setInt(prefsKey, skew);
  }

  /// Only for tests.
  void resetForTest() {
    _prefs = null;
    _offsetMs = 0;
  }
}

const _months = {
  'Jan': 1, 'Feb': 2, 'Mar': 3, 'Apr': 4, 'May': 5, 'Jun': 6, //
  'Jul': 7, 'Aug': 8, 'Sep': 9, 'Oct': 10, 'Nov': 11, 'Dec': 12,
};

final _httpDate = RegExp(
  r'^\w{3}, (\d{2}) (\w{3}) (\d{4}) (\d{2}):(\d{2}):(\d{2}) GMT$',
);

/// Parses an RFC 7231 date (`Tue, 01 Dec 2026 20:29:33 GMT`). `dart:io`'s
/// `HttpDate` would do, but is not available on the web.
DateTime? parseHttpDate(String? value) {
  final match = _httpDate.firstMatch(value?.trim() ?? '');
  final month = _months[match?.group(2)];
  if (match == null || month == null) return null;
  int part(int i) => int.parse(match.group(i)!);
  return DateTime.utc(part(3), month, part(1), part(4), part(5), part(6));
}

/// An HTTP client that feeds every response's `Date` header to
/// [TrustedClock]. Wraps the shared Drive client, so the clock is corrected
/// by the sync's own requests at no extra cost.
class ClockObservingClient extends http.BaseClient {
  ClockObservingClient(this._inner, {TrustedClock? clock})
    : _clock = clock ?? TrustedClock.instance;

  final http.Client _inner;
  final TrustedClock _clock;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final response = await _inner.send(request);
    _clock.observeServerTime(response.headers['date']);
    return response;
  }

  @override
  void close() => _inner.close();
}
