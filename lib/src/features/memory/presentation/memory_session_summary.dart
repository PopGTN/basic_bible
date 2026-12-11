import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/memory/application/memory_session.dart';
import 'package:basic_bible/src/features/memory/application/view_models/memory_view_models.dart';
import 'package:basic_bible/src/features/memory/models/memory_difficulty.dart';
import 'package:basic_bible/src/features/memory/models/memory_exercises.dart';
import 'package:basic_bible/src/features/memory/models/memory_text.dart';
import 'package:basic_bible/src/features/memory/presentation/exercises/memory_passage_text.dart';
import 'package:basic_bible/src/features/memory/presentation/memory_widgets.dart';
import 'package:basic_bible/src/utils/localized_labels.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The end of a game: XP earned, how many answers were right, passages
/// that went up a level, and the streak and daily goal.
class MemorySessionSummary extends ConsumerWidget {
  const MemorySessionSummary({
    super.key,
    required this.state,
    required this.onDone,
    required this.onPlayAgain,
  });

  final MemorySessionState state;
  final VoidCallback onDone;
  final VoidCallback onPlayAgain;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final stats = ref.watch(memoryStatsProvider);
    final answers = state.correct + state.mistakes;
    final percent = answers == 0
        ? 100
        : (100 * state.correct / answers).round();
    final difficulty =
        state.exercises.firstOrNull?.difficulty ?? MemoryDifficulty.normal;
    return _EndLayout(
      icon: Icons.emoji_events,
      iconColor: theme.colorScheme.tertiary,
      title: t.memorySessionCompleteTitle,
      body: [
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 12,
          runSpacing: 12,
          children: [
            // Earned the hard way: worth showing.
            if (difficulty != MemoryDifficulty.normal)
              _StatChip(
                icon: memoryDifficultyIcon(difficulty),
                label: difficulty.localizedLabel(t),
              ),
            _StatChip(icon: Icons.bolt, label: t.memoryXpEarned(state.xp)),
            _StatChip(
              icon: Icons.track_changes,
              label: t.memoryAccuracy(percent),
            ),
            _StatChip(
              icon: Icons.local_fire_department,
              label: t.memoryStreakDays(stats.streak.current),
            ),
          ],
        ),
        if (state.leveledUp.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            t.memoryLeveledUp(state.leveledUp.length),
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
        ],
        const SizedBox(height: 8),
        Text(
          stats.goalReached
              ? t.memoryGoalReached
              : t.memoryXpToday(stats.todayXp, stats.dailyGoal),
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
      actions: [
        FilledButton(onPressed: onDone, child: Text(t.memoryDone)),
        OutlinedButton(onPressed: onPlayAgain, child: Text(t.memoryPlayAction)),
      ],
    );
  }
}

/// The hearts ran out: show the passage once more, then try again.
class MemoryOutOfHearts extends StatelessWidget {
  const MemoryOutOfHearts({
    super.key,
    required this.exercise,
    required this.reference,
    required this.onTryAgain,
    required this.onDone,
  });

  final MemoryExercise exercise;
  final String reference;
  final VoidCallback onTryAgain;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return _EndLayout(
      icon: Icons.heart_broken,
      iconColor: theme.colorScheme.error,
      title: t.memoryOutOfHeartsTitle,
      body: [
        Text(
          t.memoryOutOfHeartsMessage,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge,
        ),
        const SizedBox(height: 16),
        Card(
          elevation: 0,
          color: theme.colorScheme.surfaceContainerLow,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  reference,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 8),
                MemoryPassageText(
                  tokens: tokenizeMemoryLines([
                    for (final line in exercise.verse.lines) line.text,
                  ]),
                ),
              ],
            ),
          ),
        ),
      ],
      actions: [
        FilledButton(onPressed: onTryAgain, child: Text(t.memoryTryAgain)),
        OutlinedButton(onPressed: onDone, child: Text(t.memoryDone)),
      ],
    );
  }
}

/// No passages match (a tag filter that matches nothing, or a removed
/// passage's link).
class MemoryNothingToPlay extends StatelessWidget {
  const MemoryNothingToPlay({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return _EndLayout(
      icon: Icons.menu_book_outlined,
      iconColor: Theme.of(context).colorScheme.outline,
      title: t.memoryNothingToPlay,
      body: const [],
      actions: [FilledButton(onPressed: onDone, child: Text(t.memoryDone))],
    );
  }
}

class _EndLayout extends StatelessWidget {
  const _EndLayout({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.body,
    required this.actions,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final List<Widget> body;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(icon, size: 72, color: iconColor),
                    const SizedBox(height: 16),
                    Semantics(
                      header: true,
                      liveRegion: true,
                      child: Text(
                        title,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    ...body,
                  ],
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final action in actions) ...[
                SizedBox(height: 52, child: action),
                const SizedBox(height: 8),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Chip(
      avatar: Icon(icon, color: colors.primary),
      label: Text(label),
      side: BorderSide(color: colors.outlineVariant),
    );
  }
}
