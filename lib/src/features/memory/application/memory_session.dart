import 'dart:math';

import 'package:basic_bible/src/features/memory/models/memory_days.dart';
import 'package:basic_bible/src/features/memory/models/memory_difficulty.dart';
import 'package:basic_bible/src/features/memory/models/memory_exercises.dart';
import 'package:basic_bible/src/features/memory/models/memory_progress.dart';
import 'package:basic_bible/src/features/memory/models/memory_scheduler.dart';
import 'package:basic_bible/src/features/memory/models/memory_text.dart';
import 'package:basic_bible/src/features/memory/models/memory_verse.dart';

/// Hearts at the start of a game on Normal (see
/// [MemoryDifficulty.startingHearts]). A wrong answer costs one; at zero
/// the game ends. They are per game only: never stored, never synced, and
/// they never stop the player from starting another game.
const int memoryStartingHearts = 5;

/// XP for finishing one exercise on Normal, and the bonuses. Harder
/// difficulties multiply the exercise XP and the perfect bonus
/// ([memoryExerciseXpFor]).
const Map<MemoryExerciseKind, int> memoryExerciseXp = {
  MemoryExerciseKind.learn: 0,
  MemoryExerciseKind.fillBlanks: 5,
  MemoryExerciseKind.wordOrder: 5,
  MemoryExerciseKind.typeIt: 8,
};
const int memoryPerfectBonusXp = 2;
const int memorySessionBonusXp = 5;

/// About how many exercises one game holds (a few minutes of play).
const int memorySessionExerciseTarget = 12;

/// XP for finishing [exercise], with the perfect bonus when [perfect].
int memoryExerciseXpFor(MemoryExercise exercise, {required bool perfect}) =>
    exercise.difficulty.scaleXp(
      memoryExerciseXp[exercise.kind]! + (perfect ? memoryPerfectBonusXp : 0),
    );

/// Plans one game: the passages [pickMemorySessionVerses] chooses (or only
/// [onlyVerseId]), each with its exercises, until about
/// [memorySessionExerciseTarget] exercises.
List<MemoryExercise> planMemorySession({
  required List<MemoryVerse> verses,
  required Map<String, MemoryProgress> progress,
  required MemoryGameMode mode,
  required MemoryDay today,
  required Random random,
  Iterable<String> tags = const [],
  String? onlyVerseId,
  MemoryDifficulty difficulty = MemoryDifficulty.normal,
}) {
  final live = [
    for (final verse in verses)
      if (!verse.deleted) verse,
  ];
  final picked = onlyVerseId == null
      ? pickMemorySessionVerses(
          verses: live,
          progress: progress,
          today: today,
          tags: tags,
        )
      : [
          for (final verse in live)
            if (verse.id == onlyVerseId) verse,
        ];
  final plan = <MemoryExercise>[];
  for (final verse in picked) {
    if (plan.length >= memorySessionExerciseTarget) break;
    plan.addAll(
      buildMemoryExercises(
        verse: verse,
        level: progress[verse.id]?.level ?? 0,
        mode: mode,
        difficulty: difficulty,
        random: random,
        otherWords: [
          for (final other in live)
            if (other.id != verse.id)
              for (final line in other.lines) ...line.text.split(' '),
        ],
      ),
    );
  }
  return plan;
}

enum MemorySessionStatus {
  /// Answering the current exercise.
  playing,

  /// The current exercise is finished; waiting for "Continue".
  exerciseDone,

  /// No hearts left: the game is over early.
  outOfHearts,

  /// Every exercise is done.
  finished,
}

/// What happened, for the app to save: XP earned, a passage finished.
sealed class MemorySessionEvent {
  const MemorySessionEvent();
}

class MemoryXpEarned extends MemorySessionEvent {
  const MemoryXpEarned(this.xp, {this.exercises = 1});
  final int xp;
  final int exercises;
}

class MemoryVerseFinished extends MemorySessionEvent {
  const MemoryVerseFinished(this.verseId, this.outcome);
  final String verseId;
  final MemoryOutcome outcome;
}

/// Right and wrong answers on one passage during a game.
typedef MemoryTally = ({int correct, int mistakes});

/// A game in progress. Immutable: every move returns the next state with
/// the events it caused ([MemorySessionMove]).
class MemorySessionState {
  const MemorySessionState({
    required this.exercises,
    required this.hearts,
    this.index = 0,
    this.answered = 0,
    this.filled = const {},
    this.usedTiles = const {},
    this.wrongTile,
    this.wrongSlot,
    this.wrongCount = 0,
    this.typeMisses = 0,
    this.typed = '',
    this.exerciseMistakes = 0,
    this.xp = 0,
    this.exercisesDone = 0,
    this.tally = const {},
    this.leveledUp = const {},
    this.status = MemorySessionStatus.playing,
  });

  factory MemorySessionState.start(
    List<MemoryExercise> exercises, {
    required bool heartsEnabled,
    MemoryDifficulty difficulty = MemoryDifficulty.normal,
  }) => MemorySessionState(
    exercises: exercises,
    hearts: heartsEnabled ? difficulty.startingHearts : null,
    status: exercises.isEmpty
        ? MemorySessionStatus.finished
        : MemorySessionStatus.playing,
  );

  final List<MemoryExercise> exercises;
  final int index;

  /// Right answers so far in the current exercise.
  final int answered;

  /// Which answers (indexes into [MemoryExercise.answerKeys]) are given.
  /// The first [answered] in order, except when placing words into their
  /// spots, which can be filled in any order.
  final Set<int> filled;
  final Set<int> usedTiles;

  /// The tile of the last wrong answer, and a counter that changes with
  /// every wrong answer, so the screen can shake the same tile twice.
  final int? wrongTile;

  /// The spot the last wrong word was put into.
  final int? wrongSlot;
  final int wrongCount;

  /// Wrong letters on the current word in "Type it".
  final int typeMisses;

  /// "Type it" with whole words: the current word's letters typed so far,
  /// folded ([foldMemoryWord]).
  final String typed;
  final int exerciseMistakes;

  /// Hearts left; null when hearts are turned off.
  final int? hearts;
  final int xp;
  final int exercisesDone;
  final Map<String, MemoryTally> tally;

  /// Passages that went up a level in this game (for the summary).
  final Set<String> leveledUp;
  final MemorySessionStatus status;

  MemoryExercise? get current =>
      index < exercises.length ? exercises[index] : null;

  /// The answer asked for next: the first one not given yet.
  int get nextAnswer {
    final count = current?.answerCount ?? 0;
    for (var i = 0; i < count; i++) {
      if (!filled.contains(i)) return i;
    }
    return count;
  }

  /// 0..1 through the game, for the progress bar.
  double get progress {
    if (exercises.isEmpty || status == MemorySessionStatus.finished) return 1;
    final done = index + (status == MemorySessionStatus.exerciseDone ? 1 : 0);
    return done / exercises.length;
  }

  int get mistakes =>
      tally.values.fold(0, (total, entry) => total + entry.mistakes);
  int get correct =>
      tally.values.fold(0, (total, entry) => total + entry.correct);

  MemorySessionState _copy({
    int? index,
    int? answered,
    Set<int>? filled,
    Set<int>? usedTiles,
    int? wrongTile,
    bool clearWrongTile = false,
    int? wrongSlot,
    bool clearWrongSlot = false,
    int? wrongCount,
    int? typeMisses,
    String? typed,
    int? exerciseMistakes,
    int? hearts,
    int? xp,
    int? exercisesDone,
    Map<String, MemoryTally>? tally,
    Set<String>? leveledUp,
    MemorySessionStatus? status,
  }) => MemorySessionState(
    exercises: exercises,
    index: index ?? this.index,
    answered: answered ?? this.answered,
    filled: filled ?? this.filled,
    usedTiles: usedTiles ?? this.usedTiles,
    wrongTile: clearWrongTile ? null : wrongTile ?? this.wrongTile,
    wrongSlot: clearWrongSlot ? null : wrongSlot ?? this.wrongSlot,
    wrongCount: wrongCount ?? this.wrongCount,
    typeMisses: typeMisses ?? this.typeMisses,
    typed: typed ?? this.typed,
    exerciseMistakes: exerciseMistakes ?? this.exerciseMistakes,
    hearts: hearts ?? this.hearts,
    xp: xp ?? this.xp,
    exercisesDone: exercisesDone ?? this.exercisesDone,
    tally: tally ?? this.tally,
    leveledUp: leveledUp ?? this.leveledUp,
    status: status ?? this.status,
  );

  /// The player tapped bank tile [tile]: it goes to the next answer.
  MemorySessionMove tapTile(int tile) => placeTile(tile, nextAnswer);

  /// The player put bank tile [tile] into spot [slot] (an index into
  /// [MemoryExercise.answerKeys]). Only exercises that place every word
  /// take a spot out of order; elsewhere it must be [nextAnswer].
  MemorySessionMove placeTile(int tile, int slot) {
    final exercise = current;
    if (status != MemorySessionStatus.playing ||
        exercise == null ||
        exercise.kind == MemoryExerciseKind.typeIt ||
        tile < 0 ||
        tile >= exercise.tiles.length ||
        usedTiles.contains(tile) ||
        slot < 0 ||
        slot >= exercise.answerCount ||
        filled.contains(slot) ||
        (!exercise.placeInSlots && slot != nextAnswer)) {
      return MemorySessionMove(this);
    }
    if (exercise.tiles[tile].key == exercise.answerKeys[slot]) {
      return _right(slot: slot, usedTiles: {...usedTiles, tile});
    }
    return _wrong(tile: tile, slot: exercise.placeInSlots ? slot : null);
  }

  /// The player typed [letter] in "Type it": the first letter of the next
  /// word, or with whole words the next letter of it. Two wrong letters on
  /// one word show the word (each still counts as a mistake). Punctuation
  /// and apostrophes are skipped, as they are in the answers.
  MemorySessionMove typeLetter(String letter) {
    final exercise = current;
    if (status != MemorySessionStatus.playing ||
        exercise == null ||
        exercise.kind != MemoryExerciseKind.typeIt) {
      return MemorySessionMove(this);
    }
    final folded = foldMemoryWord(letter);
    if (folded.isEmpty) return MemorySessionMove(this);
    final slot = nextAnswer;
    final target = exercise.answerKeys[slot];
    if (!exercise.wholeWords) {
      return folded[0] == target ? _right(slot: slot) : _typedWrong(slot);
    }
    final soFar = typed + folded;
    if (soFar == target) return _right(slot: slot);
    if (target.startsWith(soFar)) {
      // A right letter: counted, so accuracy is per letter and one typo in
      // a long word is not a whole wrong word.
      return MemorySessionMove(
        _copy(typed: soFar, tally: _tallied(correct: 1), clearWrongTile: true),
      );
    }
    return _typedWrong(slot);
  }

  MemorySessionMove _typedWrong(int slot) {
    final move = _wrong(tile: null);
    if (move.state.status != MemorySessionStatus.playing ||
        move.state.typeMisses < 2) {
      return move;
    }
    // Revealed: move on without another penalty.
    final revealed = move.state._advance(slot);
    return MemorySessionMove(revealed.state, [
      ...move.events,
      ...revealed.events,
    ]);
  }

  /// The player read the passage ("Learn") and continues.
  MemorySessionMove finishLearning() {
    if (status != MemorySessionStatus.playing ||
        current?.kind != MemoryExerciseKind.learn) {
      return MemorySessionMove(this);
    }
    return _nextExercise();
  }

  /// "Continue" after a finished exercise.
  MemorySessionMove continueToNext() {
    if (status != MemorySessionStatus.exerciseDone) {
      return MemorySessionMove(this);
    }
    return _nextExercise();
  }

  /// [tally] with the current passage's counts raised.
  Map<String, MemoryTally> _tallied({int correct = 0, int mistakes = 0}) {
    final verseId = current!.verse.id;
    final before = tally[verseId] ?? (correct: 0, mistakes: 0);
    return {
      ...tally,
      verseId: (
        correct: before.correct + correct,
        mistakes: before.mistakes + mistakes,
      ),
    };
  }

  MemorySessionMove _right({required int slot, Set<int>? usedTiles}) {
    final next = _copy(
      usedTiles: usedTiles,
      tally: _tallied(correct: 1),
      clearWrongTile: true,
      clearWrongSlot: true,
    );
    return next._advance(slot);
  }

  /// Answer [slot] given; finishes the exercise after the last one.
  MemorySessionMove _advance(int slot) {
    final exercise = current!;
    final answered = this.answered + 1;
    final filled = {...this.filled, slot};
    if (answered < exercise.answerCount) {
      return MemorySessionMove(
        _copy(answered: answered, filled: filled, typeMisses: 0, typed: ''),
      );
    }
    final earned = memoryExerciseXpFor(
      exercise,
      perfect: exerciseMistakes == 0,
    );
    final events = <MemorySessionEvent>[MemoryXpEarned(earned)];
    var leveledUp = this.leveledUp;
    if (_isLastOfVerse(index)) {
      final result = tally[exercise.verse.id] ?? (correct: 0, mistakes: 0);
      final outcome = memoryOutcomeFor(
        correct: result.correct,
        mistakes: result.mistakes,
      );
      events.add(MemoryVerseFinished(exercise.verse.id, outcome));
      if (outcome == MemoryOutcome.perfect) {
        leveledUp = {...leveledUp, exercise.verse.id};
      }
    }
    return MemorySessionMove(
      _copy(
        answered: answered,
        filled: filled,
        typeMisses: 0,
        typed: '',
        xp: xp + earned,
        exercisesDone: exercisesDone + 1,
        leveledUp: leveledUp,
        status: MemorySessionStatus.exerciseDone,
      ),
      events,
    );
  }

  MemorySessionMove _wrong({required int? tile, int? slot}) {
    final verseId = current!.verse.id;
    final hearts = this.hearts == null ? null : this.hearts! - 1;
    final next = _copy(
      wrongTile: tile,
      clearWrongTile: tile == null,
      wrongSlot: slot,
      clearWrongSlot: slot == null,
      wrongCount: wrongCount + 1,
      typeMisses: typeMisses + 1,
      exerciseMistakes: exerciseMistakes + 1,
      hearts: hearts,
      tally: _tallied(mistakes: 1),
    );
    if (hearts != null && hearts <= 0) {
      return MemorySessionMove(
        next._copy(status: MemorySessionStatus.outOfHearts),
        [
          MemoryVerseFinished(
            verseId,
            memoryOutcomeFor(correct: 0, mistakes: 1, outOfHearts: true),
          ),
        ],
      );
    }
    return MemorySessionMove(next);
  }

  MemorySessionMove _nextExercise() {
    final nextIndex = index + 1;
    if (nextIndex >= exercises.length) {
      return MemorySessionMove(
        _copy(
          index: exercises.length,
          xp: xp + memorySessionBonusXp,
          status: MemorySessionStatus.finished,
        ),
        const [MemoryXpEarned(memorySessionBonusXp, exercises: 0)],
      );
    }
    return MemorySessionMove(
      MemorySessionState(
        exercises: exercises,
        index: nextIndex,
        hearts: hearts,
        xp: xp,
        exercisesDone: exercisesDone,
        tally: tally,
        leveledUp: leveledUp,
        wrongCount: wrongCount,
      ),
    );
  }

  bool _isLastOfVerse(int at) =>
      at + 1 >= exercises.length ||
      exercises[at + 1].verse.id != exercises[at].verse.id;
}

/// A new game state and what the move caused.
class MemorySessionMove {
  const MemorySessionMove(this.state, [this.events = const []]);

  final MemorySessionState state;
  final List<MemorySessionEvent> events;
}
