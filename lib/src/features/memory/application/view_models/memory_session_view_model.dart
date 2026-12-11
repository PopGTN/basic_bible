import 'dart:async';
import 'dart:math';

import 'package:basic_bible/src/features/memory/application/memory_session.dart';
import 'package:basic_bible/src/features/memory/application/view_models/memory_preferences_view_models.dart';
import 'package:basic_bible/src/features/memory/application/view_models/memory_view_models.dart';
import 'package:basic_bible/src/features/memory/models/memory_days.dart';
import 'package:basic_bible/src/features/memory/models/memory_difficulty.dart';
import 'package:basic_bible/src/features/memory/models/memory_exercises.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What to play: passages with any of [tags] (none = all), or only
/// [verseId]; in [mode] and at [difficulty], or the settings' when null.
///
/// Carried in the game's URL
/// (`/home/memory/play?tag=Psalms&mode=typeIt&difficulty=hard`),
/// so reloading the page on the web restarts the same kind of game.
@immutable
class MemorySessionConfig {
  MemorySessionConfig({
    Iterable<String> tags = const [],
    this.verseId,
    this.mode,
    this.difficulty,
  }) : tags = List.unmodifiable(
         tags.toSet().toList()..sort((a, b) => a.compareTo(b)),
       );

  static const routePath = '/home/memory/play';

  final List<String> tags;
  final String? verseId;
  final MemoryGameMode? mode;
  final MemoryDifficulty? difficulty;

  String toLocation() => Uri(
    path: routePath,
    queryParameters: {
      if (tags.isNotEmpty) 'tag': tags,
      if (verseId != null) 'verse': verseId,
      if (mode != null) 'mode': mode!.name,
      if (difficulty != null) 'difficulty': difficulty!.name,
    },
  ).toString();

  factory MemorySessionConfig.fromUri(Uri uri) {
    final verse = uri.queryParameters['verse'];
    return MemorySessionConfig(
      tags: uri.queryParametersAll['tag'] ?? const [],
      verseId: verse == null || verse.isEmpty ? null : verse,
      mode: MemoryGameMode.values.asNameMap()[uri.queryParameters['mode']],
      difficulty: MemoryDifficulty.values
          .asNameMap()[uri.queryParameters['difficulty']],
    );
  }

  @override
  bool operator ==(Object other) =>
      other is MemorySessionConfig &&
      listEquals(other.tags, tags) &&
      other.verseId == verseId &&
      other.mode == mode &&
      other.difficulty == difficulty;

  @override
  int get hashCode =>
      Object.hash(Object.hashAll(tags), verseId, mode, difficulty);
}

/// Where the shuffles come from; tests replace it with a seeded one.
final memoryRandomProvider = Provider<Random>((ref) => Random());

/// The game being played. Built once from the passages as they were when
/// it started: a sync that arrives mid-game updates the lists, not the
/// game in progress.
final memorySessionProvider = NotifierProvider.autoDispose
    .family<MemorySessionNotifier, MemorySessionState, MemorySessionConfig>(
      MemorySessionNotifier.new,
    );

class MemorySessionNotifier extends Notifier<MemorySessionState> {
  MemorySessionNotifier(this.config);

  final MemorySessionConfig config;

  /// The day the game started on; a game that runs past midnight still
  /// counts for that day.
  late MemoryDay _today;

  @override
  MemorySessionState build() {
    _today = memoryDayOf(DateTime.now());
    final MemoryDifficulty difficulty =
        config.difficulty ?? ref.read(memoryDifficultyProvider);
    final exercises = planMemorySession(
      verses: ref.read(memoryVersesProvider),
      progress: ref.read(memoryProgressProvider),
      mode: config.mode ?? ref.read(memoryGameModeProvider),
      today: _today,
      random: ref.read(memoryRandomProvider),
      tags: config.tags,
      onlyVerseId: config.verseId,
      difficulty: difficulty,
    );
    return MemorySessionState.start(
      exercises,
      heartsEnabled: ref.read(memoryHeartsEnabledProvider),
      difficulty: difficulty,
    );
  }

  void tapTile(int tile) => _apply(state.tapTile(tile));

  void placeTile(int tile, int slot) => _apply(state.placeTile(tile, slot));

  void typeLetter(String letter) => _apply(state.typeLetter(letter));

  void finishLearning() => _apply(state.finishLearning());

  void continueToNext() => _apply(state.continueToNext());

  /// A fresh game with the same settings ("Try again").
  void restart() => ref.invalidateSelf();

  /// Saves what the move earned straight away, so quitting or closing the
  /// app mid-game loses nothing already played.
  void _apply(MemorySessionMove move) {
    if (identical(move.state, state)) return;
    state = move.state;
    for (final event in move.events) {
      unawaited(_save(event));
    }
  }

  Future<void> _save(MemorySessionEvent event) async {
    try {
      switch (event) {
        case MemoryXpEarned(:final xp, :final exercises):
          await ref
              .read(memoryActivityProvider.notifier)
              .record(_today, xp: xp, exercises: exercises);
        case MemoryVerseFinished(:final verseId, :final outcome):
          await ref
              .read(memoryProgressProvider.notifier)
              .recordReview(verseId, outcome, today: _today);
      }
    } catch (error) {
      debugPrint('Memory game: could not save progress: $error');
    }
  }
}
