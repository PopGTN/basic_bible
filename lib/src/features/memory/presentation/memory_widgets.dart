import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/memory/models/memory_days.dart';
import 'package:basic_bible/src/features/memory/models/memory_difficulty.dart';
import 'package:basic_bible/src/features/memory/models/memory_progress.dart';
import 'package:basic_bible/src/features/memory/models/memory_scheduler.dart';
import 'package:flutter/material.dart';

/// Small pieces shared by the memory game's screens.

/// "New", "Review today", "Review in 3 days".
String memoryStatusLabel(
  AppLocalizations t,
  MemoryProgress? progress,
  MemoryDay today,
) {
  if (progress == null || progress.level == 0) return t.memoryStatusNew;
  if (isMemoryDue(progress, today)) return t.memoryStatusDue;
  final due = parseMemoryDay(progress.dueDay)!;
  return t.memoryStatusDueIn(memoryDaysBetween(today, due));
}

/// The icon for a difficulty: adapting, a workout, fire.
IconData memoryDifficultyIcon(MemoryDifficulty difficulty) =>
    switch (difficulty) {
      MemoryDifficulty.normal => Icons.trending_up_rounded,
      MemoryDifficulty.hard => Icons.fitness_center_rounded,
      MemoryDifficulty.extreme => Icons.whatshot_rounded,
    };

/// One dot per mastery level, filled up to the passage's level.
class MemoryMasteryDots extends StatelessWidget {
  const MemoryMasteryDots({super.key, required this.level, this.size = 8});

  final int level;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final t = AppLocalizations.of(context)!;
    return Semantics(
      label: t.memoryLevelSemantics(level, memoryMaxLevel),
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 1; i <= memoryMaxLevel; i++)
              Container(
                width: size,
                height: size,
                margin: EdgeInsets.only(right: i == memoryMaxLevel ? 0 : 3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i <= level
                      ? (level >= memoryMasteredLevel
                            ? colors.tertiary
                            : colors.primary)
                      : colors.outlineVariant,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Hearts left in a game, as an icon and a number.
class MemoryHeartsBadge extends StatelessWidget {
  const MemoryHeartsBadge({super.key, required this.hearts});

  final int hearts;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      label: t.memoryHeartsLeft(hearts),
      liveRegion: true,
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              hearts > 0 ? Icons.favorite : Icons.heart_broken,
              color: colors.error,
            ),
            const SizedBox(width: 4),
            Text(
              '$hearts',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: colors.error,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shakes its child sideways whenever [trigger] changes (a wrong answer).
/// Still when the platform asks for reduced motion.
class MemoryShake extends StatelessWidget {
  const MemoryShake({super.key, required this.trigger, required this.child});

  final int trigger;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context) || trigger == 0) return child;
    return TweenAnimationBuilder<double>(
      key: ValueKey(trigger),
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 360),
      builder: (context, value, child) {
        // Three swings that die away.
        final offset = (1 - value) * 8 * _wave(value * 3);
        return Transform.translate(offset: Offset(offset, 0), child: child);
      },
      child: child,
    );
  }

  static double _wave(double x) {
    final t = x - x.floorToDouble();
    return t < 0.5 ? 4 * t - 1 : 3 - 4 * t;
  }
}
