import 'dart:math';

/// How hard each exercise is. The game mode decides *which* exercises a
/// game uses; the difficulty decides *how hard* each one is, so the two
/// combine freely. Stored by name in settings (synced).
///
/// | | Normal | Hard | Extreme |
/// | --- | --- | --- | --- |
/// | Word order | phrases, shorter as the verse is learnt | every word into its own spot | every word into its own spot, with decoy words |
/// | Type it | first letter of each word | whole words | whole words |
/// | Fill in the blanks | blanks grow with the level | at least half the words, more decoys | nearly every word, most decoys |
/// | Blanks | as wide as the word | as wide as the word | all the same width (no length hint) |
/// | Hearts | 5 | 5 | 3 |
/// | XP | ×1 | ×1.5 | ×2 |
///
/// Spaced repetition is judged the same way at every difficulty; whole-word
/// typing counts accuracy per letter, so one typo in a long verse is not a
/// failed review.
enum MemoryDifficulty {
  /// Adapts to how well the passage is known (the default).
  normal,
  hard,
  extreme;

  /// Word order puts every word into its own spot, in any order, instead
  /// of tapping phrases in sequence.
  bool get placeEveryWord => this != normal;

  /// "Type it" asks for every letter of every word, not just the first.
  bool get typeWholeWords => this != normal;

  /// Blanks are all one width, so they do not give away the word's length.
  bool get hideWordLength => this == extreme;

  /// Wrong words added to the bank when placing every word.
  int get placeDecoys => this == extreme ? 3 : 0;

  /// The least share of a piece's words that are blanks.
  double get minBlankRatio => switch (this) {
    normal => 0,
    hard => 0.55,
    extreme => 0.85,
  };

  /// Wrong words in a fill-in-the-blanks bank, at mastery [level].
  int fillDecoys(int level) => switch (this) {
    normal => level < 2 ? 2 : 3,
    hard => 4,
    extreme => 5,
  };

  /// Hearts at the start of a game (when hearts are on).
  int get startingHearts => this == extreme ? 3 : 5;

  /// Applied to the XP of each exercise and its perfect bonus.
  double get xpMultiplier => switch (this) {
    normal => 1,
    hard => 1.5,
    extreme => 2,
  };

  /// [xp] at this difficulty, rounded.
  int scaleXp(int xp) => max(0, (xp * xpMultiplier).round());
}
