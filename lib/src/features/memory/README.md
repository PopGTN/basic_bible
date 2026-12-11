# Memory game

Duolingo-style practice for memorizing Bible passages. Menu → Memory Game
(`/home/memory`).

## How a player sees it

- **Save a passage** (up to 10 verses of one book) from:
  - the reader's selection bar → `Memorize` (`_handleMemorizePressed`);
  - a note's details page → `Memorize` (each verse range of the note is
    offered; the note's tags come along);
  - the game's `Add verse` (reference picker, then "Through verse" for a
    range).

  All three open `AddMemoryVerseScreen`, which shows the text, takes tags
  (with suggestions from memory and note tags) and saves.
- **Home** (`MemoryHomeScreen`): streak, today's XP against the goal, how
  many passages are memorized; tag chips (`All`, or any of the chosen tags);
  a Play card with the mode and the difficulty; the passages (swipe to
  delete, with Undo).
- **A round** (`MemorySessionScreen`,
  `/home/memory/play?tag=…&verse=…&mode=…&difficulty=…`)
  is about 12 exercises with at most 2 new passages, due ones first:
  1. *Read it through*, the first time a passage is played;
  2. *Fill in the blanks* from a word bank with a few wrong choices;
  3. *Word order*: phrases of 3 words, then 2, then single words as the
     passage is learnt;
  4. *Type it*: the first letter of each word (two misses show the word).
     Skipped for Chinese, where words are not separated by spaces.

  `Mixed` picks the exercise from the passage's level. Long passages are
  played in chunks of about 16 words.
- **Hearts**: 5 per round (3 on Extreme), a mistake costs one; at 0 the
  round ends and the passage is shown again. Can be turned off (settings
  sheet).
- **XP and goal**: fill in 5, word order 5, type it 8, +2 for a perfect
  exercise, all times the difficulty's multiplier; +5 for finishing a round.
  Daily goal 10/20/30/50 XP; a streak counts days with any practice and
  survives until midnight of the next day.

## Difficulty (`models/memory_difficulty.dart`)

The mode picks *which* exercise; the difficulty picks *how hard* it is. It
is chosen on the Play card and synced.

| | Normal | Hard | Extreme |
| --- | --- | --- | --- |
| Word order | phrases that shrink as the passage is learnt | every word into its own spot | the same, plus 3 decoy words |
| Type it | first letter of each word | whole words | whole words |
| Fill in the blanks | blanks grow with the level | at least 55 % blanks, 4 decoys | at least 85 % blanks, 5 decoys |
| Blanks | sized to the word | sized to the word | all the same width (no length hint) |
| Hearts | 5 | 5 | 3 |
| XP | ×1 | ×1.5 | ×2 |

Design notes:

- **Normal adapts, Hard and Extreme don't.** Normal still eases a new
  passage in (phrases, few blanks); the harder tiers are for passages the
  player already knows, so they skip the training wheels from the start.
  Spaced repetition is the same on every tier.
- **Place every word** (`exercise.placeInSlots`): drag a tile onto a spot,
  or tap a spot and then a tile; a tap with no spot chosen fills the next
  empty one. Spots can be filled in any order. A wrong tile costs a heart
  and the spot shakes; a right one locks in.
- **Whole words** (`exercise.wholeWords`): letters are checked as they are
  typed, ignoring case, accents and punctuation; each right letter counts
  towards accuracy, a wrong one is a mistake, and two misses on a word show
  it. The current blank shows what has been typed so far.
- Decoys are words from the player's other passages (and from the other
  chunks of a long passage), cleaned of punctuation like the real tiles so
  they don't give themselves away.
- A Normal round deals exactly what it did before difficulty existed for
  the same `Random`, so the older tests still replay.

## Spaced repetition (`models/memory_scheduler.dart`)

Leitner-style levels 0–6, next review after 0/1/2/4/7/14/30 days. When a
passage's last exercise in a round finishes, the round judges it:

| Accuracy | Outcome | Level |
| --- | --- | --- |
| no mistakes | perfect | +1 (up to 6) |
| ≥ 85 % right | good | the same (a new passage goes to 1) |
| lower, or out of hearts | failed | −1, not below 1 (a new passage stays new and comes back today) |

Practising a passage before it is due never changes its level, so playing
it over and over can't rush it to "memorized" (level 5).

## Code map

| Layer | Files |
| --- | --- |
| `models/` | `memory_verse.dart` (passage, labels), `memory_progress.dart`, `memory_activity.dart` (XP per day per device, streak), `memory_text.dart` (tokenizer, chunks), `memory_exercises.dart`, `memory_difficulty.dart`, `memory_scheduler.dart`, `memory_days.dart` |
| `application/` | `memory_session.dart` (pure, immutable round engine: hearts, XP, moves return events) |
| `data/` | `memory_stores.dart` (`PrefsLwwStore`s), `memory_passage_loader.dart`, `memory_sync.dart` |
| `application/view_models/` | `memory_view_models.dart`, `memory_preferences_view_models.dart`, `memory_session_view_model.dart` |
| `presentation/` | home, add, detail, session screens; `exercises/` views; `memory_entry_points.dart` (what the reader and notes call) |

Everything game-related is pure Dart with an injected `Random`, so the
tests in `test/features/memory/` replay exact rounds.

## Storage and sync

Three SharedPreferences lists, each a `PrefsLwwStore`
(`sync/data/prefs_lww_store.dart`), each its own Drive file, all under one
"Choose what to sync" switch (`SyncDataType.memoryVerses`):

| File | Record | Why separate |
| --- | --- | --- |
| `memory_verses.sync` | `MemoryVerse`: lines (text snapshot), translation, tags | edited by the player |
| `memory_progress.sync` | `MemoryProgress` per passage: level, due day, reviews | written by every round; kept apart so practising on one device never overwrites a tag edit made on another |
| `memory_activity.sync` | `MemoryActivityDay` keyed `day#deviceId` | each device owns its own rows, so two devices practising the same day add up instead of overwriting each other |

The rules every `.sync` file follows: newest `updatedAt` per entry wins,
removals are tombstones for 60 days, fields from newer app versions are
kept (`unknownFields`), stamps come from `TrustedClock`, and a file with a
newer `memorySyncSchema` is left alone. Removing a passage also removes its
progress (and Undo restores both).

Synced settings: mode, difficulty, daily goal, hearts (`syncedSettings`). The tag
filter stays on the device.

## Adding an exercise type

1. Add it to `MemoryExerciseKind` and build it in `buildMemoryExercises`.
2. Give it `answerKeys`/`answerCount` and XP in `memoryExerciseXp`.
3. Add its view in `presentation/exercises/` and its title string.
4. If it should appear in `Mixed`, place it in `memoryExerciseKindFor`.
