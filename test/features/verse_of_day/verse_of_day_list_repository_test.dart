import 'dart:convert';

import 'package:basic_bible/src/features/verse_of_day/data/verse_of_day_list_repository.dart';
import 'package:basic_bible/src/features/verse_of_day/data/verse_of_day_schedule.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

List<String> _list(String reference) => List.filled(366, reference);

String _file({
  List<String>? references,
  Map<String, List<String>>? years,
  int schemaVersion = 1,
  String format = VerseOfDaySchedule.jsonFormat,
}) => jsonEncode({
  'format': format,
  'schemaVersion': schemaVersion,
  'references': references ?? _list('JHN 3:16'),
  if (years != null) 'years': years,
});

void main() {
  group('VerseOfDaySchedule.fromJson', () {
    test('reads the default list and a list for one year', () {
      final schedule = VerseOfDaySchedule.fromJson(
        jsonDecode(
          _file(
            references: _list('JHN 3:16'),
            years: {'2027': _list('PSA 23:1')},
          ),
        ),
      );
      expect(schedule.entryFor(2026, 5, 5).toString(), 'JHN 3:16');
      expect(schedule.entryFor(2027, 5, 5).toString(), 'PSA 23:1');
      expect(schedule.entryFor(2028, 5, 5).toString(), 'JHN 3:16');
    });

    test('refuses a list that is not exactly 366 entries', () {
      expect(
        () => VerseOfDaySchedule.fromJson(
          jsonDecode(_file(references: _list('JHN 3:16').sublist(1))),
        ),
        throwsFormatException,
      );
    });

    test('refuses a malformed reference anywhere in the list', () {
      final refs = _list('JHN 3:16')..[200] = 'John 3:16';
      expect(
        () => VerseOfDaySchedule.fromJson(jsonDecode(_file(references: refs))),
        throwsFormatException,
      );
    });

    test('refuses a bad year list even when the default list is fine', () {
      expect(
        () => VerseOfDaySchedule.fromJson(
          jsonDecode(
            _file(
              years: {
                '2027': ['JHN 3:16'],
              },
            ),
          ),
        ),
        throwsFormatException,
      );
    });

    test('refuses other files and formats from a newer app', () {
      expect(
        () => VerseOfDaySchedule.fromJson(jsonDecode(_file(format: 'x'))),
        throwsFormatException,
      );
      expect(
        () => VerseOfDaySchedule.fromJson(jsonDecode(_file(schemaVersion: 2))),
        throwsFormatException,
      );
      expect(() => VerseOfDaySchedule.fromJson([1, 2]), throwsFormatException);
    });
  });

  group('VerseOfDayListRepository', () {
    late SharedPreferences prefs;
    late DateTime now;
    late String served;
    late int status;

    VerseOfDayListRepository build() => VerseOfDayListRepository(
      prefs: prefs,
      url: Uri.parse('https://example.org/votd.json'),
      now: () => now,
      client: MockClient((_) async {
        return http.Response(served, status);
      }),
    );

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      now = DateTime(2027, 1, 1, 9);
      served = _file(references: _list('PSA 23:1'));
      status = 200;
    });

    test('has nothing cached and is due on first run', () {
      final repo = build();
      expect(repo.loadCached(), isNull);
      expect(repo.isStale, isTrue);
    });

    test('downloads, caches and reports the list as changed', () async {
      final repo = build();
      expect(await repo.refresh(), isTrue);
      expect(repo.loadCached()!.entryFor(2027, 1, 1).toString(), 'PSA 23:1');
      expect(repo.isStale, isFalse);
      // Same file again: nothing new to show.
      expect(await repo.refresh(), isFalse);
    });

    test('is due again after a day, not before', () async {
      final repo = build();
      await repo.refresh();
      now = now.add(const Duration(hours: 23));
      expect(repo.isStale, isFalse);
      now = now.add(const Duration(hours: 2));
      expect(repo.isStale, isTrue);
    });

    test('a bad download never replaces a good cached list', () async {
      final repo = build();
      await repo.refresh();

      served = _file(references: _list('JHN 3:16').sublist(10));
      expect(await repo.refresh(), isFalse);
      served = '<html>not json</html>';
      expect(await repo.refresh(), isFalse);
      status = 500;
      expect(await repo.refresh(), isFalse);

      expect(repo.loadCached()!.entryFor(2027, 1, 1).toString(), 'PSA 23:1');
    });

    test('an offline failure is quiet and leaves no cache', () async {
      final repo = VerseOfDayListRepository(
        prefs: prefs,
        url: Uri.parse('https://example.org/votd.json'),
        client: MockClient((_) async => throw http.ClientException('offline')),
      );
      expect(await repo.refresh(), isFalse);
      expect(repo.loadCached(), isNull);
    });

    test('waits before retrying after a failure', () async {
      final repo = build();
      status = 500;
      expect(await repo.refresh(), isFalse);
      expect(repo.isStale, isFalse);
      now = now.add(VerseOfDayListRepository.retryInterval);
      expect(repo.isStale, isTrue);
      status = 200;
      expect(await repo.refresh(), isTrue);
    });

    test('overlapping refreshes share one download', () async {
      var requests = 0;
      final repo = VerseOfDayListRepository(
        prefs: prefs,
        url: Uri.parse('https://example.org/votd.json'),
        now: () => now,
        client: MockClient((_) async {
          requests++;
          return http.Response(served, 200);
        }),
      );
      final results = await Future.wait([repo.refresh(), repo.refresh()]);
      expect(results, [isTrue, isTrue]);
      expect(requests, 1);
    });

    test('refuses plain http', () async {
      final repo = VerseOfDayListRepository(
        prefs: prefs,
        url: Uri.parse('http://example.org/votd.json'),
        client: MockClient((_) async => http.Response(served, 200)),
      );
      expect(await repo.refresh(), isFalse);
      expect(repo.loadCached(), isNull);
    });

    test('discards a saved copy that no longer validates', () async {
      SharedPreferences.setMockInitialValues({
        'verse_of_day_list_body': '{"format":"nope"}',
      });
      prefs = await SharedPreferences.getInstance();
      final repo = build();
      expect(repo.loadCached(), isNull);
      expect(prefs.getString('verse_of_day_list_body'), isNull);
    });
  });
}
