import 'dart:math';

import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/annotations/application/view_models/annotation_data_view_models.dart';
import 'package:basic_bible/src/features/annotations/models/user_annotations.dart';
import 'package:basic_bible/src/features/memory/application/memory_session.dart';
import 'package:basic_bible/src/features/memory/application/view_models/memory_session_view_model.dart';
import 'package:basic_bible/src/features/memory/application/view_models/memory_view_models.dart';
import 'package:basic_bible/src/features/memory/data/memory_stores.dart';
import 'package:basic_bible/src/features/memory/models/memory_activity.dart';
import 'package:basic_bible/src/features/memory/models/memory_days.dart';
import 'package:basic_bible/src/features/memory/models/memory_difficulty.dart';
import 'package:basic_bible/src/features/memory/models/memory_exercises.dart';
import 'package:basic_bible/src/features/memory/models/memory_verse.dart';
import 'package:basic_bible/src/features/memory/presentation/exercises/memory_passage_text.dart';
import 'package:basic_bible/src/features/memory/presentation/memory_home_screen.dart';
import 'package:basic_bible/src/features/memory/presentation/memory_session_screen.dart';
import 'package:basic_bible/src/features/memory/presentation/memory_verse_detail_screen.dart';
import 'package:basic_bible/src/features/reader/application/view_models/bible_library_view_models.dart';
import 'package:basic_bible/src/features/sync/application/auto_sync_scheduler.dart';
import 'package:basic_bible/src/features/sync/application/view_models/sync_view_models.dart';
import 'package:basic_bible/src/models/bible_models.dart';
import 'package:basic_bible/src/services/shared_preferences_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _NoSync implements NoteSyncTrigger {
  @override
  void schedule() {}
}

const _john316 =
    'For God so loved the world, that he gave his only begotten Son, that '
    'whosoever believeth in him should not perish, but have everlasting life.';

MemoryVerse _verse(
  String id, {
  String bookId = 'JHN',
  int chapter = 3,
  int verse = 16,
  String text = _john316,
  List<String> tags = const [],
  int createdAt = 1,
}) => MemoryVerse(
  id: id,
  bookId: bookId,
  lines: [MemoryVerseLine(chapter: chapter, verse: verse, text: text)],
  translationId: 'kjv',
  translationName: 'King James Version',
  tags: tags,
  createdAt: createdAt,
  updatedAt: createdAt,
);

Future<void> _pumpApp(
  WidgetTester tester, {
  List<MemoryVerse> verses = const [],
  String location = MemoryHomeScreen.routePath,
  Map<String, Object> settings = const {},
}) async {
  SharedPreferences.setMockInitialValues(settings);
  final prefs = await SharedPreferences.getInstance();
  await MemoryVerseStore(prefs).putAll(verses);
  final router = GoRouter(
    initialLocation: location,
    routes: [
      GoRoute(
        path: '/home',
        builder: (_, _) => const SizedBox(),
        routes: [
          GoRoute(
            path: 'memory',
            builder: (_, _) => const MemoryHomeScreen(),
            routes: [
              GoRoute(
                path: 'play',
                builder: (_, state) => MemorySessionScreen(
                  config: MemorySessionConfig.fromUri(state.uri),
                ),
              ),
              GoRoute(
                path: 'verse/:id',
                builder: (_, state) => MemoryVerseDetailScreen(
                  verseId: state.pathParameters['id']!,
                ),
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
        localChangeSyncTriggerProvider.overrideWith((ref, type) => _NoSync()),
        memoryRandomProvider.overrideWithValue(Random(3)),
        readableBibleBooksProvider.overrideWithValue(
          const AsyncValue<List<BibleBook>>.data([]),
        ),
        userAnnotationsProvider.overrideWith(
          (ref) => Stream.value(const <UserAnnotation>[]),
        ),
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

ProviderContainer _container(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(Navigator).first));

MemorySessionConfig _sessionConfig(WidgetTester tester) =>
    tester.widget<MemorySessionScreen>(find.byType(MemorySessionScreen)).config;

/// Plays the open game to its end without a mistake: Continue on learn
/// cards and feedback, the right tile (or letter) otherwise.
Future<MemorySessionState> _playPerfectly(WidgetTester tester) async {
  final config = _sessionConfig(tester);
  final container = _container(tester);
  for (var step = 0; step < 400; step++) {
    final state = container.read(memorySessionProvider(config));
    final exercise = state.current;
    if (state.status == MemorySessionStatus.finished) return state;
    if (state.status == MemorySessionStatus.exerciseDone ||
        exercise!.kind == MemoryExerciseKind.learn) {
      await tester.tap(find.text('Continue'));
    } else if (exercise.kind == MemoryExerciseKind.typeIt) {
      final letter = exercise.answerKeys[state.answered];
      await tester.enterText(find.byType(TextField), letter);
    } else {
      final key = exercise.answerKeys[state.answered];
      final tile = [
        for (var i = 0; i < exercise.tiles.length; i++)
          if (exercise.tiles[i].key == key && !state.usedTiles.contains(i)) i,
      ].first;
      final finder = find.byKey(ValueKey('memory-tile-$tile'));
      await tester.ensureVisible(finder);
      await tester.tap(finder);
    }
    await tester.pumpAndSettle();
  }
  fail('the game did not finish');
}

/// Drags bank tile [tile] onto [target], the way a finger does.
Future<void> _dragTile(WidgetTester tester, int tile, Finder target) async {
  final from = tester.getCenter(find.byKey(ValueKey('memory-tile-$tile')));
  final gesture = await tester.startGesture(from);
  await gesture.moveBy(const Offset(0, -24)); // past the drag slop
  await tester.pump();
  await gesture.moveTo(tester.getCenter(target));
  await tester.pump();
  await gesture.up();
  await tester.pumpAndSettle();
}

int _tileFor(MemorySessionState state, String key) {
  final exercise = state.current!;
  return [
    for (var i = 0; i < exercise.tiles.length; i++)
      if (exercise.tiles[i].key == key && !state.usedTiles.contains(i)) i,
  ].first;
}

/// Room for the Play card and several passage cards at once.
void _tallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void _smallPhoneLargeText(WidgetTester tester) {
  tester.view.physicalSize = const Size(320, 568);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = 2.0;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

void main() {
  testWidgets('with nothing saved, the home screen explains how to start', (
    tester,
  ) async {
    await _pumpApp(tester);
    expect(find.text('No memory verses yet'), findsOneWidget);
    expect(find.text('Add verse'), findsOneWidget);
  });

  testWidgets('a tag narrows the list, and Play takes the tag along', (
    tester,
  ) async {
    _tallScreen(tester);
    await _pumpApp(
      tester,
      verses: [
        _verse('a', tags: ['Comfort']),
        _verse(
          'b',
          bookId: 'PSA',
          chapter: 23,
          verse: 1,
          text: 'The LORD is my shepherd; I shall not want.',
          tags: ['Psalms'],
          createdAt: 2,
        ),
      ],
    );
    expect(find.textContaining('everlasting life'), findsOneWidget);
    expect(find.textContaining('my shepherd'), findsOneWidget);
    expect(find.text('2 new verses'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilterChip, 'Psalms'));
    await tester.pumpAndSettle();
    expect(find.textContaining('everlasting life'), findsNothing);
    expect(find.textContaining('my shepherd'), findsOneWidget);
    expect(find.text('1 new verse'), findsOneWidget);

    await tester.tap(find.text('Play'));
    await tester.pumpAndSettle();
    expect(_sessionConfig(tester).tags, ['Psalms']);

    // The filter is remembered on this device.
    final prefs = _container(tester).read(sharedPreferencesProvider);
    expect(prefs.getStringList('memory_tag_filter'), ['Psalms']);
  });

  testWidgets('swiping a passage away can be undone', (tester) async {
    await _pumpApp(tester, verses: [_verse('a')]);
    await tester.drag(
      find.textContaining('everlasting life'),
      const Offset(-600, 0),
    );
    await tester.pumpAndSettle();
    expect(find.text('No memory verses yet'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.textContaining('everlasting life'), findsOneWidget);
  });

  testWidgets('a whole game saves progress and XP, then returns home', (
    tester,
  ) async {
    await _pumpApp(
      tester,
      verses: [_verse('a')],
      location: MemorySessionConfig(
        mode: MemoryGameMode.fillBlanks,
      ).toLocation(),
    );
    // A new passage starts by reading it through.
    expect(find.text('Read it through'), findsOneWidget);

    final finished = await _playPerfectly(tester);
    expect(finished.mistakes, 0);
    expect(find.text('Game complete!'), findsOneWidget);

    final container = _container(tester);
    final progress = container.read(memoryProgressProvider)['a']!;
    expect(progress.level, 1);
    expect(progress.reviews, 1);
    expect(
      memoryXpOn(
        container.read(memoryActivityProvider),
        memoryDayOf(DateTime.now()),
      ),
      finished.xp,
    );

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.byType(MemoryHomeScreen), findsOneWidget);
    expect(find.text('Review tomorrow'), findsOneWidget);
  });

  testWidgets('a wrong tile costs a heart and is marked', (tester) async {
    await _pumpApp(
      tester,
      verses: [_verse('a')],
      location: MemorySessionConfig(
        mode: MemoryGameMode.wordOrder,
      ).toLocation(),
    );
    await tester.tap(find.text('Continue')); // past the learn card
    await tester.pumpAndSettle();

    final config = _sessionConfig(tester);
    final container = _container(tester);
    final state = container.read(memorySessionProvider(config));
    final exercise = state.current!;
    expect(exercise.kind, MemoryExerciseKind.wordOrder);
    final right = exercise.answerKeys[state.answered];
    final wrong = [
      for (var i = 0; i < exercise.tiles.length; i++)
        if (exercise.tiles[i].key != right) i,
    ].first;
    await tester.tap(find.byKey(ValueKey('memory-tile-$wrong')));
    await tester.pumpAndSettle();

    final after = container.read(memorySessionProvider(config));
    expect(after.hearts, memoryStartingHearts - 1);
    expect(after.answered, 0);
    expect(find.text('4'), findsOneWidget); // the hearts badge
  });

  testWidgets('leaving a game half-way asks first', (tester) async {
    await _pumpApp(tester, verses: [_verse('a')]);
    await tester.tap(find.text('Play'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.text('Keep playing'), findsOneWidget);
    await tester.tap(find.text('Keep playing'));
    await tester.pumpAndSettle();
    expect(find.byType(MemorySessionScreen), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Quit'));
    await tester.pumpAndSettle();
    expect(find.byType(MemoryHomeScreen), findsOneWidget);
  });

  testWidgets('the detail page practises one passage and deletes with undo', (
    tester,
  ) async {
    await _pumpApp(
      tester,
      verses: [
        _verse('a', tags: ['Comfort']),
        _verse('b', verse: 17, text: 'For God sent not his Son.'),
      ],
    );
    await tester.tap(find.textContaining('everlasting life'));
    await tester.pumpAndSettle();
    expect(find.byType(MemoryVerseDetailScreen), findsOneWidget);
    expect(find.text('King James Version'), findsOneWidget);
    expect(find.text('Not played yet'), findsOneWidget);

    await tester.tap(find.text('Practise this verse'));
    await tester.pumpAndSettle();
    expect(_sessionConfig(tester).verseId, 'a');
    final state = _container(
      tester,
    ).read(memorySessionProvider(_sessionConfig(tester)));
    expect({for (final e in state.exercises) e.verse.id}, {'a'});

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithIcon(IconButton, Icons.delete_outline));
    await tester.pumpAndSettle();
    expect(find.byType(MemoryHomeScreen), findsOneWidget);
    expect(find.textContaining('everlasting life'), findsNothing);
    expect(find.text('Memory verse removed'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.textContaining('everlasting life'), findsOneWidget);
  });

  testWidgets('the settings sheet changes the goal and turns hearts off', (
    tester,
  ) async {
    await _pumpApp(tester, verses: [_verse('a')]);
    await tester.tap(find.byTooltip('Game settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('50 XP'));
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10)); // close the sheet
    await tester.pumpAndSettle();
    expect(find.text('0 / 50 XP today'), findsOneWidget);

    await tester.tap(find.text('Play'));
    await tester.pumpAndSettle();
    final state = _container(
      tester,
    ).read(memorySessionProvider(_sessionConfig(tester)));
    expect(state.hearts, isNull);
  });

  group('a small phone with very large text', () {
    testWidgets('the home screen fits', (tester) async {
      _smallPhoneLargeText(tester);
      await _pumpApp(
        tester,
        verses: [
          _verse('a', tags: ['Comfort', 'Gospel of John']),
        ],
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('a game fits, from start to finish', (tester) async {
      _smallPhoneLargeText(tester);
      await _pumpApp(
        tester,
        verses: [_verse('a')],
        location: MemorySessionConfig().toLocation(),
      );
      expect(tester.takeException(), isNull);
      await _playPerfectly(tester);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the detail page fits', (tester) async {
      _smallPhoneLargeText(tester);
      await _pumpApp(
        tester,
        verses: [_verse('a')],
        location: MemoryVerseDetailScreen.routePathFor('a'),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('harder difficulties', () {
    testWidgets('Hard: drag words into any spot, or tap a spot then a word', (
      tester,
    ) async {
      _tallScreen(tester);
      await _pumpApp(
        tester,
        verses: [_verse('a', text: 'Jesus wept and prayed')],
        location: MemorySessionConfig(
          mode: MemoryGameMode.wordOrder,
          difficulty: MemoryDifficulty.hard,
        ).toLocation(),
      );
      await tester.tap(find.text('Continue')); // past the read-through
      await tester.pumpAndSettle();
      expect(find.text('Put each word in its place'), findsOneWidget);
      expect(find.byType(MemoryBlank), findsNWidgets(4));

      final config = _sessionConfig(tester);
      final container = _container(tester);
      MemorySessionState read() =>
          container.read(memorySessionProvider(config));

      // The last word first, by dragging.
      await _dragTile(
        tester,
        _tileFor(read(), 'prayed'),
        find.byType(MemoryBlank).at(3),
      );
      expect(read().filled, {3});
      expect(find.byType(MemoryBlank), findsNWidgets(3));

      // A word dropped in the wrong spot costs a heart.
      await _dragTile(
        tester,
        _tileFor(read(), 'wept'),
        find.byType(MemoryBlank).at(0),
      );
      expect(read().hearts, memoryStartingHearts - 1);
      expect(read().wrongSlot, 0);
      expect(find.text('4'), findsOneWidget); // the hearts badge

      // Tap the third spot, then its word.
      await tester.tap(find.byType(MemoryBlank).at(2));
      await tester.pump();
      await tester.tap(
        find.byKey(ValueKey('memory-tile-${_tileFor(read(), 'and')}')),
      );
      await tester.pumpAndSettle();
      expect(read().filled, {2, 3});

      // With no spot chosen, a tapped word goes to the first empty one.
      await tester.tap(
        find.byKey(ValueKey('memory-tile-${_tileFor(read(), 'jesus')}')),
      );
      await tester.pumpAndSettle();
      expect(read().filled, {0, 2, 3});
    });

    testWidgets('Hard: type whole words, shown in the blank as typed', (
      tester,
    ) async {
      await _pumpApp(
        tester,
        verses: [_verse('a', text: 'Jesus wept.')],
        location: MemorySessionConfig(
          mode: MemoryGameMode.typeIt,
          difficulty: MemoryDifficulty.hard,
        ).toLocation(),
      );
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('Type each word'), findsOneWidget);
      expect(find.text('The next word'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'j');
      await tester.pump();
      expect(find.text('J'), findsOneWidget); // in the blank, as written
      await tester.enterText(find.byType(TextField), 'esus');
      await tester.pump();
      await tester.enterText(find.byType(TextField), 'wept');
      await tester.pumpAndSettle();
      expect(find.text('Perfect!'), findsOneWidget);
    });

    testWidgets('the Play card picks the difficulty; Extreme has 3 hearts', (
      tester,
    ) async {
      _tallScreen(tester);
      await _pumpApp(tester, verses: [_verse('a')]);
      expect(
        find.text('Adapts to how well you know each verse.'),
        findsOneWidget,
      );

      await tester.tap(find.widgetWithText(ChoiceChip, 'Extreme'));
      await tester.pumpAndSettle();
      expect(find.textContaining('3 hearts instead of 5'), findsOneWidget);
      final prefs = _container(tester).read(sharedPreferencesProvider);
      expect(prefs.getString('memory_difficulty'), 'extreme');

      await tester.tap(find.text('Play'));
      await tester.pumpAndSettle();
      final state = _container(
        tester,
      ).read(memorySessionProvider(_sessionConfig(tester)));
      expect(state.hearts, 3);
      expect(state.exercises.every((e) => e.difficulty.hideWordLength), isTrue);
    });

    testWidgets('an Extreme game fits a small phone with very large text', (
      tester,
    ) async {
      _smallPhoneLargeText(tester);
      await _pumpApp(
        tester,
        verses: [_verse('a')],
        settings: {'memory_hearts': false},
        location: MemorySessionConfig(
          mode: MemoryGameMode.wordOrder,
          difficulty: MemoryDifficulty.extreme,
        ).toLocation(),
      );
      final finished = await _playPerfectly(tester);
      expect(tester.takeException(), isNull);
      expect(find.byIcon(Icons.whatshot_rounded), findsOneWidget); // summary
      expect(finished.mistakes, 0);
    });

    testWidgets('whole-word typing fits a small phone with very large text', (
      tester,
    ) async {
      _smallPhoneLargeText(tester);
      await _pumpApp(
        tester,
        verses: [_verse('a')],
        location: MemorySessionConfig(
          mode: MemoryGameMode.typeIt,
          difficulty: MemoryDifficulty.extreme,
        ).toLocation(),
      );
      await _playPerfectly(tester);
      expect(tester.takeException(), isNull);
    });
  });
}
