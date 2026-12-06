import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/prayer/application/prayer_reminder.dart';
import 'package:basic_bible/src/features/prayer/models/prayer_item.dart';
import 'package:basic_bible/src/features/prayer/presentation/pray_mode_screen.dart';
import 'package:basic_bible/src/features/prayer/presentation/prayer_editor_screen.dart';
import 'package:basic_bible/src/features/prayer/presentation/prayer_list_screen.dart';
import 'package:basic_bible/src/services/shared_preferences_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _NoReminder implements PrayerReminderScheduler {
  @override
  bool get isSupported => false;
  @override
  Future<bool> scheduleDaily(
    TimeOfDay time,
    PrayerReminderText text, {
    bool askPermission = true,
  }) async => false;
  @override
  Future<void> cancel() async {}
}

Future<void> _pumpApp(
  WidgetTester tester, {
  List<String>? prayers,
  PrayerVerse? firstVerse,
}) async {
  SharedPreferences.setMockInitialValues({
    if (prayers != null)
      'prayer_list': [
        for (final (i, title) in prayers.indexed)
          PrayerItem(
            id: 'p$i',
            title: title,
            verse: i == 0 ? firstVerse : null,
            createdAt: i,
            updatedAt: i,
          ).toJsonString(),
      ],
  });
  final prefs = await SharedPreferences.getInstance();
  final router = GoRouter(
    initialLocation: PrayerListScreen.routePath,
    routes: [
      GoRoute(
        path: '/home',
        builder: (_, _) => const SizedBox(),
        routes: [
          GoRoute(
            path: 'prayer-list',
            builder: (_, _) => const PrayerListScreen(),
            routes: [
              GoRoute(
                path: 'new',
                builder: (_, _) => const PrayerEditorScreen(),
              ),
              GoRoute(path: 'pray', builder: (_, _) => const PrayModeScreen()),
              GoRoute(
                path: ':id',
                builder: (_, state) =>
                    PrayerEditorScreen(prayerId: state.pathParameters['id']),
              ),
            ],
          ),
        ],
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        prayerReminderSchedulerProvider.overrideWithValue(_NoReminder()),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  _largeTextMain();
  testWidgets('add a prayer with details through the editor', (tester) async {
    await _pumpApp(tester);
    expect(find.text('Your prayer list is empty'), findsOneWidget);

    await tester.tap(find.text('Add prayer'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'Mary');
    await tester.enterText(find.byType(TextField).at(1), 'Surgery on Friday');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Mary'), findsOneWidget);
    expect(find.text('Surgery on Friday'), findsOneWidget);
    expect(find.text('Praying (1)'), findsOneWidget);
    expect(find.text('Discard your changes?'), findsNothing);
  });

  testWidgets('leaving with unsaved text asks first', (tester) async {
    await _pumpApp(tester);
    await tester.tap(find.text('Add prayer'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Mary');
    await tester.pump();

    // The app bar's back button…
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Discard your changes?'), findsOneWidget);
    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();
    expect(find.text('Mary'), findsOneWidget);

    // …and the system back (Android back gesture).
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(find.text('Your prayer list is empty'), findsOneWidget);
  });

  testWidgets('pray mode goes through every prayer with Next, then says Amen', (
    tester,
  ) async {
    await _pumpApp(tester, prayers: ['Mary', 'John']);
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();

    expect(find.text('1 of 2'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Next'));
    await tester.pumpAndSettle();
    expect(find.text('2 of 2'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Next'));
    await tester.pumpAndSettle();

    expect(find.text('You prayed for 2 prayers.'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('Praying (2)'), findsOneWidget);
  });

  testWidgets('an answered prayer moves to the Answered tab', (tester) async {
    await _pumpApp(tester, prayers: ['New job']);
    await tester.tap(find.text('New job'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark as answered'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Started Monday');
    await tester.tap(find.widgetWithText(FilledButton, 'Mark as answered'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('Praying (0)'), findsOneWidget);
    await tester.tap(find.text('Answered (1)'));
    await tester.pumpAndSettle();
    expect(find.text('New job'), findsOneWidget);
    expect(find.text('Started Monday'), findsOneWidget);
  });

  testWidgets('cards span the list with or without a verse', (tester) async {
    await _pumpApp(tester, prayers: ['Mary']);
    final startCard = tester.getSize(find.byType(Card).first).width;
    final prayerCard = tester.getSize(
      find.ancestor(of: find.text('Mary'), matching: find.byType(Card)),
    );
    expect(prayerCard.width, startCard);
  });

  testWidgets('swiping moves to the next prayer card', (tester) async {
    await _pumpApp(tester, prayers: ['Mary', 'John']);
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    expect(find.text('1 of 2'), findsOneWidget);

    await tester.fling(find.byType(PageView), const Offset(-600, 0), 1500);
    await tester.pumpAndSettle();
    expect(find.text('2 of 2'), findsOneWidget);

    // Back and forward again: Mary still counts once.
    await tester.fling(find.byType(PageView), const Offset(600, 0), 1500);
    await tester.pumpAndSettle();
    for (var i = 0; i < 2; i++) {
      await tester.fling(find.byType(PageView), const Offset(-600, 0), 1500);
      await tester.pumpAndSettle();
    }
    // Swiping past a card counts as praying for it, as "Next" does.
    expect(find.text('You prayed for 2 prayers.'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(
      prefs.getString('prayer_last_prayed'),
      allOf(contains('p0'), contains('p1')),
    );
  });

  testWidgets('tapping a verse shows it in a sheet with a way back', (
    tester,
  ) async {
    await _pumpApp(
      tester,
      prayers: ['Mary'],
      firstVerse: const PrayerVerse(bookId: 'JHN', chapter: 3, verse: 16),
    );
    await tester.tap(find.text('John 3:16'));
    // The sheet keeps a spinner while it looks up the passage (no Bible
    // in this test), so wait a set time rather than for it to settle.
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Back to prayer'), findsOneWidget);
    await tester.tap(find.text('Back to prayer'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Praying (1)'), findsOneWidget, reason: 'still here');
  });

  testWidgets('a short prayer sits in the middle of its card', (tester) async {
    await _pumpApp(tester, prayers: ['Mary']);
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();

    final card = tester.getRect(find.byType(Card).first);
    final top = tester.getRect(find.byIcon(Icons.favorite)).top;
    final bottom = tester.getRect(find.text('Mary')).bottom;
    expect(((top + bottom) / 2 - card.center.dy).abs(), lessThan(8));
  });
}

void _smallPhoneLargeText(WidgetTester tester) {
  tester.view.physicalSize = const Size(320, 568);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = 2.0;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

void _largeTextMain() {
  testWidgets('the list fits a small phone with very large text', (
    tester,
  ) async {
    _smallPhoneLargeText(tester);
    await _pumpApp(tester, prayers: ['Mary', 'The church in Toronto']);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Pray mode fits a small phone with very large text', (
    tester,
  ) async {
    _smallPhoneLargeText(tester);
    await _pumpApp(tester, prayers: ['Mary']);
    await tester.tap(find.byIcon(Icons.play_arrow_rounded));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('the editor fits a small phone with very large text', (
    tester,
  ) async {
    _smallPhoneLargeText(tester);
    await _pumpApp(tester, prayers: ['Mary']);
    await tester.tap(find.text('Mary'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
