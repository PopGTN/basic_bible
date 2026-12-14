import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/reader/presentation/reader_scope.dart';
import 'package:basic_bible/src/features/strongs/application/view_models/strongs_view_models.dart';
import 'package:basic_bible/src/features/strongs/models/strongs_models.dart';
import 'package:basic_bible/src/features/strongs/presentation/strongs_concordance_screen.dart';
import 'package:basic_bible/src/features/strongs/presentation/strongs_sources_sheet.dart';
import 'package:basic_bible/src/widgets/horizontal_mouse_scroll_list.dart';
import 'package:flutter/gestures.dart' show TapGestureRecognizer;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Opens the Strong's entries of a word from a verse: the sheet a long press
/// or right-click on the word opens.
///
/// [verseWords] are the verse's tagged words in reading order
/// ([StrongsWord.fromVerse]); the sheet lists them so another word of the
/// verse is one tap away, which also helps when a translation tagged the
/// pressed word with the wrong number. [referenceLabel] is the verse
/// ("Genesis 1:1"). Open it with a context outside the reader font
/// (`ReaderFontScope.outside`): the sheet is interface text.
Future<void> showStrongsWordSheet(
  BuildContext context, {
  required StrongsWord word,
  List<StrongsWord> verseWords = const [],
  String? referenceLabel,
}) {
  return _showSheet(
    context,
    StrongsWordSheet(
      word: word,
      verseWords: verseWords,
      referenceLabel: referenceLabel,
    ),
  );
}

/// Opens the dictionary entry for [id] on its own, e.g. from a `{H433}`
/// reference inside another entry.
Future<void> showStrongsEntrySheet(BuildContext context, StrongsId id) {
  return _showSheet(context, StrongsEntrySheet(id: id));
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

/// A word of a verse: its heading, the verse's other tagged words to switch
/// to, and the dictionary entry of each of its numbers.
class StrongsWordSheet extends StatefulWidget {
  const StrongsWordSheet({
    super.key,
    required this.word,
    this.verseWords = const [],
    this.referenceLabel,
  });

  /// The word the sheet opens on.
  final StrongsWord word;
  final List<StrongsWord> verseWords;
  final String? referenceLabel;

  @override
  State<StrongsWordSheet> createState() => _StrongsWordSheetState();
}

class _StrongsWordSheetState extends State<StrongsWordSheet> {
  late StrongsWord _selected = widget.word;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final referenceLabel = widget.referenceLabel;

    return _SheetBody(
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: t.strongsWordHeading(_selected.text),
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
        // Only worth showing when there is another word to go to.
        if (widget.verseWords.length > 1) ...[
          const SizedBox(height: 10),
          _FullWidth(
            child: StrongsVerseWordsStrip(
              words: widget.verseWords,
              selected: _selected,
              onSelected: (word) => setState(() => _selected = word),
              padding: _sheetPadding,
            ),
          ),
        ],
        const SizedBox(height: 12),
        for (final (index, id) in _selected.ids.indexed) ...[
          if (index > 0)
            Divider(
              height: 40,
              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
            ),
          StrongsEntryView(key: ValueKey(id), id: id),
        ],
      ],
    );
  }
}

/// One dictionary entry on its own.
class StrongsEntrySheet extends StatelessWidget {
  const StrongsEntrySheet({super.key, required this.id});

  final StrongsId id;

  @override
  Widget build(BuildContext context) =>
      _SheetBody(children: [StrongsEntryView(id: id)]);
}

const double _sheetPadding = 20;

/// The sheets' scrolling body, ending with the dictionary's credit line.
/// Children get the sheet's side padding, except a [_FullWidth] one.
class _SheetBody extends StatelessWidget {
  const _SheetBody({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    Widget padded(Widget child) => child is _FullWidth
        ? child
        : Padding(
            padding: const EdgeInsets.symmetric(horizontal: _sheetPadding),
            child: child,
          );
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          ...children.map(padded),
          const SizedBox(height: 16),
          const StrongsSourcesLine(),
        ],
      ),
    );
  }
}

/// The dictionary's credit: one quiet line naming its sources
/// ("© Strong's · STEPBible") that opens the full credits
/// ([showStrongsSourcesSheet]), styled like the copyright line at the end
/// of each chapter.
class StrongsSourcesLine extends StatelessWidget {
  const StrongsSourcesLine({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    return Center(
      child: TextButton.icon(
        onPressed: () => showStrongsSourcesSheet(context),
        icon: Icon(Icons.copyright, size: 16, color: color),
        label: Text(
          AppLocalizations.of(context)!.strongsSourcesButton,
          style: theme.textTheme.bodySmall?.copyWith(color: color),
        ),
      ),
    );
  }
}

/// A sheet row that spans the sheet's whole width instead of its padded
/// column: a sideways-scrolling strip runs to the edge, so a chip cut off
/// there shows that there is more.
class _FullWidth extends StatelessWidget {
  const _FullWidth({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

/// The verse's tagged words in reading order, one chip each ("God  H430"),
/// [selected] highlighted: like a one-line interlinear. Scrolls sideways
/// (also with a mouse wheel) and starts with [selected] in view.
class StrongsVerseWordsStrip extends StatefulWidget {
  const StrongsVerseWordsStrip({
    super.key,
    required this.words,
    required this.selected,
    required this.onSelected,
    this.padding = 0,
  });

  final List<StrongsWord> words;
  final StrongsWord selected;
  final ValueChanged<StrongsWord> onSelected;

  /// Space before the first chip and after the last (and before the
  /// title), inside the scrolling row, so the row can reach the edges.
  final double padding;

  @override
  State<StrongsVerseWordsStrip> createState() => _StrongsVerseWordsStripState();
}

class _StrongsVerseWordsStripState extends State<StrongsVerseWordsStrip> {
  // Marks the word the sheet opened on, to scroll it into view once.
  final GlobalKey _initialChip = GlobalKey();
  late final StrongsWord _initial = widget.selected;

  @override
  void initState() {
    super.initState();
    // The pressed word can be far along a long verse.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final chip = _initialChip.currentContext;
      if (chip != null && chip.mounted) {
        Scrollable.ensureVisible(chip, alignment: 0.5);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final numberStyle = theme.textTheme.labelSmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: widget.padding),
          child: Text(
            t.strongsVerseWordsTitle,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(height: 6),
        HorizontalMouseScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: widget.padding),
            child: Row(
              children: [
                for (final word in widget.words)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      key: word == _initial ? _initialChip : null,
                      showCheckmark: false,
                      visualDensity: VisualDensity.compact,
                      selected: word == widget.selected,
                      onSelected: (_) => widget.onSelected(word),
                      label: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(text: word.text),
                            TextSpan(
                              text:
                                  '  ${word.ids.map((id) => id.key).join(' ')}',
                              style: numberStyle,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// One dictionary entry: the original word, its transliteration, its modern
/// meaning (STEPBible), Strong's definition and KJV renderings, and a button
/// listing every verse with it.
class StrongsEntryView extends ConsumerWidget {
  const StrongsEntryView({super.key, required this.id});

  final StrongsId id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final entry = ref.watch(strongsEntryProvider(id));
    // The meanings in the app's language arrive with their first download;
    // until then the entry's are English.
    final language = ref.watch(strongsLanguageProvider);
    final downloading =
        ref.watch(strongsMeaningsFileProvider(language)) != null &&
        ref.watch(strongsMeaningsReadyProvider(language)).isLoading;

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
        // The entries the text refers to ({H433}), each read on its own, so
        // a reference can name its word ("H433 ʼĕlôwahh “god”"); until it
        // arrives the reference shows just its number.
        final named = {
          for (final text in [definition, kjvUsage])
            if (text != null)
              for (final part in strongsTextParts(text))
                if (part.reference case final reference?)
                  reference: ref
                      .watch(strongsEntryProvider(reference))
                      .asData
                      ?.value,
        };
        StrongsEntry? lookup(StrongsId other) => named[other];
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
            if (entry.senses.isNotEmpty)
              StrongsMeaningSection(entry: entry, downloading: downloading),
            if (definition != null)
              _Section(
                title: t.strongsDefinition,
                text: definition,
                onReferenceTap: openOther,
                lookup: lookup,
              ),
            if (kjvUsage != null)
              _Section(
                title: t.strongsKjvUsage,
                text: kjvUsage,
                onReferenceTap: openOther,
                lookup: lookup,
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

/// The "Meaning" part of an entry, in the app's language when it has its
/// own (see [StrongsMeaningSource]):
/// - STEPBible: the glosses (one per sense) and, for Greek, the lexicon text
///   from Abbott-Smith, folded when it is long. Glosses translated by
///   machine say so.
/// - UBS: each meaning's glosses with its short definition.
class StrongsMeaningSection extends StatelessWidget {
  const StrongsMeaningSection({
    super.key,
    required this.entry,
    this.downloading = false,
  });

  final StrongsEntry entry;

  /// The meanings in the app's language are being downloaded: [entry]'s
  /// are English until they arrive.
  final bool downloading;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final ubs = entry.meaningSource == StrongsMeaningSource.ubs;
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionTitle(
            t.strongsMeaning,
            source: ubs ? _ubsName : _stepBibleName,
          ),
          if (entry.glossesTranslated)
            _MeaningNote(
              icon: const Icon(Icons.translate, size: 14),
              text: t.strongsMachineTranslated,
            ),
          if (downloading)
            _MeaningNote(
              icon: const SizedBox.square(
                dimension: 12,
                child: CircularProgressIndicator(strokeWidth: 1.5),
              ),
              text: t.strongsMeaningsDownloading,
            ),
          const SizedBox(height: 4),
          if (ubs)
            _UbsMeanings(senses: entry.senses)
          else
            _StepBibleMeanings(senses: entry.senses),
        ],
      ),
    );
  }
}

/// A small line under the Meaning title: where the text came from, or that
/// the reader's language is on its way.
class _MeaningNote extends StatelessWidget {
  const _MeaningNote({required this.icon, required this.text});

  final Widget icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Row(
        children: [
          IconTheme.merge(
            data: IconThemeData(color: color),
            child: icon,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              style: theme.textTheme.labelSmall?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}

/// STEPBible's glosses, then the Greek lexicon text of each sense.
class _StepBibleMeanings extends StatelessWidget {
  const _StepBibleMeanings({required this.senses});

  final List<StrongsSense> senses;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final glosses = <String>[];
    // Some numbers repeat one meaning under several senses (G2264 lists the
    // same entry for each Herod); each text is shown once.
    final meanings = <StrongsSense>[];
    for (final sense in senses) {
      if (!glosses.contains(sense.gloss)) glosses.add(sense.gloss);
      final meaning = sense.meaning;
      if (meaning != null && meanings.every((m) => m.meaning != meaning)) {
        meanings.add(sense);
      }
    }
    final glossStyle = theme.textTheme.titleMedium?.copyWith(
      fontWeight: FontWeight.w600,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (glosses.length == 1)
          Text(glosses.single, style: glossStyle)
        else
          for (final gloss in glosses) Text('•  $gloss', style: glossStyle),
        for (final sense in meanings) ...[
          const SizedBox(height: 8),
          if (meanings.length > 1)
            Text(
              sense.gloss,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          StrongsLexiconText(markup: sense.meaning!),
        ],
      ],
    );
  }
}

/// The UBS dictionary's meanings: each one's glosses in bold over its short
/// definition. Words with many meanings (H1 has ten) start with the first
/// few and a "Show more" button.
class _UbsMeanings extends StatefulWidget {
  const _UbsMeanings({required this.senses});

  final List<StrongsSense> senses;

  /// Shown before "Show more", when there are more than [foldAfter] + 1.
  static const int foldAfter = 4;

  @override
  State<_UbsMeanings> createState() => _UbsMeaningsState();
}

class _UbsMeaningsState extends State<_UbsMeanings> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final senses = widget.senses;
    final foldable = senses.length > _UbsMeanings.foldAfter + 1;
    final shown = foldable && !_expanded
        ? senses.take(_UbsMeanings.foldAfter)
        : senses;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (index, sense) in shown.indexed) ...[
          if (index > 0) const SizedBox(height: 10),
          Text(
            sense.gloss,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          if (sense.meaning case final definition?)
            Text(
              definition,
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
            ),
        ],
        if (foldable)
          TextButton(
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              visualDensity: VisualDensity.compact,
            ),
            onPressed: () => setState(() => _expanded = !_expanded),
            child: Text(_expanded ? t.showLessAction : t.showMoreAction),
          ),
      ],
    );
  }
}

/// Lexicon text with its bold and italic, cut to a few lines with a
/// "Show more" button when it is long (Abbott-Smith's longest entries run to
/// several screens).
class StrongsLexiconText extends StatefulWidget {
  const StrongsLexiconText({super.key, required this.markup});

  final String markup;

  /// Texts longer than this many characters start folded.
  static const int foldAfterCharacters = 480;
  static const int foldedLines = 8;

  @override
  State<StrongsLexiconText> createState() => _StrongsLexiconTextState();
}

class _StrongsLexiconTextState extends State<StrongsLexiconText> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final foldable =
        strongsMarkupPlainText(widget.markup).length >
        StrongsLexiconText.foldAfterCharacters;
    final folded = foldable && !_expanded;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            children: [
              for (final run in strongsMarkupRuns(widget.markup))
                TextSpan(
                  text: run.text,
                  style: TextStyle(
                    fontWeight: run.bold ? FontWeight.w700 : null,
                    fontStyle: run.italic ? FontStyle.italic : null,
                  ),
                ),
            ],
          ),
          style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
          maxLines: folded ? StrongsLexiconText.foldedLines : null,
          overflow: folded ? TextOverflow.ellipsis : null,
        ),
        if (foldable)
          TextButton(
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              visualDensity: VisualDensity.compact,
            ),
            onPressed: () => setState(() => _expanded = !_expanded),
            child: Text(_expanded ? t.showLessAction : t.showMoreAction),
          ),
      ],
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

/// A titled part of an entry. References to other entries (`{H7218}` in the
/// data) read as links naming the word, "H7218 rôʼsh “head”", and open that
/// entry when tapped. They are text spans, not widgets, so they wrap with
/// the sentence and screen readers announce each as a link.
class _Section extends StatefulWidget {
  const _Section({
    required this.title,
    required this.text,
    required this.onReferenceTap,
    this.lookup,
  });

  final String title;
  final String text;
  final ValueChanged<StrongsId> onReferenceTap;

  /// Finds a referenced entry, to name it. Without it, or for a number the
  /// dictionary lacks, the link is just the number.
  final StrongsEntry? Function(StrongsId)? lookup;

  @override
  State<_Section> createState() => _SectionState();
}

class _SectionState extends State<_Section> {
  late List<StrongsTextPart> _parts;
  // One per reference in [_parts], in order.
  final List<TapGestureRecognizer> _recognizers = [];

  @override
  void initState() {
    super.initState();
    _prepare();
  }

  @override
  void didUpdateWidget(_Section oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) _prepare();
  }

  void _prepare() {
    _disposeRecognizers();
    _parts = strongsTextParts(widget.text);
    for (final part in _parts) {
      if (part.reference case final reference?) {
        _recognizers.add(
          TapGestureRecognizer()
            ..onTap = () => widget.onReferenceTap(reference),
        );
      }
    }
  }

  void _disposeRecognizers() {
    for (final recognizer in _recognizers) {
      recognizer.dispose();
    }
    _recognizers.clear();
  }

  @override
  void dispose() {
    _disposeRecognizers();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final linkColor = theme.colorScheme.primary;
    final linkStyle = TextStyle(
      color: linkColor,
      fontWeight: FontWeight.w600,
      decoration: TextDecoration.underline,
      decorationColor: linkColor,
    );
    final spans = <InlineSpan>[];
    var links = 0;
    for (final part in _parts) {
      final reference = part.reference;
      if (reference == null) {
        spans.add(TextSpan(text: part.text));
      } else {
        spans.add(
          TextSpan(
            text: strongsReferenceLabel(
              reference,
              widget.lookup?.call(reference),
            ),
            style: linkStyle,
            recognizer: _recognizers[links++],
          ),
        );
      }
    }
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionTitle(widget.title),
          const SizedBox(height: 4),
          Text.rich(
            TextSpan(children: spans),
            style: theme.textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}

/// Named where its text is shown, so it is clear the meaning is not
/// Strong's own. A name, not translated.
const String _stepBibleName = 'STEPBible';

/// The United Bible Societies, as their dictionaries are credited.
const String _ubsName = 'UBS';

/// A section heading, with the source of its text after it when that isn't
/// in the title already ("Meaning · STEPBible").
class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title, {this.source});

  final String title;
  final String? source;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.labelLarge?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
      fontWeight: FontWeight.w700,
    );
    return Text.rich(
      TextSpan(
        text: title,
        children: [
          if (source case final source?)
            TextSpan(
              text: '  ·  $source',
              style: TextStyle(
                fontWeight: FontWeight.w400,
                color: theme.colorScheme.onSurfaceVariant.withValues(
                  alpha: 0.8,
                ),
              ),
            ),
        ],
      ),
      style: style,
    );
  }
}
