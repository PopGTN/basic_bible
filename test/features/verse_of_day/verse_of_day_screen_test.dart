import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/verse_of_day/application/local_date_view_model.dart';
import 'package:basic_bible/src/features/verse_of_day/application/verse_of_day_view_model.dart';
import 'package:basic_bible/src/features/verse_of_day/data/verse_of_day_schedule.dart';
import 'package:basic_bible/src/features/verse_of_day/presentation/verse_of_day_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FixedDate extends LocalDateNotifier {
  @override
  LocalDate build() => (year: 2026, month: 12, day: 6);
}

/// A fake verse per day: "Psalms M:D" with the text "Verse for M/D".
VerseOfDay _verseFor(LocalDate date) => VerseOfDay(
  entry: VerseOfDayEntry(
    bookId: 'PSA',
    chapter: date.month,
    firstVerse: date.day,
    lastVerse: date.day,
  ),
  translationId: 'kjv',
  bookName: 'Psalms',
  text: 'Verse for ${date.month}/${date.day}',
);

Future<void> _pump(WidgetTester tester) async {
  tester.view.physicalSize = const Size(400, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        localDateProvider.overrideWith(_FixedDate.new),
        verseOfDayOnProvider.overrideWith(
          (ref, date) => AsyncData(_verseFor(date)),
        ),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: const VerseOfDayScreen(),
      ),
    ),
  );
  await tester.pump();
}

IconButton _button(WidgetTester tester, String tooltip) => tester.widget(
  find.ancestor(of: find.byTooltip(tooltip), matching: find.byType(IconButton)),
);

void main() {
  test('addDays and daysBetween cross month and year ends', () {
    expect(addDays((year: 2027, month: 1, day: 1), -1), (
      year: 2026,
      month: 12,
      day: 31,
    ));
    expect(addDays((year: 2028, month: 2, day: 28), 1), (
      year: 2028,
      month: 2,
      day: 29,
    ));
    expect(
      daysBetween(
        (year: 2026, month: 3, day: 1),
        (year: 2026, month: 3, day: 9),
      ),
      8,
    );
    expect(
      daysBetween(
        (year: 2026, month: 3, day: 9),
        (year: 2026, month: 3, day: 1),
      ),
      -8,
    );
  });

  testWidgets('shows today first, with the previous days listed', (
    tester,
  ) async {
    await _pump(tester);
    expect(find.text('Today · Sunday, December 6'), findsOneWidget);
    expect(find.text('Verse for 12/6'), findsOneWidget);
    expect(find.text('Previous days'), findsOneWidget);
    // Yesterday is the first row of the list.
    expect(find.text('Psalms 12:5'), findsOneWidget);
    // There is no tomorrow.
    expect(_button(tester, 'Next day').onPressed, isNull);
  });

  testWidgets('tapping a previous day shows its verse; Next returns', (
    tester,
  ) async {
    await _pump(tester);
    await tester.tap(find.text('Psalms 12:4'));
    await tester.pumpAndSettle();
    expect(find.text('Friday, December 4'), findsOneWidget);
    // In the card (and still in the list below it).
    expect(find.text('Psalms 12:4  ·  KJV'), findsOneWidget);

    await tester.tap(find.byTooltip('Next day'));
    await tester.pump();
    expect(find.text('Yesterday · Saturday, December 5'), findsOneWidget);
    await tester.tap(find.byTooltip('Next day'));
    await tester.pump();
    expect(find.text('Today · Sunday, December 6'), findsOneWidget);
  });

  testWidgets('the previous-day arrow crosses into last month', (tester) async {
    await _pump(tester);
    for (var i = 0; i < 6; i++) {
      await tester.tap(find.byTooltip('Previous day'));
      await tester.pump();
    }
    expect(find.text('Monday, November 30'), findsOneWidget);
    expect(find.text('Psalms 11:30  ·  KJV'), findsOneWidget);
  });

  testWidgets('has no overflow with very large system text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _pump(tester);
    expect(tester.takeException(), isNull);
  });
}
