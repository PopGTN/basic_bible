import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/home/application/view_models/continue_reading_view_model.dart';
import 'package:basic_bible/src/features/home/application/view_models/home_navigation_view_model.dart';
import 'package:basic_bible/src/features/home/presentation/home_tab.dart';
import 'package:basic_bible/src/features/verse_of_day/application/local_date_view_model.dart';
import 'package:basic_bible/src/features/verse_of_day/application/verse_of_day_view_model.dart';
import 'package:basic_bible/src/features/verse_of_day/data/verse_of_day_schedule.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

class _FixedDate extends LocalDateNotifier {
  @override
  LocalDate build() => (year: 2026, month: 12, day: 25);
}

const _verse = VerseOfDay(
  entry: VerseOfDayEntry(
    bookId: 'LUK',
    chapter: 2,
    firstVerse: 11,
    lastVerse: 11,
  ),
  translationId: 'kjv',
  bookName: 'Luke',
  text: 'For unto you is born this day a Saviour.',
);

Future<ProviderContainer> _pump(
  WidgetTester tester, {
  AsyncValue<VerseOfDay?> verse = const AsyncData(_verse),
  Size size = const Size(400, 800),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: [
      localDateProvider.overrideWith(_FixedDate.new),
      homeTabIndexProvider.overrideWith((ref) => HomeTabs.home),
      todaysVerseProvider.overrideWithValue(verse),
      continueReadingProvider.overrideWithValue((
        bookName: 'John',
        chapter: 3,
        translationId: 'web',
      )),
    ],
  );
  addTearDown(container.dispose);
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const Scaffold(body: HomeTab()),
      ),
      GoRoute(
        path: '/home/verse-of-the-day',
        builder: (_, _) => const Text('verse screen'),
      ),
      GoRoute(
        path: '/home/notes',
        builder: (_, _) => const Text('notes screen'),
      ),
    ],
  );
  // Some tests pump twice; unmount the previous app first so its GoRouter's
  // navigator key is gone before the new router uses its own.
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        routerConfig: router,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
      ),
    ),
  );
  await tester.pump();
  return container;
}

void main() {
  testWidgets('shows the date, the verse of the day and the shortcuts', (
    tester,
  ) async {
    await _pump(tester);
    expect(find.text('Friday, December 25'), findsOneWidget);
    expect(find.text(_verse.text), findsOneWidget);
    expect(find.text('Luke 2:11  ·  KJV'), findsOneWidget);
    expect(find.text('John 3  ·  WEB'), findsOneWidget);
    for (final label in ['Notes', 'Prayer List', 'Hymns', 'Settings']) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
  });

  testWidgets('has no overflow on a small phone or a wide window', (
    tester,
  ) async {
    await _pump(tester, size: const Size(320, 568));
    expect(tester.takeException(), isNull);
    await _pump(tester, size: const Size(1400, 900));
    expect(tester.takeException(), isNull);
  });

  testWidgets('has no overflow with very large system text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _pump(tester, size: const Size(360, 740));
    expect(tester.takeException(), isNull);
  });

  testWidgets('leaves the verse card out while loading or if unavailable', (
    tester,
  ) async {
    await _pump(tester, verse: const AsyncData(null));
    expect(find.text(_verse.text), findsNothing);
    expect(find.text('Notes'), findsOneWidget);

    await _pump(tester, verse: AsyncError('boom', StackTrace.empty));
    expect(find.text(_verse.text), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tapping the verse opens the Verse of the Day screen', (
    tester,
  ) async {
    await _pump(tester);
    await tester.tap(find.text(_verse.text));
    await tester.pumpAndSettle();
    expect(find.text('verse screen'), findsOneWidget);
  });

  testWidgets('Continue reading and Hymns switch tab; Notes opens a screen', (
    tester,
  ) async {
    final container = await _pump(tester);

    await tester.tap(find.text('Continue reading'));
    expect(container.read(homeTabIndexProvider), HomeTabs.bible);

    await tester.tap(find.text('Hymns'));
    expect(container.read(homeTabIndexProvider), HomeTabs.hymns);

    await tester.ensureVisible(find.text('Notes'));
    await tester.tap(find.text('Notes'));
    await tester.pumpAndSettle();
    expect(find.text('notes screen'), findsOneWidget);
  });
}
