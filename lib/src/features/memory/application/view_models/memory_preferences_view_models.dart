import 'package:basic_bible/src/features/memory/models/memory_difficulty.dart';
import 'package:basic_bible/src/features/memory/models/memory_exercises.dart';
import 'package:basic_bible/src/services/shared_preferences_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// The memory game's settings. Mode, difficulty, daily goal and hearts follow the user to
// their other devices (they are in `syncedSettings`); the tag filter stays on
// the device, like the Notes screen's filters.

/// SharedPreferences keys. The synced ones are listed in `syncedSettings`.
abstract final class MemoryPrefsKeys {
  static const mode = 'memory_game_mode';
  static const difficulty = 'memory_difficulty';
  static const dailyGoal = 'memory_daily_goal';
  static const hearts = 'memory_hearts';
  static const tagFilter = 'memory_tag_filter';
}

/// XP a day for the daily goal.
const List<int> memoryDailyGoalOptions = [10, 20, 30, 50];
const int memoryDefaultDailyGoal = 20;

final memoryGameModeProvider =
    NotifierProvider<MemoryGameModeNotifier, MemoryGameMode>(
      MemoryGameModeNotifier.new,
    );

class MemoryGameModeNotifier extends Notifier<MemoryGameMode> {
  @override
  MemoryGameMode build() {
    final name = ref
        .read(sharedPreferencesProvider)
        .getString(MemoryPrefsKeys.mode);
    return MemoryGameMode.values.asNameMap()[name] ?? MemoryGameMode.mixed;
  }

  Future<void> set(MemoryGameMode mode) async {
    state = mode;
    await ref
        .read(sharedPreferencesProvider)
        .setString(MemoryPrefsKeys.mode, mode.name);
  }
}

final memoryDifficultyProvider =
    NotifierProvider<MemoryDifficultyNotifier, MemoryDifficulty>(
      MemoryDifficultyNotifier.new,
    );

class MemoryDifficultyNotifier extends Notifier<MemoryDifficulty> {
  @override
  MemoryDifficulty build() {
    final name = ref
        .read(sharedPreferencesProvider)
        .getString(MemoryPrefsKeys.difficulty);
    return MemoryDifficulty.values.asNameMap()[name] ?? MemoryDifficulty.normal;
  }

  Future<void> set(MemoryDifficulty difficulty) async {
    state = difficulty;
    await ref
        .read(sharedPreferencesProvider)
        .setString(MemoryPrefsKeys.difficulty, difficulty.name);
  }
}

final memoryDailyGoalProvider = NotifierProvider<MemoryDailyGoalNotifier, int>(
  MemoryDailyGoalNotifier.new,
);

class MemoryDailyGoalNotifier extends Notifier<int> {
  @override
  int build() {
    final goal = ref
        .read(sharedPreferencesProvider)
        .getInt(MemoryPrefsKeys.dailyGoal);
    return memoryDailyGoalOptions.contains(goal)
        ? goal!
        : memoryDefaultDailyGoal;
  }

  Future<void> set(int goal) async {
    if (!memoryDailyGoalOptions.contains(goal)) return;
    state = goal;
    await ref
        .read(sharedPreferencesProvider)
        .setInt(MemoryPrefsKeys.dailyGoal, goal);
  }
}

/// Whether wrong answers cost hearts (and a game can end early).
final memoryHeartsEnabledProvider =
    NotifierProvider<MemoryHeartsEnabledNotifier, bool>(
      MemoryHeartsEnabledNotifier.new,
    );

class MemoryHeartsEnabledNotifier extends Notifier<bool> {
  @override
  bool build() =>
      ref.read(sharedPreferencesProvider).getBool(MemoryPrefsKeys.hearts) ??
      true;

  Future<void> set(bool enabled) async {
    state = enabled;
    await ref
        .read(sharedPreferencesProvider)
        .setBool(MemoryPrefsKeys.hearts, enabled);
  }
}

/// The tags whose passages the game uses; empty means every passage.
/// Remembered on this device so the next visit starts where the user was.
final memoryTagFilterProvider =
    NotifierProvider<MemoryTagFilterNotifier, Set<String>>(
      MemoryTagFilterNotifier.new,
    );

class MemoryTagFilterNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => {
    ...?ref
        .read(sharedPreferencesProvider)
        .getStringList(MemoryPrefsKeys.tagFilter),
  };

  Future<void> toggle(String tag) {
    final lower = tag.toLowerCase();
    final has = state.any((t) => t.toLowerCase() == lower);
    return set(
      has
          ? {
              for (final t in state)
                if (t.toLowerCase() != lower) t,
            }
          : {...state, tag},
    );
  }

  Future<void> clear() => set(const {});

  Future<void> set(Set<String> tags) async {
    state = Set.unmodifiable(tags);
    final prefs = ref.read(sharedPreferencesProvider);
    if (tags.isEmpty) {
      await prefs.remove(MemoryPrefsKeys.tagFilter);
    } else {
      await prefs.setStringList(MemoryPrefsKeys.tagFilter, tags.toList());
    }
  }
}
