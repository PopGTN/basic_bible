import 'dart:math';

import 'package:basic_bible/src/features/memory/application/memory_session.dart';
import 'package:basic_bible/src/features/memory/application/view_models/memory_session_view_model.dart';
import 'package:basic_bible/src/features/memory/models/memory_difficulty.dart';
import 'package:basic_bible/src/features/memory/models/memory_exercises.dart';
import 'package:basic_bible/src/features/memory/models/memory_text.dart';
import 'package:basic_bible/src/features/memory/models/memory_verse.dart';
import 'package:flutter_test/flutter_test.dart';

MemoryVerse _verse(String text) => MemoryVerse(
  id: 'a',
  bookId: 'JHN',
  lines: [MemoryVerseLine(chapter: 3, verse: 16, text: text)],
  translationId: 'kjv',
  createdAt: 1,
  updatedAt: 1,
);

const _john316 =
    'For God so loved the world, that he gave his only begotten Son';
const _others = ['Jesus', 'wept', 'shepherd', 'pastures', 'still', 'waters'];

/// The exercise of [kind] for [text] (after the read-through at level 0).
MemoryExercise _exercise(
  MemoryExerciseKind kind,
  MemoryDifficulty difficulty, {
  String text = _john316,
  int level = 2,
  int seed = 1,
}) => buildMemoryExercises(
  verse: _verse(text),
  level: level,
  mode: switch (kind) {
    MemoryExerciseKind.wordOrder => MemoryGameMode.wordOrder,
    MemoryExerciseKind.typeIt => MemoryGameMode.typeIt,
    _ => MemoryGameMode.fillBlanks,
  },
  random: Random(seed),
  otherWords: _others,
  difficulty: difficulty,
).last;

MemorySessionState _play(MemoryExercise exercise, {bool hearts = true}) =>
    MemorySessionState.start(
      [exercise],
      heartsEnabled: hearts,
      difficulty: exercise.difficulty,
    );

int _tileFor(MemorySessionState state, String key) {
  final exercise = state.current!;
  for (var i = 0; i < exercise.tiles.length; i++) {
    if (exercise.tiles[i].key == key && !state.usedTiles.contains(i)) return i;
  }
  throw StateError('no tile for $key');
}

void main() {
  group('what each difficulty changes', () {
    test('Normal word order uses phrases while a verse is young', () {
      final exercise = _exercise(
        MemoryExerciseKind.wordOrder,
        MemoryDifficulty.normal,
      );
      expect(exercise.placeInSlots, isFalse);
      expect(exercise.pieces.first, (0, 3));
      expect(exercise.tiles, hasLength(exercise.pieces.length));
    });

    test('Hard places every word into its own spot, without decoys', () {
      final exercise = _exercise(
        MemoryExerciseKind.wordOrder,
        MemoryDifficulty.hard,
      );
      final words = tokenizeMemoryLines([_john316]).length;
      expect(exercise.placeInSlots, isTrue);
      expect(exercise.pieces, [for (var i = 0; i < words; i++) (i, i + 1)]);
      expect(exercise.tiles, hasLength(words));
    });

    test('Extreme adds decoy words to the bank', () {
      final exercise = _exercise(
        MemoryExerciseKind.wordOrder,
        MemoryDifficulty.extreme,
      );
      final decoys = [
        for (final tile in exercise.tiles)
          if (!exercise.answerKeys.contains(tile.key)) tile,
      ];
      expect(decoys, hasLength(3));
      expect(decoys.every((tile) => _others.contains(tile.label)), isTrue);
    });

    test('harder difficulties hide more words, with more decoys', () {
      int blanks(MemoryDifficulty d) =>
          _exercise(MemoryExerciseKind.fillBlanks, d, level: 0).blanks.length;
      final words = tokenizeMemoryLines([_john316]).length;
      expect(blanks(MemoryDifficulty.normal), (words * 0.25).round());
      expect(blanks(MemoryDifficulty.hard), (words * 0.55).round());
      expect(blanks(MemoryDifficulty.extreme), (words * 0.85).round());

      final hard = _exercise(
        MemoryExerciseKind.fillBlanks,
        MemoryDifficulty.hard,
        level: 0,
      );
      expect(hard.tiles.length - hard.blanks.length, 4);
    });

    test('Hard types whole words; Normal only the first letter', () {
      expect(
        _exercise(
          MemoryExerciseKind.typeIt,
          MemoryDifficulty.normal,
        ).answerKeys.take(3),
        ['f', 'g', 's'],
      );
      final hard = _exercise(MemoryExerciseKind.typeIt, MemoryDifficulty.hard);
      expect(hard.wholeWords, isTrue);
      expect(hard.answerKeys.take(3), ['for', 'god', 'so']);
    });

    test('Extreme starts with 3 hearts and pays double', () {
      final exercise = _exercise(
        MemoryExerciseKind.fillBlanks,
        MemoryDifficulty.extreme,
      );
      expect(_play(exercise).hearts, 3);
      expect(MemoryDifficulty.hard.startingHearts, memoryStartingHearts);

      int xp(MemoryDifficulty d) => memoryExerciseXpFor(
        _exercise(MemoryExerciseKind.typeIt, d),
        perfect: true,
      );
      expect(xp(MemoryDifficulty.normal), 10);
      expect(xp(MemoryDifficulty.hard), 15);
      expect(xp(MemoryDifficulty.extreme), 20);
    });

    test('Normal games are unchanged by the new rules', () {
      // The same seed gives the same game as before difficulties existed.
      final exercise = _exercise(
        MemoryExerciseKind.fillBlanks,
        MemoryDifficulty.normal,
        level: 1,
      );
      expect(exercise.tiles.length - exercise.blanks.length, 2);
      expect(exercise.difficulty.hideWordLength, isFalse);
    });

    test('the URL carries the difficulty', () {
      final config = MemorySessionConfig(difficulty: MemoryDifficulty.extreme);
      final again = MemorySessionConfig.fromUri(Uri.parse(config.toLocation()));
      expect(again, config);
      expect(again.difficulty, MemoryDifficulty.extreme);
    });
  });

  group('placing every word', () {
    final exercise = _exercise(
      MemoryExerciseKind.wordOrder,
      MemoryDifficulty.hard,
      text: 'Jesus wept and prayed',
    );

    test('spots fill in any order; a tap fills the first empty one', () {
      var state = _play(exercise);
      // The last word first.
      state = state.placeTile(_tileFor(state, 'prayed'), 3).state;
      expect(state.filled, {3});
      expect(state.nextAnswer, 0);

      state = state.tapTile(_tileFor(state, 'jesus')).state;
      expect(state.filled, {0, 3});
      expect(state.nextAnswer, 1);

      state = state.placeTile(_tileFor(state, 'and'), 2).state;
      final move = state.placeTile(_tileFor(state, 'wept'), 1);
      expect(move.state.status, MemorySessionStatus.exerciseDone);
      expect(move.state.exerciseMistakes, 0);
      expect(
        move.events.whereType<MemoryXpEarned>().single.xp,
        memoryExerciseXpFor(exercise, perfect: true),
      );
    });

    test('a word in the wrong spot costs a heart and marks the spot', () {
      var state = _play(exercise);
      final move = state.placeTile(_tileFor(state, 'wept'), 0);
      state = move.state;
      expect(state.hearts, memoryStartingHearts - 1);
      expect(state.wrongSlot, 0);
      expect(state.filled, isEmpty);

      // A filled spot takes nothing more.
      state = state.placeTile(_tileFor(state, 'jesus'), 0).state;
      expect(state.wrongSlot, isNull);
      final again = state.placeTile(_tileFor(state, 'wept'), 0);
      expect(identical(again.state, state), isTrue);
    });

    test('phrases on Normal still go strictly in order', () {
      final normal = _exercise(
        MemoryExerciseKind.wordOrder,
        MemoryDifficulty.normal,
      );
      final state = _play(normal);
      final second = normal.answerKeys[1];
      final move = state.placeTile(_tileFor(state, second), 1);
      expect(identical(move.state, state), isTrue);
    });
  });

  group('typing whole words', () {
    final exercise = _exercise(
      MemoryExerciseKind.typeIt,
      MemoryDifficulty.hard,
      text: "The LORD's word endures",
    );

    MemorySessionState type(MemorySessionState state, String letters) {
      for (final rune in letters.runes) {
        state = state.typeLetter(String.fromCharCode(rune)).state;
      }
      return state;
    }

    test('each letter is checked; a finished word moves on', () {
      var state = type(_play(exercise), 'Th');
      expect((state.typed, state.answered), ('th', 0));
      state = type(state, 'e');
      expect((state.typed, state.answered), ('', 1));
      // Apostrophes are skipped, as in the answer ("lords").
      state = type(state, "lord's");
      expect(state.answered, 2);
      expect(state.mistakes, 0);
    });

    test('a wrong letter costs a heart and is not kept', () {
      var state = type(_play(exercise), 'tx');
      expect(state.typed, 't');
      expect(state.hearts, memoryStartingHearts - 1);
      state = type(state, 'he');
      expect(state.answered, 1);
    });

    test('two wrong letters show the word and move on', () {
      final state = type(_play(exercise), 'thexz');
      expect(state.answered, 2);
      expect(state.typed, '');
      expect(state.mistakes, 2);
    });

    test('accuracy counts letters, so one typo is not a failed word', () {
      final state = type(_play(exercise), 'thelordswoxrdendures');
      expect(state.status, MemorySessionStatus.exerciseDone);
      expect(state.mistakes, 1);
      expect(state.correct, 'thelordswordendures'.length);
    });

    test('the word shows as written while it is typed', () {
      expect(memoryWordPrefix("LORD's", 3), 'LOR');
      expect(memoryWordPrefix("LORD's", 5), "LORD's");
      expect(memoryWordPrefix('Éternel', 2), 'Ét');
    });
  });
}
