import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/home/application/view_models/reader_link_opener.dart';
import 'package:basic_bible/src/features/prayer/application/prayer_providers.dart';
import 'package:basic_bible/src/features/prayer/application/prayer_verse_text.dart';
import 'package:basic_bible/src/features/prayer/models/prayer_item.dart';
import 'package:basic_bible/src/features/prayer/presentation/prayer_editor_screen.dart';
import 'package:basic_bible/src/features/reader/models/reader_deep_link.dart';
import 'package:basic_bible/src/models/bible_models.dart';
import 'package:basic_bible/src/services/trusted_clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Goes through the open prayers one full-screen card at a time: "Amen"
/// moves on, "Answered" records the answer. Prayers prayed for least
/// recently (on this device) come first, so a short session still reaches
/// everyone over a few days.
class PrayModeScreen extends ConsumerStatefulWidget {
  const PrayModeScreen({super.key});

  @override
  ConsumerState<PrayModeScreen> createState() => _PrayModeScreenState();
}

class _PrayModeScreenState extends ConsumerState<PrayModeScreen> {
  final _pages = PageController();

  /// Fixed when the session starts, so the order does not shift under the
  /// user as prayers are marked prayed.
  late final List<PrayerItem> _queue;
  int _page = 0;
  int _prayed = 0;

  @override
  void initState() {
    super.initState();
    final open = [
      for (final item in ref.read(prayerListProvider))
        if (!item.isAnswered) item,
    ];
    _queue = ref.read(prayerActivityStoreProvider).prayingOrder(open);
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  bool get _done => _page >= _queue.length;

  Future<void> _amen(PrayerItem item) async {
    _prayed++;
    await ref
        .read(prayerActivityStoreProvider)
        .recordPrayed(item.id, TrustedClock.instance.nowMillis());
    _next();
  }

  Future<void> _answered(PrayerItem item) async {
    final note = await showPrayerAnswerDialog(context);
    if (note == null || !mounted) return;
    await ref
        .read(prayerListProvider.notifier)
        .markAnswered(item.id, note: note);
    await _amen(item);
  }

  void _next() {
    if (!mounted) return;
    _pages.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  void _openVerse(PrayerVerse verse) {
    ref
        .read(readerLinkOpenerProvider)
        .open(
          ReaderDeepLink(
            reference: BibleReference(
              bookId: verse.bookId,
              chapter: verse.chapter,
              verse: verse.verse,
            ),
          ),
        );
    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    // Live copies, so an edit or answer made meanwhile shows; a prayer
    // removed meanwhile keeps its card for this session.
    final live = {
      for (final item in ref.watch(prayerListProvider)) item.id: item,
    };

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
        child: PageView.builder(
          controller: _pages,
          itemCount: _queue.length + 1,
          onPageChanged: (page) => setState(() => _page = page),
          itemBuilder: (context, index) {
            if (index == _queue.length) {
              return _DonePage(prayed: _prayed, onDone: () => context.pop());
            }
            final item = live[_queue[index].id] ?? _queue[index];
            return _PrayerPage(
              item: item,
              onAmen: () => _amen(item),
              onAnswered: item.isAnswered ? null : () => _answered(item),
              onOpenVerse: item.verse == null
                  ? null
                  : () => _openVerse(item.verse!),
            );
          },
        ),
      ),
    );
  }
}

class _PrayerPage extends StatelessWidget {
  const _PrayerPage({
    required this.item,
    required this.onAmen,
    required this.onAnswered,
    required this.onOpenVerse,
  });

  final PrayerItem item;
  final VoidCallback onAmen;
  final VoidCallback? onAnswered;
  final VoidCallback? onOpenVerse;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final verse = item.verse;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      const SizedBox(height: 32),
                      Icon(
                        Icons.favorite,
                        size: 32,
                        color: theme.colorScheme.primary,
                      ),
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
                        ActionChip(
                          avatar: const Icon(Icons.menu_book_outlined),
                          label: Text(prayerVerseLabel(verse)),
                          tooltip: t.prayerVerseOpen,
                          onPressed: onOpenVerse,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  if (onAnswered != null) ...[
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onAnswered,
                        icon: const Icon(Icons.check_circle_outline),
                        label: Text(t.prayerAnsweredAction),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: FilledButton(
                      onPressed: onAmen,
                      child: Text(t.prayerAmen),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DonePage extends StatelessWidget {
  const _DonePage({required this.prayed, required this.onDone});

  final int prayed;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Center(
      child: Padding(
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
