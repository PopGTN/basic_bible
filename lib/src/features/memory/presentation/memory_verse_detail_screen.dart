import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/annotations/presentation/tag_input_field.dart';
import 'package:basic_bible/src/features/home/application/view_models/reader_link_opener.dart';
import 'package:basic_bible/src/features/memory/application/view_models/memory_session_view_model.dart';
import 'package:basic_bible/src/features/memory/application/view_models/memory_view_models.dart';
import 'package:basic_bible/src/features/memory/models/memory_text.dart';
import 'package:basic_bible/src/features/memory/models/memory_verse.dart';
import 'package:basic_bible/src/features/memory/presentation/exercises/memory_passage_text.dart';
import 'package:basic_bible/src/features/memory/presentation/memory_home_screen.dart';
import 'package:basic_bible/src/features/memory/presentation/memory_widgets.dart';
import 'package:basic_bible/src/features/reader/application/view_models/bible_library_view_models.dart';
import 'package:basic_bible/src/features/reader/models/reader_deep_link.dart';
import 'package:basic_bible/src/widgets/app_back_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// One memory passage: its text, how well it is known, its tags (edited in
/// place), and ways to practise it alone, read it in context, or remove it.
class MemoryVerseDetailScreen extends ConsumerStatefulWidget {
  const MemoryVerseDetailScreen({super.key, required this.verseId});

  static const routePattern = '/home/memory/verse/:id';
  static String routePathFor(String id) =>
      '/home/memory/verse/${Uri.encodeComponent(id)}';

  final String verseId;

  @override
  ConsumerState<MemoryVerseDetailScreen> createState() =>
      _MemoryVerseDetailScreenState();
}

class _MemoryVerseDetailScreenState
    extends ConsumerState<MemoryVerseDetailScreen> {
  // Shown while the page closes after Delete, so it does not flash the
  // "removed" state on its way out.
  MemoryVerse? _lastSeen;
  bool _leaving = false;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final live = ref.watch(
      memoryVersesProvider.select(
        (verses) => verses.where((v) => v.id == widget.verseId).firstOrNull,
      ),
    );
    if (live != null) _lastSeen = live;
    final verse = _leaving ? _lastSeen : live;

    if (verse == null) {
      // Removed on another device, or an old link.
      return Scaffold(
        appBar: AppBar(
          leading: const AppBackButton(
            fallbackRoute: MemoryHomeScreen.routePath,
          ),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Text(
              t.memoryRemovedMessage,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
          ),
        ),
      );
    }

    final books = ref.watch(readableBibleBooksProvider).value ?? const [];
    final progress = ref.watch(
      memoryProgressProvider.select((all) => all[verse.id]),
    );
    final today = ref.watch(memoryTodayProvider);
    final label = memoryVerseLabel(verse, books: books);

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(fallbackRoute: MemoryHomeScreen.routePath),
        title: Text(label),
        actions: [
          IconButton(
            tooltip: t.deleteAction,
            icon: const Icon(Icons.delete_outline),
            onPressed: _leaving ? null : () => _delete(verse.id),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            Text(
              label,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            if (verse.translationName.isNotEmpty)
              Text(
                verse.translationName,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            const SizedBox(height: 16),
            Card(
              elevation: 0,
              color: colors.surfaceContainerLow,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: MemoryPassageText(
                  tokens: tokenizeMemoryLines([
                    for (final line in verse.lines) line.text,
                  ]),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                MemoryMasteryDots(level: progress?.level ?? 0, size: 10),
                Text(
                  memoryStatusLabel(t, progress, today),
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: colors.primary,
                  ),
                ),
                Text(
                  t.memoryPlayedTimes(progress?.reviews ?? 0),
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            TagInputField(
              tags: verse.tags,
              catalog: ref.watch(memoryTagCatalogProvider),
              labelText: t.memoryTagsLabel,
              hintText: t.memoryTagsHint,
              onChanged: (tags) => ref
                  .read(memoryVersesProvider.notifier)
                  .setTags(verse.id, tags),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => context.push(
                MemorySessionConfig(verseId: verse.id).toLocation(),
              ),
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text(t.memoryPractiseVerseAction),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => _openInReader(verse),
              icon: const Icon(Icons.menu_book_outlined),
              label: Text(t.openInReaderAction),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openInReader(MemoryVerse verse) async {
    await ref
        .read(readerLinkOpenerProvider)
        .open(
          ReaderDeepLink(
            reference: verse.references.first,
            translationId: verse.translationId,
          ),
        );
    if (mounted) context.go('/home');
  }

  /// Back to the list first, so its Undo is shown where the passage
  /// returns.
  void _delete(String id) {
    setState(() => _leaving = true);
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(MemoryHomeScreen.routePath);
    }
    removeMemoryVerseWithUndo(context, ref, id);
  }
}
