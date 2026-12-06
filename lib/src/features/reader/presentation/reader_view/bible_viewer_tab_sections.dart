part of 'bible_viewer_tab.dart';

/// A verse, as the aspect verse widgets depend on in [_SelectedVerses].
typedef _VerseKey = (String bookId, int chapter, int verse);

/// The selected verses, for the verse widgets below it.
///
/// Each verse card and document paragraph depends on its own verses only
/// (through [_BibleTextViewState._isSelectedVerse]), so selecting a verse
/// rebuilds the card or paragraph tapped and nothing else. The reader used
/// to watch the selection itself, which rebuilt every built verse on each
/// tap: whole chapters in continuous mode.
class _SelectedVerses extends InheritedModel<_VerseKey> {
  _SelectedVerses({
    required List<BibleReference> selected,
    required super.child,
  }) : _selected = {
         for (final reference in selected)
           if (reference.verse case final verse?)
             (reference.bookId, reference.chapter, verse),
       };

  final Set<_VerseKey> _selected;

  /// Whether [verse] is selected. [context] is rebuilt when that changes,
  /// and not for changes to other verses.
  static bool isSelected(BuildContext context, _VerseKey verse) {
    final scope = InheritedModel.inheritFrom<_SelectedVerses>(
      context,
      aspect: verse,
    );
    assert(scope != null, 'No _SelectedVersesScope above verse $verse.');
    return scope?._selected.contains(verse) ?? false;
  }

  @override
  bool updateShouldNotify(_SelectedVerses oldWidget) =>
      !setEquals(oldWidget._selected, _selected);

  @override
  bool updateShouldNotifyDependent(
    _SelectedVerses oldWidget,
    Set<_VerseKey> dependencies,
  ) => dependencies.any(
    (verse) => oldWidget._selected.contains(verse) != _selected.contains(verse),
  );
}

/// Provides [_SelectedVerses] from [selectedVersesProvider]. [child] is
/// built by the reader and passed through, so a selection change rebuilds
/// this and the verses whose selection changed, not the reader.
class _SelectedVersesScope extends ConsumerWidget {
  const _SelectedVersesScope({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) => _SelectedVerses(
    selected: ref.watch(selectedVersesProvider),
    child: child,
  );
}

class _ParagraphSection {
  const _ParagraphSection({required this.leadingBlocks, required this.verses});

  final List<BibleDocumentBlock> leadingBlocks;
  final List<BibleVerse> verses;
}

/// Interleaves inline section headings between the verse widgets they precede.
///
/// Scans [chapter.blocks] for heading blocks that carry a `beforeVerse` key,
/// then inserts the result of [buildInlineHeading] immediately before the
/// matching verse widget. Verses with no preceding heading are passed directly
/// to [buildVerse] with no wrapping.
List<Widget> _interleaveVerseListWithHeadings({
  required BibleChapter chapter,
  required Widget Function(BibleVerse) buildVerse,
  required Widget Function(BibleDocumentBlock) buildInlineHeading,
}) {
  final headingsByVerse = <int, List<BibleDocumentBlock>>{};
  for (final block in chapter.blocks) {
    if (block.kind != BibleDocumentBlockKind.heading) continue;
    final beforeVerse = int.tryParse(block.metadata['beforeVerse'] ?? '');
    if (beforeVerse == null) continue;
    headingsByVerse
        .putIfAbsent(beforeVerse, () => <BibleDocumentBlock>[])
        .add(block);
  }

  if (headingsByVerse.isEmpty) {
    return chapter.verses.map(buildVerse).toList();
  }

  final widgets = <Widget>[];
  for (final verse in chapter.verses) {
    final headings = headingsByVerse[verse.number];
    if (headings != null) {
      for (final heading in headings) {
        widgets.add(buildInlineHeading(heading));
      }
    }
    widgets.add(buildVerse(verse));
  }
  return widgets;
}

/// Builds [builder] once per [token]. Rebuilt with an equal token, it returns
/// the child it built before, and Flutter skips rebuilding an identical child.
///
/// For the continuous reader's chapters. ScrollablePositionedList builds
/// inside a LayoutBuilder, so it rebuilds every item whenever its height
/// changes: every frame of the app bar and tab bar collapsing or returning.
/// That rebuilt every chapter the list had built (10-20 ms a frame in a
/// debug build) though nothing in them had changed.
class _ReuseUntilChanged extends StatefulWidget {
  const _ReuseUntilChanged({required this.token, required this.builder});

  /// Equal tokens mean [builder] would build the same thing again.
  final Object token;
  final WidgetBuilder builder;

  @override
  State<_ReuseUntilChanged> createState() => _ReuseUntilChangedState();
}

class _ReuseUntilChangedState extends State<_ReuseUntilChanged> {
  Widget? _child;

  @override
  void didUpdateWidget(_ReuseUntilChanged oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.token != oldWidget.token) _child = null;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Something the builder looked up through this context changed.
    _child = null;
  }

  @override
  Widget build(BuildContext context) => _child ??= widget.builder(context);
}

class _ChapterSectionView extends StatelessWidget {
  const _ChapterSectionView({
    required this.book,
    required this.chapter,
    required this.reference,
    required this.fontSize,
    required this.layoutMode,
    required this.buildChapterBlocks,
    required this.buildVerse,
    required this.buildDocumentView,
    this.introBuilder,
    this.headerBuilder,
    this.buildInlineHeading,
    this.fallbackBody,
    this.footer,
  });

  final BibleBook book;
  final BibleChapter chapter;
  final BibleReference reference;
  final double fontSize;
  final ReaderLayoutMode layoutMode;
  final List<Widget> Function(BibleChapter chapter) buildChapterBlocks;
  final Widget Function(BibleVerse verse) buildVerse;
  final Widget Function() buildDocumentView;
  final Widget Function()? introBuilder;
  final Widget Function()? headerBuilder;
  final Widget? fallbackBody;

  /// Shown after the chapter's text (copyright line, #18).
  final Widget? footer;

  /// Called for each heading block that precedes a specific verse in
  /// verse-list mode. If null, inline headings are not rendered.
  final Widget Function(BibleDocumentBlock block)? buildInlineHeading;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (headerBuilder != null) headerBuilder!(),
        if (introBuilder != null) introBuilder!(),
        ...buildChapterBlocks(chapter),
        if (fallbackBody != null)
          fallbackBody!
        else if (layoutMode == ReaderLayoutMode.verseList)
          ..._verseList()
        else
          buildDocumentView(),
        ?footer,
      ],
    );
  }

  List<Widget> _verseList() {
    final headingBuilder = buildInlineHeading;
    if (headingBuilder == null) {
      return chapter.verses.map(buildVerse).toList();
    }
    return _interleaveVerseListWithHeadings(
      chapter: chapter,
      buildVerse: buildVerse,
      buildInlineHeading: headingBuilder,
    );
  }
}
