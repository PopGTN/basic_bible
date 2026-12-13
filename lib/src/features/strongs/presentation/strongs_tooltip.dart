import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/strongs/application/view_models/strongs_view_models.dart';
import 'package:basic_bible/src/features/strongs/models/strongs_models.dart';
import 'package:basic_bible/src/features/strongs/presentation/strongs_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The short summary shown while the mouse rests on a Strong's word: the
/// original word, its number, its modern gloss (STEPBible), the start of
/// Strong's definition and the KJV renderings. The full entry is one right-click away
/// ([showStrongsWordSheet]).
class StrongsTooltipContent extends ConsumerWidget {
  const StrongsTooltipContent({super.key, required this.ids});

  /// Most words carry one number; at most two are summarised here, the sheet
  /// shows them all.
  final List<StrongsId> ids;

  static const int _maxEntries = 2;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final lexicon = ref.watch(strongsLexiconProvider);
    final hintStyle = theme.textTheme.labelSmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return lexicon.when(
      loading: () => const SizedBox.square(
        dimension: 24,
        child: Padding(
          padding: EdgeInsets.all(2),
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
      error: (_, _) => Text(t.strongsLoadFailed),
      data: (_) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (index, id) in ids.take(_maxEntries).indexed) ...[
            if (index > 0) const SizedBox(height: 10),
            _TooltipEntry(id: id),
          ],
          const SizedBox(height: 8),
          Text(t.strongsTooltipHint, style: hintStyle),
        ],
      ),
    );
  }
}

class _TooltipEntry extends ConsumerWidget {
  const _TooltipEntry({required this.id});

  final StrongsId id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final lookup = ref.watch(strongsEntryProvider(id));
    if (lookup.isLoading) {
      // One row from the dictionary database: a millisecond or so.
      return const SizedBox(height: 24);
    }
    if (lookup.hasError) {
      return Text(t.strongsLoadFailed, style: theme.textTheme.bodySmall);
    }
    final entry = lookup.asData?.value;
    if (entry == null) {
      return Text(t.strongsNoEntry(id.key), style: theme.textTheme.bodySmall);
    }
    final definition = entry.fullDefinition;
    final kjvUsage = entry.kjvUsage;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 4,
          children: [
            Text(
              entry.word,
              textDirection: id.isHebrew
                  ? TextDirection.rtl
                  : TextDirection.ltr,
              style: theme.textTheme.titleLarge?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
            if (entry.transliteration.isNotEmpty)
              Text(
                entry.transliteration,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontStyle: FontStyle.italic,
                ),
              ),
            StrongsNumberBadge(id: id),
          ],
        ),
        if (entry.glossSummary case final gloss?) ...[
          const SizedBox(height: 4),
          Text(
            shortenStrongsText(gloss, 80),
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
        if (definition != null) ...[
          const SizedBox(height: 4),
          Text(
            shortenStrongsText(strongsPlainText(definition), 120),
            style: theme.textTheme.bodySmall,
          ),
        ],
        if (kjvUsage != null) ...[
          const SizedBox(height: 2),
          Text(
            t.strongsKjvUsageInline(
              shortenStrongsText(strongsPlainText(kjvUsage), 80),
            ),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}

/// [text] cut to at most about [maxLength] characters at a word break, with
/// an ellipsis when anything was cut.
String shortenStrongsText(String text, int maxLength) {
  final trimmed = text.trim();
  if (trimmed.length <= maxLength) return trimmed;
  final cut = trimmed.lastIndexOf(' ', maxLength);
  final end = cut > maxLength ~/ 2 ? cut : maxLength;
  return '${trimmed.substring(0, end).replaceFirst(RegExp(r'[\s,;:]+$'), '')}…';
}
