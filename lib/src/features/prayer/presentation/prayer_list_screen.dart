import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/prayer/application/prayer_providers.dart';
import 'package:basic_bible/src/features/prayer/application/prayer_reminder.dart';
import 'package:basic_bible/src/features/prayer/application/prayer_verse_text.dart';
import 'package:basic_bible/src/features/prayer/models/prayer_item.dart';
import 'package:basic_bible/src/features/prayer/presentation/prayer_editor_screen.dart';
import 'package:basic_bible/src/features/prayer/presentation/prayer_reminder_sheet.dart';
import 'package:basic_bible/src/features/prayer/presentation/prayer_verse_sheet.dart';
import 'package:basic_bible/src/features/reader/application/view_models/bible_library_view_models.dart';
import 'package:basic_bible/src/widgets/app_back_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// The prayer list: prayers being prayed for and answered prayers, each in
/// its own tab. "Start praying" goes through the open ones one at a time.
class PrayerListScreen extends ConsumerWidget {
  const PrayerListScreen({super.key});

  static const routePath = '/home/prayer-list';
  static const prayRoutePath = '/home/prayer-list/pray';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final prayers = ref.watch(prayerListProvider);
    final praying = [
      for (final item in prayers)
        if (!item.isAnswered) item,
    ];
    // Most recently answered first: the newest testimony on top. Ties fall
    // back to the list order, so every device shows the same order.
    final answered =
        [
          for (final item in prayers)
            if (item.isAnswered) item,
        ]..sort((a, b) {
          final byAnswered = b.answeredAt!.compareTo(a.answeredAt!);
          return byAnswered != 0 ? byAnswered : comparePrayerItems(a, b);
        });
    final reminderSupported = ref
        .read(prayerReminderProvider.notifier)
        .isSupported;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          leading: const AppBackButton(fallbackRoute: '/home'),
          title: Text(t.menuPrayerList),
          actions: [
            if (reminderSupported)
              IconButton(
                tooltip: t.prayerReminderTitle,
                icon: Icon(
                  ref.watch(prayerReminderProvider).enabled
                      ? Icons.notifications_active_outlined
                      : Icons.notifications_none_outlined,
                ),
                onPressed: () => showPrayerReminderSheet(context),
              ),
          ],
          bottom: TabBar(
            tabs: [
              Tab(text: t.prayerTabPraying(praying.length)),
              Tab(text: t.prayerTabAnswered(answered.length)),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => context.push(PrayerEditorScreen.newRoutePath),
          icon: const Icon(Icons.add),
          label: Text(t.prayerAddAction),
        ),
        body: SafeArea(
          top: false,
          child: TabBarView(
            children: [
              _PrayerTab(
                prayers: praying,
                header: praying.isEmpty
                    ? null
                    : _StartPrayingCard(praying.length),
                empty: _EmptyState(
                  icon: Icons.favorite_border,
                  title: t.prayerEmptyTitle,
                  message: t.prayerEmptyMessage,
                ),
              ),
              _PrayerTab(
                prayers: answered,
                empty: _EmptyState(
                  icon: Icons.check_circle_outline,
                  title: t.prayerAnsweredEmptyTitle,
                  message: t.prayerAnsweredEmptyMessage,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PrayerTab extends ConsumerWidget {
  const _PrayerTab({required this.prayers, required this.empty, this.header});

  final List<PrayerItem> prayers;
  final Widget empty;
  final Widget? header;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (prayers.isEmpty) return empty;
    final header = this.header;
    return ListView.builder(
      // Room for the floating "Add prayer" button below the last card.
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
      itemCount: prayers.length + (header == null ? 0 : 1),
      itemBuilder: (context, index) {
        if (header != null && index == 0) return header;
        final item = prayers[index - (header == null ? 0 : 1)];
        return _DismissiblePrayerCard(key: ValueKey(item.id), item: item);
      },
    );
  }
}

/// Swipe away to remove, with Undo.
class _DismissiblePrayerCard extends ConsumerWidget {
  const _DismissiblePrayerCard({super.key, required this.item});

  final PrayerItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    return Dismissible(
      key: ValueKey('dismiss-${item.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          color: colors.errorContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: Icon(Icons.delete_outline, color: colors.onErrorContainer),
      ),
      onDismissed: (_) => removePrayerWithUndo(context, ref, item),
      child: PrayerCard(
        item: item,
        onTap: () => context.push(PrayerEditorScreen.editRoutePath(item.id)),
      ),
    );
  }
}

/// Removes [item] and offers Undo.
void removePrayerWithUndo(
  BuildContext context,
  WidgetRef ref,
  PrayerItem item,
) {
  final t = AppLocalizations.of(context)!;
  final notifier = ref.read(prayerListProvider.notifier);
  notifier.remove(item.id);
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        content: Text(t.prayerRemoved),
        action: SnackBarAction(
          label: t.prayerUndo,
          onPressed: () => notifier.restore(item),
        ),
      ),
    );
}

/// One prayer as a card: title, the start of its details, its verse, and
/// for answered prayers when and how.
class PrayerCard extends ConsumerWidget {
  const PrayerCard({super.key, required this.item, this.onTap});

  final PrayerItem item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final books = ref.watch(readableBibleBooksProvider).value ?? const [];
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final verse = item.verse;
    final answeredAt = item.answeredAt;
    final note = item.isAnswered ? item.answerNote : item.details;

    // Full width whatever the content: the swipe-to-remove wrapper lays the
    // card out in a Stack, which would otherwise let a card without a verse
    // row shrink to its text.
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
                if (answeredAt != null) ...[
                  Row(
                    children: [
                      Icon(
                        Icons.check_circle,
                        size: 16,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        t.prayerAnsweredOn(
                          formatPrayerDate(context, answeredAt),
                        ),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                ],
                Text(item.title, style: theme.textTheme.titleMedium),
                if (note.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    note,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                  ),
                ],
                if (verse != null) ...[
                  const SizedBox(height: 4),
                  // Its own tap target: shows the passage in a sheet, while
                  // the rest of the card opens the prayer.
                  Tooltip(
                    message: t.prayerVerseShow,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => showPrayerVerseSheet(context, ref, verse),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.menu_book_outlined,
                              size: 16,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              prayerVerseLabel(verse, books: books),
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "1 Dec 2026" in the app's language.
String formatPrayerDate(BuildContext context, int millis) => DateFormat.yMMMd(
  Localizations.localeOf(context).toLanguageTag(),
).format(DateTime.fromMillisecondsSinceEpoch(millis));

class _StartPrayingCard extends StatelessWidget {
  const _StartPrayingCard(this.count);

  final int count;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t.prayerStartPrayingTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    t.prayerCount(count),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                ],
              ),
            ),
            FilledButton.icon(
              onPressed: () => context.push(PrayerListScreen.prayRoutePath),
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text(t.prayerStartPraying),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: colors.outline),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              message,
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
