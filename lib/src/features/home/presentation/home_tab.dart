import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/home/application/view_models/continue_reading_view_model.dart';
import 'package:basic_bible/src/features/home/application/view_models/home_navigation_view_model.dart';
import 'package:basic_bible/src/features/verse_of_day/application/local_date_view_model.dart';
import 'package:basic_bible/src/features/verse_of_day/application/verse_of_day_view_model.dart';
import 'package:basic_bible/src/features/verse_of_day/presentation/verse_of_day_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// The landing page, laid out like the YouVersion Bible app's home: a
/// greeting, the Verse of the Day front and centre, a way back to where the
/// reader left off, and shortcuts to the rest of the app.
class HomeTab extends ConsumerWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        // Keeps the cards a comfortable reading width on tablets and desktop.
        constraints: const BoxConstraints(maxWidth: 640),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: const [
            _Greeting(),
            SizedBox(height: 16),
            _TodaysVerse(),
            SizedBox(height: 16),
            _ContinueReadingCard(),
            SizedBox(height: 16),
            _Shortcuts(),
          ],
        ),
      ),
    );
  }
}

class _Greeting extends ConsumerWidget {
  const _Greeting();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final date = ref.watch(localDateProvider);
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? t.homeGreetingMorning
        : hour < 18
        ? t.homeGreetingAfternoon
        : t.homeGreetingEvening;
    final dateLabel = DateFormat.MMMMEEEEd(
      Localizations.localeOf(context).toString(),
    ).format(DateTime(date.year, date.month, date.day));

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            greeting,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            dateLabel,
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// The Verse of the Day card. If the verse cannot be loaded the card is left
/// out, so the home page never shows an error for a nice-to-have.
class _TodaysVerse extends ConsumerWidget {
  const _TodaysVerse();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final verseAsync = ref.watch(todaysVerseProvider);
    return verseAsync.when(
      loading: () => const _VersePlaceholder(),
      error: (error, stack) => const SizedBox.shrink(),
      data: (verse) => verse == null
          ? const SizedBox.shrink()
          : VerseOfDayCard(
              verse: verse,
              onTap: () => context.push('/home/verse-of-the-day'),
            ),
    );
  }
}

class _VersePlaceholder extends StatelessWidget {
  const _VersePlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 220,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(28),
      ),
      child: const CircularProgressIndicator(),
    );
  }
}

/// "Continue reading": the book and chapter the reader was last on. Opens
/// the Bible tab, which is already there.
class _ContinueReadingCard extends ConsumerWidget {
  const _ContinueReadingCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final reading = ref.watch(continueReadingProvider);

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: colors.surfaceContainerHigh,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: Icon(Icons.menu_book, color: colors.primary, size: 28),
        title: Text(t.homeContinueReading),
        subtitle: Text(
          '${reading.bookName} ${reading.chapter}  ·  '
          '${reading.translationId.toUpperCase()}',
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () =>
            ref.read(homeTabIndexProvider.notifier).state = HomeTabs.bible,
      ),
    );
  }
}

class _Shortcuts extends ConsumerWidget {
  const _Shortcuts();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    void openTab(int tab) =>
        ref.read(homeTabIndexProvider.notifier).state = tab;

    final items = [
      (
        icon: Icons.note,
        label: t.notesTitle,
        onTap: () => context.push('/home/notes'),
      ),
      (
        icon: Icons.list_alt,
        label: t.menuPrayerList,
        onTap: () => context.push('/coming-soon/prayer'),
      ),
      (
        icon: Icons.library_music,
        label: t.hymnsTab,
        onTap: () => openTab(HomeTabs.hymns),
      ),
      (
        icon: Icons.settings,
        label: t.settings,
        onTap: () => context.push('/home/settings'),
      ),
    ];

    // Two per row, as rows rather than a GridView: a grid cell has a fixed
    // aspect ratio, so a large system text size clipped the labels. Here each
    // row grows to its taller tile, and there is no nested scrollable.
    Widget tile(int i) => _ShortcutTile(
      icon: items[i].icon,
      label: items[i].label,
      onTap: items[i].onTap,
    );
    return Column(
      children: [
        for (var i = 0; i < items.length; i += 2) ...[
          if (i > 0) const SizedBox(height: 12),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: tile(i)),
                const SizedBox(width: 12),
                Expanded(
                  child: i + 1 < items.length
                      ? tile(i + 1)
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _ShortcutTile extends StatelessWidget {
  const _ShortcutTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.secondaryContainer,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Icon(icon, color: colors.onSecondaryContainer),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colors.onSecondaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
