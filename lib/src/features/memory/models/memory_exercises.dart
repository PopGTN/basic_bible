import 'dart:math';

import 'package:basic_bible/src/features/memory/models/memory_difficulty.dart';
import 'package:basic_bible/src/features/memory/models/memory_text.dart';
import 'package:basic_bible/src/features/memory/models/memory_verse.dart';

/// Which exercises a game uses. Stored by name in settings.
enum MemoryGameMode {
  /// Picks per passage by how well it is known: the blanks and word order
  /// first, typing once it is nearly memorized.
  mixed,
  fillBlanks,
  wordOrder,
  typeIt,
}

enum MemoryExerciseKind {
  /// Read the passage once before playing with it (new passages only).
  learn,

  /// Tap words from a word bank into the blanks, in order.
  fillBlanks,

  /// Tap the shuffled words or phrases in the right order; on harder
  /// difficulties, drag every word into its own spot.
  wordOrder,

  /// Type the first letter of each word; on harder difficulties, every
  /// letter.
  typeIt,
}

/// A word or phrase in the bank. [key] is what it is compared on, so two
/// tiles with the same word are interchangeable.
class MemoryTile {
  const MemoryTile({required this.label, required this.key});

  final String label;
  final String key;

  @override
  String toString() => label;
}

/// One exercise on one piece ([MemoryChunk]) of a passage.
class MemoryExercise {
  const MemoryExercise({
    required this.kind,
    required this.verse,
    required this.tokens,
    required this.chunkIndex,
    required this.chunkCount,
    this.blanks = const [],
    this.pieces = const [],
    this.tiles = const [],
    this.difficulty = MemoryDifficulty.normal,
  });

  final MemoryExerciseKind kind;
  final MemoryVerse verse;
  final MemoryDifficulty difficulty;

  /// The words of this piece (the whole passage for [MemoryExerciseKind.learn]).
  final List<MemoryToken> tokens;
  final int chunkIndex;
  final int chunkCount;

  /// Fill in the blanks: the blank words (indexes into [tokens]), in order.
  final List<int> blanks;

  /// Word order: the pieces in the right order, as `[start, end)` ranges of
  /// [tokens].
  final List<(int, int)> pieces;

  /// The bank, in the order shown.
  final List<MemoryTile> tiles;

  /// Word order with a spot for every word, filled in any order (by
  /// dragging, or by tapping a spot and then a word).
  bool get placeInSlots =>
      kind == MemoryExerciseKind.wordOrder && difficulty.placeEveryWord;

  /// "Type it" asking for every letter of each word.
  bool get wholeWords =>
      kind == MemoryExerciseKind.typeIt && difficulty.typeWholeWords;

  /// The keys of the right answers, in order. The player is asked for the
  /// next one, except in [placeInSlots], where any spot can be filled.
  List<String> get answerKeys => switch (kind) {
    MemoryExerciseKind.fillBlanks => [
      for (final index in blanks) tokens[index].core,
    ],
    MemoryExerciseKind.wordOrder => [
      for (final (start, end) in pieces) _phraseKey(tokens.sublist(start, end)),
    ],
    MemoryExerciseKind.typeIt => [
      for (final token in tokens) wholeWords ? token.core : token.firstLetter,
    ],
    MemoryExerciseKind.learn => const [],
  };

  /// How many answers finish the exercise.
  int get answerCount => switch (kind) {
    MemoryExerciseKind.fillBlanks => blanks.length,
    MemoryExerciseKind.wordOrder => pieces.length,
    MemoryExerciseKind.typeIt => tokens.length,
    MemoryExerciseKind.learn => 0,
  };

  /// Whether [tokens] index [index] is still hidden after [answered] right
  /// answers (fill in the blanks and type it).
  bool isHidden(int index, int answered) => switch (kind) {
    MemoryExerciseKind.fillBlanks => blanks.indexOf(index) >= answered,
    MemoryExerciseKind.typeIt => index >= answered,
    MemoryExerciseKind.wordOrder || MemoryExerciseKind.learn => false,
  };
}

String _phraseKey(List<MemoryToken> tokens) =>
    tokens.map((token) => token.core).join(' ');

/// Share of a piece's words that are blanks, by mastery level.
const List<double> memoryBlankRatios = [0.25, 0.4, 0.55, 0.7, 0.85, 1, 1];

/// The exercise kind for piece [chunkIndex] of a passage at [level].
MemoryExerciseKind memoryExerciseKindFor({
  required MemoryGameMode mode,
  required int level,
  required int chunkIndex,
  required bool canType,
}) {
  final kind = switch (mode) {
    MemoryGameMode.fillBlanks => MemoryExerciseKind.fillBlanks,
    MemoryGameMode.wordOrder => MemoryExerciseKind.wordOrder,
    MemoryGameMode.typeIt => MemoryExerciseKind.typeIt,
    MemoryGameMode.mixed => switch (level) {
      <= 1 => MemoryExerciseKind.fillBlanks,
      2 when chunkIndex.isEven => MemoryExerciseKind.wordOrder,
      2 => MemoryExerciseKind.fillBlanks,
      3 when chunkIndex.isEven => MemoryExerciseKind.fillBlanks,
      3 => MemoryExerciseKind.wordOrder,
      4 when chunkIndex.isEven => MemoryExerciseKind.wordOrder,
      _ => MemoryExerciseKind.typeIt,
    },
  };
  return kind == MemoryExerciseKind.typeIt && !canType
      ? MemoryExerciseKind.fillBlanks
      : kind;
}

/// The exercises for one passage: a read-through first while it is new,
/// then one exercise per piece, harder at higher [level]s.
///
/// [otherWords] are words from the user's other passages, used as wrong
/// choices in the word bank. [random] is injected so tests can repeat a
/// game exactly.
List<MemoryExercise> buildMemoryExercises({
  required MemoryVerse verse,
  required int level,
  required MemoryGameMode mode,
  required Random random,
  Iterable<String> otherWords = const [],
  MemoryDifficulty difficulty = MemoryDifficulty.normal,
}) {
  final tokens = tokenizeMemoryLines([
    for (final line in verse.lines) line.text,
  ]);
  if (tokens.isEmpty) return const [];
  final chunks = chunkMemoryTokens(tokens);
  final canType = memoryTextSupportsTyping(tokens);
  return [
    if (level == 0)
      MemoryExercise(
        kind: MemoryExerciseKind.learn,
        verse: verse,
        tokens: tokens,
        chunkIndex: 0,
        chunkCount: chunks.length,
        difficulty: difficulty,
      ),
    for (var i = 0; i < chunks.length; i++)
      _exerciseFor(
        kind: memoryExerciseKindFor(
          mode: mode,
          level: level,
          chunkIndex: i,
          canType: canType,
        ),
        verse: verse,
        tokens: tokens.sublist(chunks[i].start, chunks[i].end),
        chunkIndex: i,
        chunkCount: chunks.length,
        level: level,
        difficulty: difficulty,
        random: random,
        otherWords: [
          ...otherWords,
          for (var j = 0; j < tokens.length; j++)
            if (j < chunks[i].start || j >= chunks[i].end) tokens[j].word,
        ],
      ),
  ];
}

MemoryExercise _exerciseFor({
  required MemoryExerciseKind kind,
  required MemoryVerse verse,
  required List<MemoryToken> tokens,
  required int chunkIndex,
  required int chunkCount,
  required int level,
  required MemoryDifficulty difficulty,
  required Random random,
  required List<String> otherWords,
}) {
  switch (kind) {
    case MemoryExerciseKind.fillBlanks:
      final blanks = _pickBlanks(tokens, level, difficulty, random);
      return MemoryExercise(
        kind: kind,
        verse: verse,
        tokens: tokens,
        chunkIndex: chunkIndex,
        chunkCount: chunkCount,
        difficulty: difficulty,
        blanks: blanks,
        tiles: [
          for (final index in blanks)
            MemoryTile(label: tokens[index].word, key: tokens[index].core),
          ..._distractors(
            tokens,
            otherWords,
            count: difficulty.fillDecoys(level),
            random: random,
          ),
        ]..shuffle(random),
      );
    case MemoryExerciseKind.wordOrder:
      final pieces = _pieces(tokens.length, level, difficulty);
      final shuffled = [...pieces];
      _shuffleAwayFromOrder(shuffled, random);
      final tiles = [
        for (final (start, end) in shuffled)
          MemoryTile(
            label: tokens.sublist(start, end).map((t) => t.word).join(' '),
            key: _phraseKey(tokens.sublist(start, end)),
          ),
      ];
      if (difficulty.placeDecoys > 0) {
        // Mixed in at random places, so the bank's order gives nothing away.
        for (final decoy in _distractors(
          tokens,
          otherWords,
          count: difficulty.placeDecoys,
          random: random,
        )) {
          tiles.insert(random.nextInt(tiles.length + 1), decoy);
        }
      }
      return MemoryExercise(
        kind: kind,
        verse: verse,
        tokens: tokens,
        chunkIndex: chunkIndex,
        chunkCount: chunkCount,
        difficulty: difficulty,
        pieces: pieces,
        tiles: tiles,
      );
    case MemoryExerciseKind.typeIt || MemoryExerciseKind.learn:
      return MemoryExercise(
        kind: kind,
        verse: verse,
        tokens: tokens,
        chunkIndex: chunkIndex,
        chunkCount: chunkCount,
        difficulty: difficulty,
      );
  }
}

/// More blanks at higher levels (and harder difficulties). While a passage
/// is still young the longer words are hidden first: "the" and "of" teach
/// nothing.
List<int> _pickBlanks(
  List<MemoryToken> tokens,
  int level,
  MemoryDifficulty difficulty,
  Random random,
) {
  final ratio = max(
    memoryBlankRatios[level.clamp(0, memoryBlankRatios.length - 1)],
    difficulty.minBlankRatio,
  );
  final count = max(1, (tokens.length * ratio).round());
  final indexes = [for (var i = 0; i < tokens.length; i++) i];
  if (level < 3) {
    final weight = {
      for (final i in indexes)
        i: tokens[i].core.length + random.nextDouble() * 3,
    };
    indexes.sort((a, b) => weight[b]!.compareTo(weight[a]!));
  } else {
    indexes.shuffle(random);
  }
  return indexes.take(count).toList()..sort();
}

List<MemoryTile> _distractors(
  List<MemoryToken> tokens,
  List<String> otherWords, {
  required int count,
  required Random random,
}) {
  final taken = {for (final token in tokens) token.core};
  final pool = <String, String>{};
  for (final raw in otherWords) {
    // Without its punctuation ("shepherd;" -> "shepherd"), like the real
    // tiles, or a decoy would give itself away.
    final cleaned = tokenizeMemoryLines([raw]);
    if (cleaned.isEmpty) continue;
    final word = cleaned.first.word;
    final core = foldMemoryWord(word);
    if (core.isEmpty || taken.contains(core)) continue;
    pool.putIfAbsent(core, () => word);
  }
  final choices = pool.entries.toList()..shuffle(random);
  return [
    for (final entry in choices.take(count))
      // Never equal to a real answer key.
      MemoryTile(label: entry.value, key: '\u0000${entry.key}'),
  ];
}

/// Splits a piece of [length] words into phrases: three words at a time
/// while a passage is new, single words once it is well known (or always,
/// when every word is placed on its own).
List<(int, int)> _pieces(int length, int level, MemoryDifficulty difficulty) {
  final size = length <= 4 || difficulty.placeEveryWord
      ? 1
      : switch (level) {
          <= 2 => 3,
          3 => 2,
          _ => 1,
        };
  return [
    for (var start = 0; start < length; start += size)
      (start, min(start + size, length)),
  ];
}

/// Shuffles [items], trying again if the result happens to be the original
/// order (there is no puzzle then).
void _shuffleAwayFromOrder<T>(List<T> items, Random random) {
  if (items.length < 2) return;
  final original = [...items];
  for (var attempt = 0; attempt < 8; attempt++) {
    items.shuffle(random);
    for (var i = 0; i < items.length; i++) {
      if (items[i] != original[i]) return;
    }
  }
  // Still in order after eight tries (two items, unlucky): swap the first two.
  final first = items[0];
  items[0] = items[1];
  items[1] = first;
}
