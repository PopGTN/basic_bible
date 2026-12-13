import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/reader/application/view_models/bible_library_view_models.dart';
import 'package:basic_bible/src/features/reader/application/view_models/reader_session_view_models.dart';
import 'package:basic_bible/src/features/reader/presentation/search/bible_search_screen.dart';
import 'package:basic_bible/src/features/strongs/application/strongs_providers.dart';
import 'package:basic_bible/src/features/strongs/models/strongs_models.dart';
import 'package:basic_bible/src/features/strongs/presentation/strongs_sheet.dart';
import 'package:basic_bible/src/models/bible_models.dart';
import 'package:basic_bible/src/utils/readable_colors.dart';
import 'package:basic_bible/src/utils/reference_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const String _routeName = 'strongs-concordance';

/// Opens the list of every verse (of the translation being read) that uses
/// [id]. Choosing a verse closes the sheets and this screen and shows it in
/// the reader.
Future<void> openStrongsConcordance(BuildContext context, StrongsId id) {
  return Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      settings: const RouteSettings(name: _routeName),
      builder: (_) => StrongsConcordanceScreen(id: id),
    ),
  );
}

class StrongsConcordanceScreen extends ConsumerWidget {
  const StrongsConcordanceScreen({super.key, required this.id});

  final StrongsId id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(t.strongsConcordanceTitle(id.key))),
      body: StrongsConcordanceBody(
        id: id,
        onOpened: () => Navigator.of(context).popUntil(
          (route) => route is! PopupRoute && route.settings.name != _routeName,
        ),
      ),
    );
  }
}

/// The dictionary entry's headline plus the verses using it. Used by
/// [StrongsConcordanceScreen] and, for a search such as "H430", by the Bible
/// search screen. [onOpened] runs after a verse was chosen and the reader
/// pointed at it.
class StrongsConcordanceBody extends ConsumerWidget {
  const StrongsConcordanceBody({
    super.key,
    required this.id,
    required this.onOpened,
  });

  final StrongsId id;
  final VoidCallback onOpened;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final entry = ref.watch(strongsEntryProvider(id)).asData?.value;
    final hits = ref.watch(strongsConcordanceProvider(id));
    final books =
        ref.watch(readableBibleBooksProvider).asData?.value ??
        const <BibleBook>[];

    return hits.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(t.searchFailed('$error'), textAlign: TextAlign.center),
        ),
      ),
      data: (hits) {
        return ListView.separated(
          itemCount: hits.length + 1,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (context, index) {
            if (index == 0) {
              return ListTile(
                title: Text(
                  entry == null
                      ? id.key
                      : '${entry.word}  ${entry.transliteration}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                subtitle: Text(
                  hits.isEmpty
                      ? t.searchNoResults
                      : t.searchResultCount(hits.length),
                ),
                trailing: const Icon(Icons.info_outline),
                onTap: () => showStrongsSheet(context, id),
              );
            }
            final item = hits[index - 1];
            final hit = item.hit;
            return ListTile(
              title: Text(
                '${displayBookNameForReference(books, hit.bookId)} '
                '${hit.chapter}:${hit.verse}',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              subtitle: Text.rich(
                highlightSearchTerms(
                  hit.text,
                  item.words,
                  highlight: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.readablePrimary,
                  ),
                ),
              ),
              onTap: () async {
                await ref
                    .read(currentReferenceProvider.notifier)
                    .setReference(hit.reference);
                if (context.mounted) onOpened();
              },
            );
          },
        );
      },
    );
  }
}
