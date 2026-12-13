import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/strongs/application/strongs_providers.dart';
import 'package:basic_bible/src/features/strongs/models/strongs_models.dart';
import 'package:basic_bible/src/features/strongs/presentation/strongs_concordance_screen.dart';
import 'package:basic_bible/src/utils/readable_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Opens the dictionary entry for [id] in a bottom sheet. Safe to call from
/// anywhere a verse or word is shown; entries inside the sheet (`{H433}`)
/// open the same sheet for that entry.
Future<void> showStrongsSheet(BuildContext context, StrongsId id) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (_) => StrongsSheet(id: id),
  );
}

class StrongsSheet extends ConsumerWidget {
  const StrongsSheet({super.key, required this.id});

  final StrongsId id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final entry = ref.watch(strongsEntryProvider(id));

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: entry.when(
          loading: () => const SizedBox(
            height: 160,
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (error, _) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: Text(t.strongsNoEntry(id.key)),
          ),
          data: (entry) {
            if (entry == null) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Text(t.strongsNoEntry(id.key)),
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Chip(
                      label: Text('${t.strongsLabel} ${id.key}'),
                      visualDensity: VisualDensity.compact,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      id.isHebrew ? t.strongsHebrew : t.strongsGreek,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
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
                        color: theme.colorScheme.readablePrimary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  [
                    entry.transliteration,
                    if (entry.pronunciation.isNotEmpty)
                      '(${entry.pronunciation})',
                  ].where((part) => part.isNotEmpty).join(' '),
                  style: theme.textTheme.titleMedium,
                ),
                if (entry.partOfSpeech != null)
                  Text(
                    entry.partOfSpeech!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                if (entry.definition != null)
                  _Section(
                    title: t.strongsDefinition,
                    text: entry.definition!,
                    onEntryTap: (other) => showStrongsSheet(context, other),
                  ),
                if (entry.origin != null)
                  _Section(
                    title: t.strongsOrigin,
                    text: entry.origin!,
                    onEntryTap: (other) => showStrongsSheet(context, other),
                  ),
                if (entry.kjvUsage != null)
                  _Section(
                    title: t.strongsKjvUsage,
                    text: entry.kjvUsage!,
                    onEntryTap: (other) => showStrongsSheet(context, other),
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
                const SizedBox(height: 12),
                Text(
                  t.strongsLexiconCredit,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.text,
    required this.onEntryTap,
  });

  final String title;
  final String text;
  final ValueChanged<StrongsId> onEntryTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
            TextSpan(children: strongsTextSpans(context, text, onEntryTap)),
            style: theme.textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}

final RegExp _entryRef = RegExp(r'\{([HG]\d{1,4})\}');

/// [text] with each `{H433}` cross-reference turned into a tappable
/// "H433" that calls [onTap].
List<InlineSpan> strongsTextSpans(
  BuildContext context,
  String text,
  ValueChanged<StrongsId> onTap,
) {
  final color = Theme.of(context).colorScheme.readablePrimary;
  final spans = <InlineSpan>[];
  var cursor = 0;
  for (final match in _entryRef.allMatches(text)) {
    if (match.start > cursor) {
      spans.add(TextSpan(text: text.substring(cursor, match.start)));
    }
    final id = StrongsId.tryParse(match.group(1));
    if (id == null) {
      spans.add(TextSpan(text: match.group(1)));
    } else {
      spans.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.baseline,
          baseline: TextBaseline.alphabetic,
          child: InkWell(
            onTap: () => onTap(id),
            child: Text(
              id.key,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w700,
                decoration: TextDecoration.underline,
                decorationColor: color,
              ),
            ),
          ),
        ),
      );
    }
    cursor = match.end;
  }
  if (cursor < text.length) spans.add(TextSpan(text: text.substring(cursor)));
  return spans;
}
