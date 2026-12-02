import 'package:basic_bible/src/services/trusted_clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final clock = TrustedClock.instance;
  final device = DateTime.utc(2026, 12, 1, 20, 0, 0);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    clock
      ..resetForTest()
      ..load(await SharedPreferences.getInstance());
  });
  tearDown(clock.resetForTest);

  test('parses HTTP dates and rejects anything else', () {
    expect(
      parseHttpDate('Tue, 01 Dec 2026 20:29:33 GMT'),
      DateTime.utc(2026, 12, 1, 20, 29, 33),
    );
    expect(parseHttpDate('yesterday'), isNull);
    expect(parseHttpDate(null), isNull);
  });

  test('a device a month ahead is corrected, and it is remembered', () async {
    // Google says 1 Nov while the device says 1 Dec.
    clock.observeServerTime(
      'Sun, 01 Nov 2026 20:00:00 GMT',
      receivedAt: device,
    );
    expect(clock.offset, -const Duration(days: 30));

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getInt(TrustedClock.prefsKey), clock.offset.inMilliseconds);
    clock
      ..resetForTest()
      ..load(prefs);
    expect(clock.offset, -const Duration(days: 30), reason: 'after restart');
  });

  test('ordinary drift and network delay are ignored', () {
    clock.observeServerTime(
      'Tue, 01 Dec 2026 20:01:00 GMT', // a minute off
      receivedAt: device,
    );
    expect(clock.offset, Duration.zero);
  });

  test('a corrected clock goes back to zero once the device is right', () {
    clock.observeServerTime(
      'Sun, 01 Nov 2026 20:00:00 GMT',
      receivedAt: device,
    );
    clock.observeServerTime(
      'Tue, 01 Dec 2026 20:00:05 GMT',
      receivedAt: device,
    );
    expect(clock.offset, Duration.zero);
  });

  test('the Drive client feeds response dates to the clock', () async {
    final client = ClockObservingClient(
      MockClient(
        (_) async => http.Response(
          '{}',
          200,
          headers: {'date': 'Sun, 01 Nov 2026 20:00:00 GMT'},
        ),
      ),
    );
    await client.get(Uri.https('www.googleapis.com', '/drive/v3/files'));
    expect(clock.offset.inDays, lessThan(-20));
  });
}
