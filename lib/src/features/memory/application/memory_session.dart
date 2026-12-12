import 'dart:math';

import 'package:basic_bible/src/features/memory/models/memory_days.dart';
import 'package:basic_bible/src/features/memory/models/memory_exercises.dart';
import 'package:basic_bible/src/features/memory/models/memory_progress.dart';
import 'package:basic_bible/src/features/memory/models/memory_scheduler.dart';
import 'package:basic_bible/src/features/memory/models/memory_text.dart';
import 'package:basic_bible/src/features/memory/models/memory_verse.dart';

/// Hearts at the start of a game. A wrong answer costs one; at zero the
/// game ends. They are per game only: never stored, never synced, and they
/// never stop the player from starting another game.
const int memoryStartingHearts = 5;

/// XP for finishing one exercise, and the bonuses.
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
    this.usedTiles = const {},
    this.wrongTile,
    this.wrongCount = 0,
    this.typeMisses = 0,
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
  }) => MemorySessionState(
    exercises: exercises,
    hearts: heartsEnabled ? memoryStartingHearts : null,
    status: exercises.isEmpty
        ? MemorySessionStatus.finished
        : MemorySessionStatus.playing,
  );

  final List<MemoryExercise> exercises;
  final int index;

  /// Right answers so far in the current exercise.
  final int answered;
  final Set<int> usedTiles;

  /// The tile of the last wrong answer, and a counter that changes with
  /// every wrong answer, so the screen can shake the same tile twice.
  final int? wrongTile;
  final int wrongCount;

  /// Wrong letters on the current word in "Type it".
  final int typeMisses;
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
    Set<int>? usedTiles,
    int? wrongTile,
    bool clearWrongTile = false,
    int? wrongCount,
    int? typeMisses,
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
    usedTiles: usedTiles ?? this.usedTiles,
    wrongTile: clearWrongTile ? null : wrongTile ?? this.wrongTile,
    wrongCount: wrongCount ?? this.wrongCount,
    typeMisses: typeMisses ?? this.typeMisses,
    exerciseMistakes: exerciseMistakes ?? this.exerciseMistakes,
    hearts: hearts ?? this.hearts,
    xp: xp ?? this.xp,
    exercisesDone: exercisesDone ?? this.exercisesDone,
    tally: tally ?? this.tally,
    leveledUp: leveledUp ?? this.leveledUp,
    status: status ?? this.status,
  );

  /// The player tapped bank tile [tile].
  MemorySessionMove tapTile(int tile) {
    final exercise = current;
    if (status != MemorySessionStatus.playing ||
        exercise == null ||
        tile < 0 ||
        tile >= exercise.tiles.length ||
        usedTiles.contains(tile)) {
      return MemorySessionMove(this);
    }
    if (exercise.tiles[tile].key == exercise.answerKeys[answered]) {
      return _right(usedTiles: {...usedTiles, tile});
    }
    return _wrong(tile: tile);
  }

  /// The player typed [letter] in "Type it". Two wrong letters on one word
  /// show the word (it still counts as a mistake each time).
  MemorySessionMove typeLetter(String letter) {
    final exercise = current;
    if (status != MemorySessionStatus.playing ||
        exercise == null ||
        exercise.kind != MemoryExerciseKind.typeIt) {
      return MemorySessionMove(this);
    }
    final typed = foldMemoryWord(letter);
    if (typed.isEmpty) return MemorySessionMove(this);
    if (typed[0] == exercise.answerKeys[answered]) return _right();
    final move = _wrong(tile: null);
    if (move.state.status != MemorySessionStatus.playing ||
        move.state.typeMisses < 2) {
      return move;
    }
    // Revealed: move on without another penalty.
    final revealed = move.state._advance();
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

  MemorySessionMove _right({Set<int>? usedTiles}) {
    final verseId = current!.verse.id;
    final before = tally[verseId] ?? (correct: 0, mistakes: 0);
    final next = _copy(
      usedTiles: usedTiles,
      tally: {
        ...tally,
        verseId: (correct: before.correct + 1, mistakes: before.mistakes),
      },
      clearWrongTile: true,
    );
    return next._advance();
  }

  /// One answer further; finishes the exercise after the last one.
  MemorySessionMove _advance() {
    final exercise = current!;
    final answered = this.answered + 1;
    if (answered < exercise.answerCount) {
      return MemorySessionMove(_copy(answered: answered, typeMisses: 0));
    }
    final earned =
        memoryExerciseXp[exercise.kind]! +
        (exerciseMistakes == 0 ? memoryPerfectBonusXp : 0);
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
        typeMisses: 0,
        xp: xp + earned,
        exercisesDone: exercisesDone + 1,
        leveledUp: leveledUp,
        status: MemorySessionStatus.exerciseDone,
      ),
      events,
    );
  }

  MemorySessionMove _wrong({required int? tile}) {
    final verseId = current!.verse.id;
    final before = tally[verseId] ?? (correct: 0, mistakes: 0);
    final hearts = this.hearts == null ? null : this.hearts! - 1;
    final next = _copy(
      wrongTile: tile,
      clearWrongTile: tile == null,
      wrongCount: wrongCount + 1,
      typeMisses: typeMisses + 1,
      exerciseMistakes: exerciseMistakes + 1,
      hearts: hearts,
      tally: {
        ...tally,
        verseId: (correct: before.correct, mistakes: before.mistakes + 1),
      },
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
