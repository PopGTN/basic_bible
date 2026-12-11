import 'dart:math';

import 'package:basic_bible/src/features/memory/application/memory_session.dart';
import 'package:basic_bible/src/features/memory/models/memory_exercises.dart';
import 'package:basic_bible/src/features/memory/models/memory_progress.dart';
import 'package:basic_bible/src/features/memory/models/memory_scheduler.dart';
import 'package:basic_bible/src/features/memory/models/memory_verse.dart';
import 'package:flutter_test/flutter_test.dart';

const today = (year: 2026, month: 12, day: 10);

MemoryVerse verse(
  String id,
  String text, {
  List<String> tags = const [],
  int createdAt = 1,
}) => MemoryVerse(
  id: id,
  bookId: 'JHN',
  lines: [MemoryVerseLine(chapter: 1, verse: 1, text: text)],
  translationId: 'kjv',
  tags: tags,
  createdAt: createdAt,
  updatedAt: createdAt,
);

MemoryProgress progress(String id, int level, String due) =>
    MemoryProgress(verseId: id, level: level, dueDay: due, updatedAt: 1);

const john316 =
    'For God so loved the world, that he gave his only begotten Son';

void main() {
  group('scheduler', () {
    test('outcome is judged on the share of right answers', () {
      expect(memoryOutcomeFor(correct: 10, mistakes: 0), MemoryOutcome.perfect);
      expect(memoryOutcomeFor(correct: 20, mistakes: 2), MemoryOutcome.good);
      expect(memoryOutcomeFor(correct: 5, mistakes: 2), MemoryOutcome.failed);
      expect(
        memoryOutcomeFor(correct: 9, mistakes: 0, outOfHearts: true),
        MemoryOutcome.failed,
      );
    });

    test('a perfect review climbs a level and is spaced further out', () {
      var p = applyMemoryReview(
        null,
        verseId: 'a',
        outcome: MemoryOutcome.perfect,
        today: today,
        now: 100,
      );
      expect((p.level, p.dueDay, p.reviews), (1, '2026-12-11', 1));
      p = applyMemoryReview(
        p,
        verseId: 'a',
        outcome: MemoryOutcome.perfect,
        today: (year: 2026, month: 12, day: 11),
        now: 200,
      );
      expect((p.level, p.dueDay), (2, '2026-12-13'));
    });

    test('practice before the due day changes nothing but the count', () {
      final p = progress('a', 3, '2026-12-14');
      final after = applyMemoryReview(
        p,
        verseId: 'a',
        outcome: MemoryOutcome.failed,
        today: today,
        now: 100,
      );
      expect((after.level, after.dueDay, after.lapses), (3, '2026-12-14', 0));
      expect(after.reviews, 1);
      expect(after.lastReviewedAt, 100);
    });

    test('a failed review costs a level; a failed new verse stays new', () {
      final p = applyMemoryReview(
        progress('a', 4, '2026-12-01'),
        verseId: 'a',
        outcome: MemoryOutcome.failed,
        today: today,
        now: 100,
      );
      expect((p.level, p.lapses, p.dueDay), (3, 1, '2026-12-14'));
      final fresh = applyMemoryReview(
        null,
        verseId: 'b',
        outcome: MemoryOutcome.failed,
        today: today,
        now: 100,
      );
      expect((fresh.level, fresh.dueDay, fresh.lapses), (0, '2026-12-10', 0));
    });

    test('a game picks due reviews, then a few new, then practice ahead', () {
      final verses = [
        verse('due-late', 'a', tags: ['Psalms']),
        verse('due-early', 'b'),
        verse('new1', 'c', createdAt: 5),
        verse('new2', 'd', createdAt: 6),
        verse('new3', 'e', createdAt: 7),
        verse('ahead', 'f'),
      ];
      final progressById = {
        'due-late': progress('due-late', 2, '2026-12-10'),
        'due-early': progress('due-early', 3, '2026-12-01'),
        'ahead': progress('ahead', 2, '2026-12-20'),
      };
      final picked = pickMemorySessionVerses(
        verses: verses,
        progress: progressById,
        today: today,
      );
      expect(
        [for (final v in picked) v.id],
        ['due-early', 'due-late', 'new1', 'new2', 'ahead'],
      );
      final psalms = pickMemorySessionVerses(
        verses: verses,
        progress: progressById,
        today: today,
        tags: ['psalms'],
      );
      expect([for (final v in psalms) v.id], ['due-late']);
    });
  });

  group('exercises', () {
    test('new verses start with a read-through, then blanks', () {
      final exercises = buildMemoryExercises(
        verse: verse('a', john316),
        level: 0,
        mode: MemoryGameMode.mixed,
        random: Random(1),
        otherWords: ['Rejoice', 'always', 'pray', 'God'],
      );
      expect(exercises.map((e) => e.kind), [
        MemoryExerciseKind.learn,
        MemoryExerciseKind.fillBlanks,
      ]);
      final fill = exercises[1];
      expect(fill.blanks.length, (fill.tokens.length * 0.25).round());
      // Every blank's word is in the bank, plus two wrong choices from
      // other verses (never a word of this one, like "God").
      expect(fill.tiles.length, fill.blanks.length + 2);
      for (final key in fill.answerKeys) {
        expect(fill.tiles.map((t) => t.key), contains(key));
      }
      final wrongChoices = [
        for (final tile in fill.tiles)
          if (!fill.answerKeys.contains(tile.key)) tile.label,
      ];
      expect(wrongChoices, hasLength(2));
      expect(wrongChoices, isNot(contains('God')));
    });

    test('more blanks at higher levels', () {
      int blanksAt(int level) => buildMemoryExercises(
        verse: verse('a', john316),
        level: level,
        mode: MemoryGameMode.fillBlanks,
        random: Random(2),
      ).last.blanks.length;
      expect(blanksAt(1), lessThan(blanksAt(3)));
      expect(blanksAt(6), 13);
    });

    test('word order uses phrases while new, single words later', () {
      MemoryExercise orderAt(int level) => buildMemoryExercises(
        verse: verse('a', john316),
        level: level,
        mode: MemoryGameMode.wordOrder,
        random: Random(3),
      ).last;
      expect(orderAt(1).pieces.length, 5);
      expect(orderAt(5).pieces.length, 13);
      final order = orderAt(5);
      expect(
        [for (final t in order.tiles) t.key],
        isNot(order.answerKeys),
        reason: 'never shown already in order',
      );
    });

    test('mixed mode moves to typing once a verse is well known', () {
      expect(
        memoryExerciseKindFor(
          mode: MemoryGameMode.mixed,
          level: 5,
          chunkIndex: 0,
          canType: true,
        ),
        MemoryExerciseKind.typeIt,
      );
      expect(
        memoryExerciseKindFor(
          mode: MemoryGameMode.typeIt,
          level: 1,
          chunkIndex: 0,
          canType: false,
        ),
        MemoryExerciseKind.fillBlanks,
        reason: 'Chinese cannot be typed letter by letter',
      );
    });
  });

  group('session', () {
    List<MemoryExercise> plan(MemoryGameMode mode, {int level = 1}) =>
        planMemorySession(
          verses: [verse('a', 'Jesus wept.')],
          progress: {'a': progress('a', level, '2026-12-01')},
          mode: mode,
          today: today,
          random: Random(4),
        );

    test('right answers finish the game with XP and a level-up', () {
      var state = MemorySessionState.start(
        plan(MemoryGameMode.wordOrder),
        heartsEnabled: true,
      );
      final events = <MemorySessionEvent>[];
      final exercise = state.current!;
      for (final key in exercise.answerKeys) {
        final tile = exercise.tiles.indexWhere((t) => t.key == key);
        final move = state.tapTile(tile);
        state = move.state;
        events.addAll(move.events);
      }
      expect(state.status, MemorySessionStatus.exerciseDone);
      final end = state.continueToNext();
      events.addAll(end.events);
      expect(end.state.status, MemorySessionStatus.finished);
      expect(end.state.xp, 5 + memoryPerfectBonusXp + memorySessionBonusXp);
      expect(
        events.whereType<MemoryVerseFinished>().single.outcome,
        MemoryOutcome.perfect,
      );
      expect(end.state.leveledUp, {'a'});
      expect(end.state.hearts, memoryStartingHearts);
    });

    test('a wrong tile costs a heart; no hearts ends the game', () {
      var state = MemorySessionState.start(
        plan(MemoryGameMode.wordOrder),
        heartsEnabled: true,
      );
      final exercise = state.current!;
      final wrong = exercise.tiles.indexWhere(
        (t) => t.key != exercise.answerKeys.first,
      );
      final events = <MemorySessionEvent>[];
      for (var i = 0; i < memoryStartingHearts; i++) {
        final move = state.tapTile(wrong);
        state = move.state;
        events.addAll(move.events);
      }
      expect(state.hearts, 0);
      expect(state.status, MemorySessionStatus.outOfHearts);
      expect(
        events.whereType<MemoryVerseFinished>().single.outcome,
        MemoryOutcome.failed,
      );
      // Nothing more can be played.
      expect(state.tapTile(0).state, same(state));
    });

    test('without hearts mistakes never end the game', () {
      var state = MemorySessionState.start(
        plan(MemoryGameMode.wordOrder),
        heartsEnabled: false,
      );
      final exercise = state.current!;
      final wrong = exercise.tiles.indexWhere(
        (t) => t.key != exercise.answerKeys.first,
      );
      for (var i = 0; i < 20; i++) {
        state = state.tapTile(wrong).state;
      }
      expect(state.status, MemorySessionStatus.playing);
      expect(state.hearts, isNull);
      expect(state.mistakes, 20);
    });

    test('type it: first letters; two misses reveal the word', () {
      var state = MemorySessionState.start(
        plan(MemoryGameMode.typeIt),
        heartsEnabled: true,
      );
      expect(state.current!.kind, MemoryExerciseKind.typeIt);
      state = state.typeLetter('J').state; // Jesus
      expect(state.answered, 1);
      state = state.typeLetter('x').state;
      state = state.typeLetter('y').state; // "wept" revealed
      expect(state.status, MemorySessionStatus.exerciseDone);
      expect(state.hearts, memoryStartingHearts - 2);
      expect(state.mistakes, 2);
    });

    test('a single-verse game plays only that verse', () {
      final exercises = planMemorySession(
        verses: [verse('a', 'Jesus wept.'), verse('b', 'Rejoice always.')],
        progress: const {},
        mode: MemoryGameMode.mixed,
        today: today,
        random: Random(5),
        onlyVerseId: 'b',
      );
      expect({for (final e in exercises) e.verse.id}, {'b'});
    });
  });
}
