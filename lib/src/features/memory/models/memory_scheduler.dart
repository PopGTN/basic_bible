import 'dart:math';

import 'package:basic_bible/src/features/memory/models/memory_days.dart';
import 'package:basic_bible/src/features/memory/models/memory_progress.dart';
import 'package:basic_bible/src/features/memory/models/memory_verse.dart';

/// Days until the next review at each mastery level (spaced repetition):
/// new passages come back the next day, mastered ones once a month.
const List<int> memoryReviewIntervals = [0, 1, 2, 4, 7, 14, 30];

/// How one playthrough of a passage went.
enum MemoryOutcome {
  /// No mistakes: one level up.
  perfect,

  /// A few slips (85% or more right): stays at its level.
  good,

  /// Forgotten, or the hearts ran out: one level down.
  failed,
}

/// Judged on the share of right answers, not a count of mistakes, so a
/// 200-word psalm is not held to the standard of a 10-word verse.
MemoryOutcome memoryOutcomeFor({
  required int correct,
  required int mistakes,
  bool outOfHearts = false,
}) {
  if (outOfHearts) return MemoryOutcome.failed;
  if (mistakes == 0) return MemoryOutcome.perfect;
  final total = correct + mistakes;
  return total > 0 && correct / total >= 0.85
      ? MemoryOutcome.good
      : MemoryOutcome.failed;
}

/// Whether [progress] (null = never played) is waiting to be reviewed.
bool isMemoryDue(MemoryProgress? progress, MemoryDay today) {
  if (progress == null || progress.level == 0) return true;
  final due = parseMemoryDay(progress.dueDay);
  return due == null || memoryDaysBetween(today, due) <= 0;
}

/// [current] after a playthrough of [verseId] that went as [outcome].
///
/// Playing a passage before it is due is practice: it is recorded, but the
/// level and due date stay, or extra practice on one evening would push a
/// review weeks ahead without the spacing that makes it stick.
MemoryProgress applyMemoryReview(
  MemoryProgress? current, {
  required String verseId,
  required MemoryOutcome outcome,
  required MemoryDay today,
  required int now,
}) {
  final progress = current ?? MemoryProgress(verseId: verseId, updatedAt: now);
  final reviewed = progress.copyWith(
    lastReviewedAt: now,
    reviews: progress.reviews + 1,
    updatedAt: now,
  );
  if (!isMemoryDue(progress, today)) return reviewed;

  final wasNew = progress.level == 0;
  final level = switch (outcome) {
    MemoryOutcome.perfect => min(progress.level + 1, memoryMaxLevel),
    MemoryOutcome.good => max(progress.level, 1),
    // A new passage that went badly stays new: it comes back today.
    MemoryOutcome.failed => wasNew ? 0 : max(1, progress.level - 1),
  };
  return reviewed.copyWith(
    level: level,
    dueDay: memoryDayKey(addMemoryDays(today, memoryReviewIntervals[level])),
    lapses: outcome == MemoryOutcome.failed && !wasNew
        ? progress.lapses + 1
        : progress.lapses,
    updatedAt: now,
  );
}

/// The passages for one game, best first:
///
/// 1. reviews that are due, the longest overdue first;
/// 2. up to [maxNew] new passages, oldest saved first (learning many at
///    once does not stick);
/// 3. then practice ahead: the passages due soonest.
///
/// Only passages with one of [tags] take part; no tags means all.
List<MemoryVerse> pickMemorySessionVerses({
  required Iterable<MemoryVerse> verses,
  required Map<String, MemoryProgress> progress,
  required MemoryDay today,
  Iterable<String> tags = const [],
  int maxVerses = 5,
  int maxNew = 2,
}) {
  final candidates = [
    for (final verse in verses)
      if (!verse.deleted && verse.hasAnyTag(tags)) verse,
  ];
  int dueOrder(MemoryVerse a, MemoryVerse b) {
    final byDue = (progress[a.id]?.dueDay ?? '').compareTo(
      progress[b.id]?.dueDay ?? '',
    );
    return byDue != 0 ? byDue : a.id.compareTo(b.id);
  }

  bool isNew(MemoryVerse verse) => (progress[verse.id]?.level ?? 0) == 0;

  final due = [
    for (final verse in candidates)
      if (!isNew(verse) && isMemoryDue(progress[verse.id], today)) verse,
  ]..sort(dueOrder);
  final fresh = [
    for (final verse in candidates)
      if (isNew(verse)) verse,
  ]..sort((a, b) => -compareMemoryVerses(a, b));
  final ahead = [
    for (final verse in candidates)
      if (!isNew(verse) && !isMemoryDue(progress[verse.id], today)) verse,
  ]..sort(dueOrder);

  final picked = <MemoryVerse>[...due.take(maxVerses)];
  picked.addAll(fresh.take(min(maxNew, maxVerses - picked.length)));
  picked.addAll(ahead.take(maxVerses - picked.length));
  // With nothing else left, new passages beyond the daily few are better
  // than an empty game.
  if (picked.isEmpty) picked.addAll(fresh.take(maxVerses));
  return picked;
}
