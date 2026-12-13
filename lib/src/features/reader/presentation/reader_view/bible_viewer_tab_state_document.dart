part of 'bible_viewer_tab.dart';

extension _BibleTextViewStateDocument on _BibleTextViewState {
  /// Single-chapter document mode, as one list item per paragraph.
  ///
  /// The list builds and lays out only the paragraphs near the screen, the
  /// way verse-list mode does per verse. As one item (the whole chapter in a
  /// Column) every paragraph of a long chapter was built and laid out when it
  /// opened and on every rebuild, such as tapping a verse.
  ///
  /// A paragraph's spans are only created when the list builds its item
  /// (see [_buildDocumentSection]), not for the whole chapter on every
  /// rebuild.
  List<Widget> _buildDocumentReadingItems(BuildContext context) {
    final sections = _buildParagraphSectionsForChapter(widget.chapter);
    return [
      for (final section in sections)
        _buildDocumentSection(
          context,
          widget.book.id,
          widget.chapter.number,
          section,
        ),
      // The bottom padding the chapter's Column had.
      const SizedBox(height: 16),
    ];
  }

  /// Continuous mode: the chapter is one item of the chapter list, so its
  /// paragraphs stay together in a Column.
  Widget _buildDocumentReadingViewForChapter(
    BuildContext context,
    String bookId,
    BibleChapter chapter, {
    int? sectionIndex,
  }) {
    final sections = _buildParagraphSectionsForChapter(chapter);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final section in sections)
            _buildDocumentSection(
              context,
              bookId,
              chapter.number,
              section,
              sectionIndex: sectionIndex,
            ),
        ],
      ),
    );
  }

  /// One paragraph (or poetry) section with its leading blocks.
  ///
  /// Built as its own element, with its own context, so that selecting one
  /// of its verses rebuilds this paragraph alone (see [_SelectedVerses]),
  /// and its spans are only created when the paragraph itself is built.
  Widget _buildDocumentSection(
    BuildContext context,
    String bookId,
    int chapterNumber,
    _ParagraphSection section, {
    int? sectionIndex,
  }) {
    return Builder(
      builder: (context) => _buildDocumentSectionContent(
        context,
        bookId,
        chapterNumber,
        section,
        sectionIndex: sectionIndex,
      ),
    );
  }

  Widget _buildDocumentSectionContent(
    BuildContext context,
    String bookId,
    int chapterNumber,
    _ParagraphSection section, {
    int? sectionIndex,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final block in section.leadingBlocks)
            if (block.text.trim().isNotEmpty)
              _DocumentBlockView(
                block: block,
                fontSize: widget.fontSize,
                lineSpacing: widget.lineSpacing,
              ),
          _isDocumentPoetrySection(section)
              ? _buildDocumentPoetrySection(
                  context,
                  bookId,
                  chapterNumber,
                  section,
                  sectionIndex: sectionIndex,
                )
              : _buildDocumentParagraphSection(
                  context,
                  bookId,
                  chapterNumber,
                  section,
                  sectionIndex: sectionIndex,
                ),
        ],
      ),
    );
  }

  List<_ParagraphSection> _buildParagraphSectionsForChapter(
    BibleChapter chapter,
  ) {
    if (chapter.verses.isEmpty) return const [];

    final paragraphBlocksByVerse = <int, List<BibleDocumentBlock>>{};
    for (final block in chapter.blocks) {
      // Include paragraph/poetry blocks and heading blocks that carry a
      // `beforeVerse` annotation — headings without one are rendered by
      // _visibleChapterSupportBlocks at the chapter top instead.
      final isInlineHeading =
          block.kind == BibleDocumentBlockKind.heading &&
          block.metadata.containsKey('beforeVerse');
      if (block.kind != BibleDocumentBlockKind.paragraph &&
          block.kind != BibleDocumentBlockKind.poetry &&
          !isInlineHeading) {
        continue;
      }
      final beforeVerse = int.tryParse(block.metadata['beforeVerse'] ?? '');
      if (beforeVerse == null) continue;
      paragraphBlocksByVerse
          .putIfAbsent(beforeVerse, () => <BibleDocumentBlock>[])
          .add(block);
    }

    if (paragraphBlocksByVerse.isEmpty) {
      return [
        _ParagraphSection(leadingBlocks: const [], verses: chapter.verses),
      ];
    }

    final sections = <_ParagraphSection>[];
    final firstVerseNumber = chapter.verses.first.number;
    var currentLeadingBlocks = List<BibleDocumentBlock>.from(
      paragraphBlocksByVerse[firstVerseNumber] ?? const [],
    );
    var currentVerses = <BibleVerse>[];

    for (final verse in chapter.verses) {
      final paragraphStartBlocks = paragraphBlocksByVerse[verse.number];
      if (paragraphStartBlocks != null && currentVerses.isNotEmpty) {
        // Start a new rendered paragraph only when the source says the next
        // verse begins a new paragraph. This keeps paragraph mode tied to the
        // imported document structure instead of a UI-only guess.
        sections.add(
          _ParagraphSection(
            leadingBlocks: currentLeadingBlocks,
            verses: currentVerses,
          ),
        );
        currentLeadingBlocks = List<BibleDocumentBlock>.from(
          paragraphStartBlocks,
        );
        currentVerses = <BibleVerse>[];
      }
      currentVerses.add(verse);
    }

    if (currentVerses.isNotEmpty) {
      sections.add(
        _ParagraphSection(
          leadingBlocks: currentLeadingBlocks,
          verses: currentVerses,
        ),
      );
    }

    return sections;
  }

  Widget _buildDocumentParagraphSection(
    BuildContext context,
    String bookId,
    int chapterNumber,
    _ParagraphSection section, {
    int? sectionIndex,
  }) {
    // Each verse's anchor is its own zero-size WidgetSpan placed immediately
    // before that verse's content, so it tracks the verse's real wrapped-line
    // position instead of collapsing every verse in the paragraph to the same
    // point. A GlobalKey inside a WidgetSpan creates a _RenderScaledInlineWidget
    // that gets mutated when ScrollablePositionedList retakes the element during
    // RenderSliverList.performLayout, causing a fatal Flutter assertion — so the
    // key is only attached for the one "armed" continuous section (see
    // _verseKeySuppressed in bible_viewer_tab_state_core.dart), matching the
    // verse-list card anchors in bible_viewer_tab_state_rendering.dart.
    return _ReaderParagraphText.build(
      lookup: _inlineLookup,
      (spans) => TextSpan(
        style: TextStyle(
          fontFamily: _readerFontFamily(context),
          fontSize: widget.fontSize,
          color: Theme.of(context).textTheme.bodyLarge?.color,
          height: 1.7 * widget.lineSpacing,
        ),
        children: [
          const WidgetSpan(
            child: SizedBox(width: 18),
            alignment: PlaceholderAlignment.middle,
          ),
          for (final verse in section.verses) ...[
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: SizedBox(
                key: _verseKeySuppressed(sectionIndex)
                    ? null
                    : _verseKey(bookId, chapterNumber, verse.number),
                width: 0,
                height: 0,
              ),
            ),
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: _buildDocumentInlineVerseSelector(
                context,
                bookId,
                chapterNumber,
                verse,
              ),
            ),
            ..._buildDocumentVerseTextSpans(
              context,
              bookId,
              chapterNumber,
              verse,
              spans: spans,
            ),
            if (_hasSavedAnnotations(
              _annotationsForVerse(bookId, chapterNumber, verse),
            ))
              WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: _buildDocumentNoteButton(
                  context,
                  bookId,
                  chapterNumber,
                  verse,
                  padding: const EdgeInsets.only(left: 6, right: 2),
                ),
              ),
            if (_hasParserNotes(verse))
              WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: _buildDocumentAnnotationButton(
                  context,
                  bookId,
                  chapterNumber,
                  verse,
                  padding: const EdgeInsets.only(left: 6, right: 2),
                ),
              ),
            // The space after a verse carries that verse's highlight, so a
            // highlighted run stays lit up to the next verse number (#43).
            TextSpan(
              text: ' ',
              style: TextStyle(
                backgroundColor: _docVerseRenderState(
                  context,
                  bookId,
                  chapterNumber,
                  verse,
                ).inlineBackground,
              ),
            ),
          ],
          const TextSpan(text: ' '),
        ],
      ),
    );
  }

  Widget _buildDocumentPoetrySection(
    BuildContext context,
    String bookId,
    int chapterNumber,
    _ParagraphSection section, {
    int? sectionIndex,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final verse in section.verses)
          Padding(
            key: _verseKeySuppressed(sectionIndex)
                ? null
                : _verseKey(bookId, chapterNumber, verse.number),
            padding: EdgeInsets.only(
              bottom: _joinsHighlightedRunWithNext(bookId, chapterNumber, verse)
                  ? 0
                  : 8,
            ),
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () => _handleVerseTap(bookId, chapterNumber, verse),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: _ReaderParagraphText.build(
                  lookup: _inlineLookup,
                  (spans) => TextSpan(
                    style: TextStyle(
                      fontFamily: _readerFontFamily(context),
                      fontSize: widget.fontSize,
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                      height: 1.7 * widget.lineSpacing,
                    ),
                    children: [
                      WidgetSpan(
                        alignment: PlaceholderAlignment.middle,
                        child: _buildDocumentInlineVerseSelector(
                          context,
                          bookId,
                          chapterNumber,
                          verse,
                        ),
                      ),
                      ..._buildDocumentVerseTextSpans(
                        context,
                        bookId,
                        chapterNumber,
                        verse,
                        spans: spans,
                      ),
                      if (_hasSavedAnnotations(
                        _annotationsForVerse(bookId, chapterNumber, verse),
                      ))
                        WidgetSpan(
                          alignment: PlaceholderAlignment.middle,
                          child: _buildDocumentNoteButton(
                            context,
                            bookId,
                            chapterNumber,
                            verse,
                            padding: const EdgeInsets.only(left: 6),
                          ),
                        ),
                      if (_hasParserNotes(verse))
                        WidgetSpan(
                          alignment: PlaceholderAlignment.middle,
                          child: _buildDocumentAnnotationButton(
                            context,
                            bookId,
                            chapterNumber,
                            verse,
                            padding: const EdgeInsets.only(left: 6),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  _DocumentVerseRenderState _docVerseRenderState(
    BuildContext context,
    String bookId,
    int chapterNumber,
    BibleVerse verse,
  ) {
    final isSelected = _isSelectedVerse(context, bookId, chapterNumber, verse);
    final inlineBackground = _selectionAwareBackground(
      context,
      isSelected: isSelected,
      baseBackground: _docVerseHighlightColor(
        context,
        bookId,
        chapterNumber,
        verse,
      ),
    );
    return _DocumentVerseRenderState(
      isSelected: isSelected,
      inlineBackground: inlineBackground,
    );
  }

  Widget _buildDocumentInlineVerseSelector(
    BuildContext context,
    String bookId,
    int chapterNumber,
    BibleVerse verse,
  ) {
    final state = _docVerseRenderState(context, bookId, chapterNumber, verse);
    return _InlineVerseSelector(
      verseNumber: verse.number,
      // Matches the verse-list number size (body size - 2).
      fontSize: widget.fontSize - 2,
      fontFamily: _readerFontFamily(context),
      color: _verseNumberColor(context, bookId, chapterNumber, verse),
      isSelected: state.isSelected,
      hasNote: false,
      inlineOnly: true,
      backgroundColor: state.inlineBackground,
      onTap: () => _handleVerseTap(bookId, chapterNumber, verse),
    );
  }

  List<InlineSpan> _buildDocumentVerseTextSpans(
    BuildContext context,
    String bookId,
    int chapterNumber,
    BibleVerse verse, {
    required _ParagraphSpans spans,
  }) {
    final state = _docVerseRenderState(context, bookId, chapterNumber, verse);
    return _buildVerseContentSpans(
      context,
      bookId,
      chapterNumber,
      verse,
      bodyColor: _verseTextColor(context, bookId, chapterNumber, verse),
      isSelectedVerse: state.isSelected,
      backgroundColor: state.inlineBackground,
      applySelectionTint: false,
      recognizer: _verseTapRecognizer(bookId, chapterNumber, verse),
      paragraph: spans,
    );
  }

  /// A verse's inline note button in document text, with its padding
  /// painted in the verse highlight so it does not sit in highlighted
  /// text as an unlit box (#43). The button's own box is transparent over
  /// the container when highlighted, so the translucent highlight colour
  /// is only applied once.
  Widget _buildDocumentNoteButton(
    BuildContext context,
    String bookId,
    int chapterNumber,
    BibleVerse verse, {
    required EdgeInsets padding,
  }) {
    final background = _docVerseRenderState(
      context,
      bookId,
      chapterNumber,
      verse,
    ).inlineBackground;
    return Container(
      padding: padding,
      color: background,
      child: _VerseNoteButton(
        compact: true,
        backgroundColor: background == null ? null : Colors.transparent,
        onPressed: () => _showPersonalNotesSheet(
          context,
          bookId: bookId,
          chapterNumber: chapterNumber,
          verse: verse,
          verseAnnotations: _annotationsForVerse(bookId, chapterNumber, verse),
        ),
      ),
    );
  }

  /// A verse's inline footnote button. See [_buildDocumentNoteButton].
  Widget _buildDocumentAnnotationButton(
    BuildContext context,
    String bookId,
    int chapterNumber,
    BibleVerse verse, {
    required EdgeInsets padding,
  }) {
    final background = _docVerseRenderState(
      context,
      bookId,
      chapterNumber,
      verse,
    ).inlineBackground;
    return Container(
      padding: padding,
      color: background,
      child: _VerseAnnotationButton(
        compact: true,
        backgroundColor: background == null ? null : Colors.transparent,
        onPressed: () => _showVerseDetailsSheet(context, chapterNumber, verse),
      ),
    );
  }

  bool _isDocumentPoetrySection(_ParagraphSection section) {
    if (section.leadingBlocks.any(
      (block) => block.kind == BibleDocumentBlockKind.poetry,
    )) {
      return true;
    }

    for (final verse in section.verses) {
      for (final span in verse.spans) {
        if (span.kind == BibleVerseSpanKind.poetry ||
            span.kind == BibleVerseSpanKind.quote ||
            span.metadata.containsKey('quoteLevel')) {
          return true;
        }
      }
    }

    return false;
  }
}

class _DocumentVerseRenderState {
  const _DocumentVerseRenderState({
    required this.isSelected,
    required this.inlineBackground,
  });

  final bool isSelected;
  final Color? inlineBackground;
}
