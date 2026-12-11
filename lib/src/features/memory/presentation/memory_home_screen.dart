import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/annotations/application/view_models/annotation_data_view_models.dart';
import 'package:basic_bible/src/features/memory/application/view_models/memory_preferences_view_models.dart';
import 'package:basic_bible/src/features/memory/application/view_models/memory_session_view_model.dart';
import 'package:basic_bible/src/features/memory/application/view_models/memory_view_models.dart';
import 'package:basic_bible/src/features/memory/models/memory_difficulty.dart';
import 'package:basic_bible/src/features/memory/models/memory_exercises.dart';
import 'package:basic_bible/src/features/memory/models/memory_scheduler.dart';
import 'package:basic_bible/src/features/memory/models/memory_verse.dart';
import 'package:basic_bible/src/features/memory/presentation/add_memory_verse_screen.dart';
import 'package:basic_bible/src/features/memory/presentation/memory_entry_points.dart';
import 'package:basic_bible/src/features/memory/presentation/memory_verse_detail_screen.dart';
import 'package:basic_bible/src/features/memory/presentation/memory_widgets.dart';
import 'package:basic_bible/src/features/reader/application/view_models/bible_library_view_models.dart';
import 'package:basic_bible/src/features/reader/application/view_models/reader_session_view_models.dart';
import 'package:basic_bible/src/features/reader/presentation/reader_scope.dart';
import 'package:basic_bible/src/features/reader/presentation/reference_picker/reference_picker_screen.dart';
import 'package:basic_bible/src/models/bible_models.dart';
import 'package:basic_bible/src/utils/localized_labels.dart';
import 'package:basic_bible/src/widgets/app_back_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The memory game's home, reached from the Menu: today's streak and goal,
/// the tag filter, a Play card for the filtered passages, and the passages
/// themselves.
class MemoryHomeScreen extends ConsumerWidget {
  const MemoryHomeScreen({super.key});

  static const routePath = '/home/memory';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final verses = ref.watch(memoryVersesProvider);
    final tags = ref.watch(memoryTagsProvider);
    final filter = activeMemoryTagFilter(
      ref.watch(memoryTagFilterProvider),
      tags,
    );
    final shown = [
      for (final verse in verses)
        if (verse.hasAnyTag(filter)) verse,
    ];

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(fallbackRoute: '/home'),
        title: Text(t.menuMemoryGame),
        actions: [
          IconButton(
            tooltip: t.memorySettingsTitle,
            icon: const Icon(Icons.tune),
            onPressed: () => showMemorySettingsSheet(context),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addVerse(context, ref, filter),
        icon: const Icon(Icons.add),
        label: Text(t.memoryAddVerseAction),
      ),
      body: SafeArea(
        top: false,
        child: verses.isEmpty
            ? const _EmptyState()
            : ListView(
                // Room for the floating "Add verse" button below the last
                // card.
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 88),
                children: [
                  const _StatsHeader(),
                  if (tags.isNotEmpty) _TagFilter(tags: tags, active: filter),
                  _PlayCard(verses: shown, filter: filter),
                  if (shown.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        t.memoryNoVersesForTags,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  for (final verse in shown)
                    _DismissibleVerseCard(
                      key: ValueKey(verse.id),
                      verse: verse,
                    ),
                ],
              ),
      ),
    );
  }

  /// Picks a starting verse with the reader's reference picker, then opens
  /// the add page, where "Through verse" can make it a range. The passage
  /// starts with the tags being filtered by, so it shows up in this list.
  Future<void> _addVerse(
    BuildContext context,
    WidgetRef ref,
    Set<String> filter,
  ) async {
    final books = ref.read(readableBibleBooksProvider).value;
    if (books == null || books.isEmpty) return;
    final picked = await Navigator.of(context).push<BibleReference>(
      MaterialPageRoute(
        builder: inReaderScope(
          context,
          (context) => ReferencePickerScreen(
            books: books,
            currentReference: ref.read(currentReferenceProvider),
            showVerseSelector: true,
          ),
        ),
      ),
    );
    if (picked == null || !context.mounted) return;
    final translation = await resolveCurrentTranslation(ref);
    if (!context.mounted) return;
    await openAddMemoryVerse(
      context,
      MemoryVerseDraft(
        choices: [
          [
            BibleReference(
              bookId: picked.bookId,
              chapter: picked.chapter,
              verse: picked.verse ?? 1,
            ),
          ],
        ],
        translationId: translation?.id ?? ref.read(currentTranslationProvider),
        translationName: translation?.name ?? '',
        tags: [...filter],
        canExtend: true,
      ),
      offerOpen: false,
    );
  }
}

/// The saved filter, keeping only tags some passage still has (a tag
/// removed on another device should not leave an empty list behind), in
/// the passages' spelling.
Set<String> activeMemoryTagFilter(Set<String> saved, List<String> tags) {
  final wanted = {for (final tag in saved) tag.toLowerCase()};
  return {
    for (final tag in tags)
      if (wanted.contains(tag.toLowerCase())) tag,
  };
}

/// Streak, today's XP against the goal, and how many passages are known.
class _StatsHeader extends ConsumerWidget {
  const _StatsHeader();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final stats = ref.watch(memoryStatsProvider);
    final colors = Theme.of(context).colorScheme;
    final goalProgress = stats.dailyGoal <= 0
        ? 1.0
        : (stats.todayXp / stats.dailyGoal).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _StatTile(
              label: t.memoryStreakDays(stats.streak.current),
              child: Icon(
                Icons.local_fire_department,
                size: 32,
                color: stats.streak.practisedToday
                    ? colors.tertiary
                    : colors.outline,
              ),
            ),
          ),
          Expanded(
            child: _StatTile(
              label: t.memoryXpToday(stats.todayXp, stats.dailyGoal),
              child: SizedBox.square(
                dimension: 36,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(
                      value: goalProgress,
                      strokeWidth: 4,
                      backgroundColor: colors.surfaceContainerHighest,
                      color: stats.goalReached
                          ? colors.tertiary
                          : colors.primary,
                    ),
                    Icon(
                      stats.goalReached ? Icons.check : Icons.bolt,
                      size: 20,
                      color: stats.goalReached
                          ? colors.tertiary
                          : colors.primary,
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: _StatTile(
              label: t.memoryMasteredCount(stats.mastered),
              child: Icon(
                Icons.emoji_events_outlined,
                size: 32,
                color: stats.mastered > 0 ? colors.primary : colors.outline,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Column(
          children: [
            ExcludeSemantics(child: SizedBox(height: 36, child: child)),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: theme.textTheme.labelMedium,
            ),
          ],
        ),
      ),
    );
  }
}

/// "All" and one chip per tag; several tags play passages with any of them.
class _TagFilter extends ConsumerWidget {
  const _TagFilter({required this.tags, required this.active});

  final List<String> tags;
  final Set<String> active;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final notifier = ref.read(memoryTagFilterProvider.notifier);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          FilterChip(
            label: Text(t.memoryAllTags),
            selected: active.isEmpty,
            showCheckmark: false,
            onSelected: (_) => notifier.clear(),
          ),
          for (final tag in tags)
            FilterChip(
              label: Text(tag),
              selected: active.contains(tag),
              onSelected: (_) => notifier.toggle(tag),
            ),
        ],
      ),
    );
  }
}

/// What a game would hold now, the mode and difficulty, and Play.
class _PlayCard extends ConsumerWidget {
  const _PlayCard({required this.verses, required this.filter});

  final List<MemoryVerse> verses;
  final Set<String> filter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final progress = ref.watch(memoryProgressProvider);
    final today = ref.watch(memoryTodayProvider);
    final mode = ref.watch(memoryGameModeProvider);
    final difficulty = ref.watch(memoryDifficultyProvider);
    var due = 0, fresh = 0;
    for (final verse in verses) {
      final p = progress[verse.id];
      if (p == null || p.level == 0) {
        fresh++;
      } else if (isMemoryDue(p, today)) {
        due++;
      }
    }
    final onCard = colors.onPrimaryContainer;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: colors.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              t.memoryDueCount(due),
              style: theme.textTheme.titleMedium?.copyWith(color: onCard),
            ),
            if (fresh > 0) ...[
              const SizedBox(height: 2),
              Text(
                t.memoryNewCount(fresh),
                style: theme.textTheme.bodyMedium?.copyWith(color: onCard),
              ),
            ],
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final option in MemoryGameMode.values)
                  _PlayChoice(
                    label: option.localizedLabel(t),
                    selected: option == mode,
                    onSelected: () =>
                        ref.read(memoryGameModeProvider.notifier).set(option),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              t.memoryDifficultyLabel,
              style: theme.textTheme.labelLarge?.copyWith(color: onCard),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final option in MemoryDifficulty.values)
                  _PlayChoice(
                    icon: memoryDifficultyIcon(option),
                    label: option.localizedLabel(t),
                    selected: option == difficulty,
                    onSelected: () =>
                        ref.read(memoryDifficultyProvider.notifier).set(option),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            // What the choice changes, so it is never a guess.
            Text(
              difficulty.localizedHint(t),
              style: theme.textTheme.bodySmall?.copyWith(color: onCard),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: verses.isEmpty
                  ? null
                  : () => context.push(
                      MemorySessionConfig(tags: filter).toLocation(),
                    ),
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text(t.memoryPlayAction),
            ),
          ],
        ),
      ),
    );
  }
}

/// A choice on the Play card. The chosen one is filled with the strong
/// colour, so it stands out on the tinted card.
class _PlayChoice extends StatelessWidget {
  const _PlayChoice({
    required this.label,
    required this.selected,
    required this.onSelected,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final foreground = selected ? colors.onPrimary : colors.onSurface;
    return ChoiceChip(
      avatar: icon == null ? null : Icon(icon, size: 18, color: foreground),
      showCheckmark: icon == null,
      checkmarkColor: colors.onPrimary,
      label: Text(label),
      labelStyle: TextStyle(color: foreground),
      selected: selected,
      selectedColor: colors.primary,
      onSelected: (_) => onSelected(),
    );
  }
}

/// Swipe away to remove, with Undo.
class _DismissibleVerseCard extends ConsumerWidget {
  const _DismissibleVerseCard({super.key, required this.verse});

  final MemoryVerse verse;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    return Dismissible(
      key: ValueKey('dismiss-${verse.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          color: colors.errorContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsetsDirectional.only(end: 20),
        child: Icon(Icons.delete_outline, color: colors.onErrorContainer),
      ),
      onDismissed: (_) => removeMemoryVerseWithUndo(context, ref, verse.id),
      child: MemoryVerseCard(
        verse: verse,
        onTap: () =>
            context.push(MemoryVerseDetailScreen.routePathFor(verse.id)),
      ),
    );
  }
}

/// Removes a passage (and its progress) and offers Undo.
Future<void> removeMemoryVerseWithUndo(
  BuildContext context,
  WidgetRef ref,
  String id,
) async {
  final t = AppLocalizations.of(context)!;
  final messenger = ScaffoldMessenger.of(context);
  final notifier = ref.read(memoryVersesProvider.notifier);
  final removal = await notifier.remove(id);
  if (removal == null) return;
  messenger
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        content: Text(t.memoryRemovedMessage),
        action: SnackBarAction(
          label: t.memoryUndo,
          onPressed: () => notifier.restore(removal),
        ),
      ),
    );
}

/// One passage: reference, mastery, the start of its text, when it is due,
/// and its tags.
class MemoryVerseCard extends ConsumerWidget {
  const MemoryVerseCard({super.key, required this.verse, this.onTap});

  final MemoryVerse verse;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final books = ref.watch(readableBibleBooksProvider).value ?? const [];
    final progress = ref.watch(
      memoryProgressProvider.select((all) => all[verse.id]),
    );
    final today = ref.watch(memoryTodayProvider);
    final due =
        progress != null && progress.level > 0 && isMemoryDue(progress, today);

    // Full width whatever the content: Dismissible lays the card out in a
    // Stack, which would otherwise let a short card shrink to its text.
    return SizedBox(
      width: double.infinity,
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 4),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        memoryVerseLabel(verse, books: books),
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    const SizedBox(width: 8),
                    MemoryMasteryDots(level: progress?.level ?? 0),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  verse.text,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      memoryStatusLabel(t, progress, today),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: due ? colors.primary : colors.onSurfaceVariant,
                        fontWeight: due ? FontWeight.w600 : null,
                      ),
                    ),
                    for (final tag in verse.tags) _TagPill(tag),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TagPill extends StatelessWidget {
  const _TagPill(this.tag);

  final String tag;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        tag,
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.onSecondaryContainer,
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.psychology_outlined, size: 48, color: colors.outline),
            const SizedBox(height: 16),
            Text(
              t.memoryEmptyTitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              t.memoryEmptyMessage,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Daily XP goal and whether mistakes cost hearts. Both sync with the
/// app's settings.
Future<void> showMemorySettingsSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => const _MemorySettingsSheet(),
    );

class _MemorySettingsSheet extends ConsumerWidget {
  const _MemorySettingsSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final goal = ref.watch(memoryDailyGoalProvider);
    final hearts = ref.watch(memoryHeartsEnabledProvider);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(0, 0, 0, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(
                t.memorySettingsTitle,
                style: theme.textTheme.titleLarge,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
              child: Text(
                t.memoryDailyGoalLabel,
                style: theme.textTheme.titleSmall,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final option in memoryDailyGoalOptions)
                    ChoiceChip(
                      label: Text(t.memoryXpAmount(option)),
                      selected: option == goal,
                      onSelected: (_) => ref
                          .read(memoryDailyGoalProvider.notifier)
                          .set(option),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              title: Text(t.memoryHeartsLabel),
              subtitle: Text(t.memoryHeartsSubtitle),
              value: hearts,
              onChanged: (value) =>
                  ref.read(memoryHeartsEnabledProvider.notifier).set(value),
            ),
          ],
        ),
      ),
    );
  }
}
