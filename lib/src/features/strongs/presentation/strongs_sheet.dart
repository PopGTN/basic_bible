import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/reader/presentation/reader_scope.dart';
import 'package:basic_bible/src/features/strongs/application/view_models/strongs_view_models.dart';
import 'package:basic_bible/src/features/strongs/models/strongs_models.dart';
import 'package:basic_bible/src/features/strongs/presentation/strongs_concordance_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Opens the Strong's entries of a word from a verse: the sheet a long press
/// or right-click on the word opens.
///
/// [word] is the word as the translation shows it, [ids] its Strong's
/// numbers and [referenceLabel] its verse ("Genesis 1:1"). Open it with a
/// context outside the reader font (`ReaderFontScope.outside`): the sheet is
/// interface text.
Future<void> showStrongsWordSheet(
  BuildContext context, {
  required String word,
  required List<StrongsId> ids,
  String? referenceLabel,
}) {
  return _showSheet(
    context,
    StrongsSheet(word: word, ids: ids, referenceLabel: referenceLabel),
  );
}

/// Opens the dictionary entry for [id] on its own, e.g. from a `{H433}`
/// reference inside another entry.
Future<void> showStrongsEntrySheet(BuildContext context, StrongsId id) {
  return _showSheet(context, StrongsSheet(ids: [id]));
}

Future<void> _showSheet(BuildContext context, Widget sheet) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    // Keeps the reader's scope, so "Find all verses" moves the right reader
    // in split view.
    builder: inReaderScope(context, (_) => sheet),
  );
}

/// One or more Strong's entries, with the word they belong to as a heading
/// when there is one.
class StrongsSheet extends StatelessWidget {
  const StrongsSheet({
    super.key,
    required this.ids,
    this.word,
    this.referenceLabel,
  });

  final List<StrongsId> ids;
  final String? word;
  final String? referenceLabel;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final word = this.word;
    final referenceLabel = this.referenceLabel;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (word != null) ...[
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: t.strongsWordHeading(word),
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (referenceLabel != null)
                    TextSpan(
                      text: '  ·  $referenceLabel',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          for (final (index, id) in ids.indexed) ...[
            if (index > 0)
              Divider(
                height: 40,
                color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
              ),
            StrongsEntryView(id: id),
          ],
          const SizedBox(height: 20),
          Text(
            t.strongsLexiconCredit,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// One dictionary entry: the original word, its transliteration, Strong's
/// definition and KJV renderings, and a button listing every verse with it.
class StrongsEntryView extends ConsumerWidget {
  const StrongsEntryView({super.key, required this.id});

  final StrongsId id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final entry = ref.watch(strongsEntryProvider(id));

    return entry.when(
      loading: () => const SizedBox(
        height: 160,
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (_, _) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Text(t.strongsLoadFailed),
      ),
      data: (entry) {
        if (entry == null) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(t.strongsNoEntry(id.key)),
          );
        }
        final definition = entry.fullDefinition;
        final kjvUsage = entry.kjvUsage;
        void openOther(StrongsId other) =>
            showStrongsEntrySheet(context, other);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            StrongsNumberBadge(id: id),
            const SizedBox(height: 8),
            Directionality(
              textDirection: id.isHebrew
                  ? TextDirection.rtl
                  : TextDirection.ltr,
              child: SizedBox(
                width: double.infinity,
                child: SelectableText(
                  entry.word,
                  style: theme.textTheme.displaySmall?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              [
                entry.transliteration,
                if (entry.pronunciation.isNotEmpty) '(${entry.pronunciation})',
              ].where((part) => part.isNotEmpty).join(' '),
              style: theme.textTheme.titleMedium,
            ),
            if (entry.partOfSpeech case final partOfSpeech?)
              Text(
                partOfSpeech,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            if (definition != null)
              _Section(
                title: t.strongsDefinition,
                text: definition,
                onReferenceTap: openOther,
              ),
            if (kjvUsage != null)
              _Section(
                title: t.strongsKjvUsage,
                text: kjvUsage,
                onReferenceTap: openOther,
              ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.tonalIcon(
                icon: const Icon(Icons.manage_search),
                label: Text(t.strongsFindVerses),
                onPressed: () => openStrongsConcordance(context, id),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// "H7225 · Hebrew" in a small rounded box.
class StrongsNumberBadge extends StatelessWidget {
  const StrongsNumberBadge({super.key, required this.id});

  final StrongsId id;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.secondaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        child: Text(
          '${id.key} · ${id.isHebrew ? t.strongsHebrew : t.strongsGreek}',
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: colors.onSecondaryContainer,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.text,
    required this.onReferenceTap,
  });

  final String title;
  final String text;
  final ValueChanged<StrongsId> onReferenceTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final linkColor = theme.colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text.rich(
            TextSpan(
              children: [
                for (final part in strongsTextParts(text))
                  if (part.reference case final reference?)
                    // A link to another entry, e.g. "plural of H433".
                    WidgetSpan(
                      alignment: PlaceholderAlignment.baseline,
                      baseline: TextBaseline.alphabetic,
                      child: Semantics(
                        link: true,
                        child: InkWell(
                          onTap: () => onReferenceTap(reference),
                          child: Text(
                            reference.key,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: linkColor,
                              fontWeight: FontWeight.w700,
                              decoration: TextDecoration.underline,
                              decorationColor: linkColor,
                            ),
                          ),
                        ),
                      ),
                    )
                  else
                    TextSpan(text: part.text),
              ],
            ),
            style: theme.textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}
