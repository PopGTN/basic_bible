import 'dart:async';

import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/prayer/application/prayer_providers.dart';
import 'package:basic_bible/src/features/prayer/application/prayer_verse_text.dart';
import 'package:basic_bible/src/features/prayer/models/prayer_item.dart';
import 'package:basic_bible/src/features/prayer/presentation/prayer_editor_screen.dart';
import 'package:basic_bible/src/features/prayer/presentation/prayer_verse_sheet.dart';
import 'package:basic_bible/src/features/reader/application/view_models/bible_library_view_models.dart';
import 'package:basic_bible/src/services/trusted_clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Goes through the open prayers as a row of cards: swipe (or tap "Next")
/// to move on, "Answered" to record an answer. The next card peeks in at
/// the edge so it is clear there is more to swipe to. Prayers prayed for
/// least recently (on this device) come first, so a short session still
/// reaches everyone over a few days.
class PrayModeScreen extends ConsumerStatefulWidget {
  const PrayModeScreen({super.key});

  @override
  ConsumerState<PrayModeScreen> createState() => _PrayModeScreenState();
}

class _PrayModeScreenState extends ConsumerState<PrayModeScreen> {
  /// Cards take most of the width; the rest shows the edges of their
  /// neighbours.
  final _pages = PageController(viewportFraction: 0.88);

  /// Fixed when the session starts, so the order does not shift under the
  /// user as prayers are marked prayed.
  late final List<PrayerItem> _queue;
  int _page = 0;

  /// Prayers moved past this session, by swipe or button. A set, so going
  /// back and forward again does not count one twice.
  final _prayedIds = <String>{};

  @override
  void initState() {
    super.initState();
    final prayers = ref.read(prayerListProvider);
    final activity = ref.read(prayerActivityStoreProvider);
    _queue = activity.prayingOrder([
      for (final item in prayers)
        if (!item.isAnswered) item,
    ]);
    // Housekeeping: drop dates kept for prayers that have since been removed.
    unawaited(activity.forgetAllExcept({for (final item in prayers) item.id}));
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  bool get _done => _page >= _queue.length;

  /// Moving forward past a card, by swipe or button, counts as having
  /// prayed for it; going back does not.
  void _onPageChanged(int page) {
    for (var i = _page; i < page && i < _queue.length; i++) {
      final id = _queue[i].id;
      if (_prayedIds.add(id)) {
        // The order is fixed for this session, so the write need not hold
        // up the page change.
        unawaited(
          ref
              .read(prayerActivityStoreProvider)
              .recordPrayed(id, TrustedClock.instance.nowMillis()),
        );
      }
    }
    setState(() => _page = page);
  }

  Future<void> _answered() async {
    if (_done) return;
    final item = _queue[_page];
    final note = await showPrayerAnswerDialog(context);
    if (note == null || !mounted) return;
    await ref
        .read(prayerListProvider.notifier)
        .markAnswered(item.id, note: note);
    _next();
  }

  void _next() {
    if (!mounted || _done) return;
    _pages.nextPage(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    // Live copies, so an edit or answer made meanwhile shows; a prayer
    // removed meanwhile keeps its card for this session.
    final live = {
      for (final item in ref.watch(prayerListProvider)) item.id: item,
    };
    final current = _done ? null : (live[_queue[_page].id] ?? _queue[_page]);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
        title: _done || _queue.isEmpty
            ? null
            : Text(t.prayerProgress(_page + 1, _queue.length)),
        bottom: _queue.isEmpty
            ? null
            : PreferredSize(
                preferredSize: const Size.fromHeight(4),
                child: LinearProgressIndicator(
                  value: (_page / _queue.length).clamp(0, 1),
                ),
              ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pages,
                itemCount: _queue.length + 1,
                onPageChanged: _onPageChanged,
                itemBuilder: (context, index) => _SwipeCard(
                  controller: _pages,
                  index: index,
                  child: index == _queue.length
                      ? _DoneCard(
                          prayed: _prayedIds.length,
                          onDone: () => context.pop(),
                        )
                      : _PrayerCardContent(
                          item: live[_queue[index].id] ?? _queue[index],
                        ),
                ),
              ),
            ),
            // The buttons act on the card in front, and stay put while
            // the cards move.
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: current == null
                  ? const SizedBox(height: 16)
                  : Padding(
                      key: const ValueKey('actions'),
                      padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                      child: Row(
                        children: [
                          if (!current.isAnswered) ...[
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _answered,
                                icon: const Icon(Icons.check_circle_outline),
                                label: Text(t.prayerAnsweredAction),
                              ),
                            ),
                            const SizedBox(width: 12),
                          ],
                          Expanded(
                            child: FilledButton(
                              onPressed: _next,
                              child: Text(t.prayerNext),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A card in the swipe row. Cards away from the front shrink slightly,
/// which makes the row read as a stack of cards to swipe through.
class _SwipeCard extends StatelessWidget {
  const _SwipeCard({
    required this.controller,
    required this.index,
    required this.child,
  });

  final PageController controller;
  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final card = Card(
      elevation: 2,
      color: theme.colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 16),
      child: AnimatedBuilder(
        animation: controller,
        // Not rebuilt per scroll frame: only the scale changes.
        child: card,
        builder: (context, card) {
          final position =
              controller.hasClients && controller.position.haveDimensions
              ? controller.page ?? controller.initialPage.toDouble()
              : controller.initialPage.toDouble();
          final distance = (position - index).abs().clamp(0.0, 1.0);
          return Transform.scale(scale: 1 - 0.06 * distance, child: card);
        },
      ),
    );
  }
}

class _PrayerCardContent extends ConsumerWidget {
  const _PrayerCardContent({required this.item});

  final PrayerItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final verse = item.verse;
    final books = ref.watch(readableBibleBooksProvider).value ?? const [];

    // Centred in the card when it fits; a long prayer scrolls instead.
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: (constraints.maxHeight - 48).clamp(0, double.infinity),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.favorite, size: 32, color: theme.colorScheme.primary),
              const SizedBox(height: 24),
              Text(
                item.title,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall,
              ),
              if (item.details.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  item.details,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
              ],
              if (verse != null) ...[
                const SizedBox(height: 24),
                // A sheet over the session: reading the verse never ends it.
                ActionChip(
                  avatar: const Icon(Icons.menu_book_outlined),
                  label: Text(prayerVerseLabel(verse, books: books)),
                  tooltip: t.prayerVerseShow,
                  onPressed: () => showPrayerVerseSheet(context, ref, verse),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _DoneCard extends StatelessWidget {
  const _DoneCard({required this.prayed, required this.onDone});

  final int prayed;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.check_circle_outline,
              size: 56,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(t.prayerAmen, style: theme.textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(
              prayed == 0 ? t.prayerSessionNone : t.prayerSessionDone(prayed),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: onDone, child: Text(t.prayerSessionClose)),
          ],
        ),
      ),
    );
  }
}
