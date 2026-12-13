part of 'bible_viewer_tab.dart';

extension _BibleTextViewStateRendering on _BibleTextViewState {
  void _queueVisibleChapterSync(BuildContext context) {
    if (_visibleSyncQueued) return;
    _visibleSyncQueued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Continuous mode can emit many scroll updates per frame. Coalescing the
      // visible-chapter scan keeps the floating reference bar responsive
      // without repeatedly traversing the whole set of mounted sections.
      _visibleSyncQueued = false;
      if (!mounted) return;
      _syncVisibleChapterFromViewport(context);
    });
  }

  Widget _buildSingleChapterView(BuildContext context) {
    final contentWidgets = <Widget>[
      _buildChapterHeader(context),
      ..._buildBookIntroductionBlocks(
        context,
        showForCurrentSection: widget.chapter.number == 1,
        isFrontMatterPage: isFrontMatterChapter(widget.chapter.number),
      ),
      ..._buildChapterBlocks(context),
      if (widget.layoutMode == ReaderLayoutMode.verseList)
        ..._buildVerseListWithInlineHeadings(context, widget.chapter)
      else
        ..._buildDocumentReadingItems(context),
      const TranslationRightsFooter(),
    ];

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        widget.onScrollNotification(notification);
        return false;
      },
      // Only this padding depends on the selection (room for the tray). The
      // list goes through as the Consumer's child, so a tap doesn't rebuild
      // it; the verses tapped rebuild themselves (see _SelectedVerses).
      child: Consumer(
        builder: (context, ref, list) => Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            // Keep the last verses and chapter blocks clear of the floating
            // bottom reference bar on every layout size, not only on phones.
            bottom: _bottomOverlayPadding(ref),
          ),
          child: list,
        ),
        child: ListView.builder(
          controller: _scrollController,
          // Keeps the end of the chapter in view while the app bar and tab
          // bar collapse/return around it (see ReaderScrollPhysics).
          physics: const ReaderScrollPhysics(),
          // When jumping to a verse (search result, picker, note), build the
          // whole chapter so Scrollable.ensureVisible can reach a verse a lazy
          // list hasn't built yet. Otherwise stay lazy: building all of
          // Psalm 119 up front made it open ~4x slower than a short chapter.
          cacheExtent: _verseFocusRequested ? 1e6 : null,
          itemCount: contentWidgets.length,
          itemBuilder: (context, index) => contentWidgets[index],
        ),
      ),
    );
  }

  Widget _buildChapterHeader(BuildContext context) {
    return _buildCenteredChapterHeader(
      context,
      bookName: preferredBookName(widget.book),
      chapterNumber: widget.reference.chapter,
    );
  }

  List<Widget> _buildBookIntroductionBlocks(
    BuildContext context, {
    required bool showForCurrentSection,
    bool isFrontMatterPage = false,
  }) {
    return _buildBookIntroductionBlocksForBook(
      context,
      widget.book,
      showForCurrentSection: showForCurrentSection,
      isFrontMatterPage: isFrontMatterPage,
    );
  }

  List<Widget> _buildBookIntroductionBlocksForBook(
    BuildContext context,
    BibleBook book, {
    required bool showForCurrentSection,
    bool isFrontMatterPage = false,
  }) {
    final visibleBlocks = book.introductionBlocks
        .where((block) => block.text.trim().isNotEmpty)
        .toList();
    if (visibleBlocks.isEmpty) return const [];

    // A front-matter book (preface, glossary — #87) has no chapters: this
    // text *is* the page, so show it even with book introductions turned off,
    // in source order and without the "Introduction" label.
    if (isFrontMatterPage) {
      return [
        _DocumentBlockSection(
          blocks: visibleBlocks,
          fontSize: widget.fontSize,
          lineSpacing: widget.lineSpacing,
        ),
      ];
    }

    if (!widget.showBookIntroductions || !showForCurrentSection) {
      return const [];
    }

    // Book introductions are only shown at the start of the book to avoid
    // repeating long front-matter blocks on every chapter view.
    return [
      _DocumentBlockSection(
        eyebrow: AppLocalizations.of(context)!.introductionLabel,
        blocks: visibleBlocks,
        fontSize: widget.fontSize,
        lineSpacing: widget.lineSpacing,
      ),
    ];
  }

  List<Widget> _buildChapterBlocks(BuildContext context) {
    return _buildChapterBlocksFor(context, widget.chapter);
  }

  Widget _buildVerse(BuildContext context, BibleVerse verse) {
    return _buildVerseCard(
      context,
      bookId: widget.book.id,
      chapterNumber: widget.chapter.number,
      verse: verse,
    );
  }

  Widget _buildContinuousReadingView(BuildContext context) {
    // Continuous mode reuses the same chapter-section widget shape for every
    // chapter so the reader can switch between verse-list and document layouts
    // without maintaining two separate "whole Bible" rendering trees.
    //
    // _scrollableListKey is a UniqueKey() on large jumps, which forces SPL to
    // rebuild at initialScrollIndex instead of animating from the old position.
    // This avoids the position estimation error that compounds over hundreds of
    // unhydrated placeholder sections.
    // End the list above the floating reference bar instead of letting text
    // scroll underneath it (same as the non-continuous view). Nothing is drawn
    // behind the bar, so there is no see-through strip or seam, and a gap
    // separates the bar from the text.
    //
    // Only the bar's constant height shrinks the viewport. The selection
    // tray's extra space goes in the list's own padding (scroll extent), so
    // selecting a verse never resizes the viewport — resizing it relayouts
    // both of ScrollablePositionedList's internal viewports and can trigger
    // "RenderViewport exceeded its maximum number of layout cycles".
    //
    // Each chapter is rebuilt only when this view rebuilds (or the section at
    // its index changes), not whenever the list rebuilds itself: see
    // _ReuseUntilChanged.
    final buildToken = Object();
    final listKey = _scrollableListKey;
    final initialIndex = _scrollableListInitialIndex;
    final itemCount = _continuousSections.length;
    Widget buildItem(BuildContext context, int index) {
      final section = _continuousSections[index];
      return _ReuseUntilChanged(
        token: (buildToken, index, section),
        builder: (context) => _buildContinuousItem(context, index, section),
      );
    }

    return Padding(
      padding: EdgeInsets.only(bottom: widget.barOverlayPadding),
      // The selection changes only the list's bottom padding (room for the
      // tray), so a tap rebuilds the list here without rebuilding this view.
      child: Consumer(
        builder: (context, ref, _) => ScrollablePositionedList.builder(
          key: listKey,
          initialScrollIndex: initialIndex,
          initialAlignment: 0.02,
          itemScrollController: _continuousItemScrollController,
          itemPositionsListener: _continuousItemPositionsListener,
          physics: const ReaderScrollPhysics(),
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: _bottomOverlayPadding(ref) - widget.barOverlayPadding,
          ),
          itemCount: itemCount,
          itemBuilder: buildItem,
        ),
      ),
    );
  }

  /// One chapter of the continuous list.
  Widget _buildContinuousItem(
    BuildContext context,
    int index,
    ContinuousChapterSection section,
  ) {
    final chapterFuture = _continuousChapterFuture(section);
    return Padding(
      // No GlobalKey on the item root. ScrollablePositionedList builds
      // the anchor item in two internal viewports simultaneously during
      // scroll positioning; a GlobalKey here would be claimed by both
      // trees at once, causing "Multiple widgets used the same GlobalKey"
      // and the render-tree corruption cascade that follows.
      // Chapter scroll-to is handled via _continuousItemScrollController
      // which uses the item index, not a key context.
      padding: const EdgeInsets.only(bottom: 28),
      child: FutureBuilder<BibleChapter?>(
        future: chapterFuture,
        initialData: _hydratedContinuousChapter(
          section.book.id,
          section.chapter.number,
        ),
        builder: (context, snapshot) {
          final hydratedChapter = snapshot.data;
          final chapter = hydratedChapter ?? section.chapter;
          final hasVerses = chapter.verses.isNotEmpty;
          return _ChapterSectionView(
            book: section.book,
            chapter: chapter,
            reference: widget.reference,
            fontSize: widget.fontSize,
            layoutMode: widget.layoutMode,
            buildChapterBlocks: (chapter) =>
                _buildChapterBlocksFor(context, chapter),
            buildVerse: (verse) => _buildVerseForChapter(
              context,
              section.book.id,
              section.chapter.number,
              verse,
              sectionIndex: index,
            ),
            buildDocumentView: () => _buildDocumentReadingViewForChapter(
              context,
              section.book.id,
              chapter,
              sectionIndex: index,
            ),
            buildInlineHeading: (block) =>
                _buildInlineSectionHeading(context, block),
            introBuilder:
                section.chapter.number == 1 ||
                    isFrontMatterChapter(section.chapter.number)
                ? () => Column(
                    children: _buildBookIntroductionBlocksForBook(
                      context,
                      section.book,
                      showForCurrentSection: true,
                      isFrontMatterPage: isFrontMatterChapter(
                        section.chapter.number,
                      ),
                    ),
                  )
                : null,
            headerBuilder: () => _buildChapterHeaderForChapter(
              context,
              section.book,
              section.chapter.number,
            ),
            // A front-matter page never has verses; don't shimmer forever.
            fallbackBody:
                !hasVerses && !isFrontMatterChapter(section.chapter.number)
                ? _buildContinuousChapterPlaceholder(context)
                : null,
            footer: hasVerses ? const TranslationRightsFooter() : null,
          );
        },
      ),
    );
  }

  Widget _buildChapterHeaderForChapter(
    BuildContext context,
    BibleBook book,
    int chapterNumber,
  ) {
    return _buildCenteredChapterHeader(
      context,
      bookName: preferredBookName(book),
      chapterNumber: chapterNumber,
    );
  }

  Widget _buildCenteredChapterHeader(
    BuildContext context, {
    required String bookName,
    required int chapterNumber,
  }) {
    return SizedBox(
      width: double.infinity,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 16.0),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                bookName,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontSize: widget.fontSize,
                  color: Theme.of(context).colorScheme.secondary,
                  letterSpacing: 0.6,
                ),
                textAlign: TextAlign.center,
              ),
              if (!isFrontMatterChapter(chapterNumber)) ...[
                const SizedBox(height: 4),
                Text(
                  '$chapterNumber',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontSize: widget.fontSize + 4,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _syncVisibleChapterFromViewport(BuildContext context) {
    if (!widget.continuousScrolling || !mounted) return;

    final positions = _continuousItemPositionsListener.itemPositions.value;
    if (positions.isEmpty) return;

    final visibleItems = positions
        .where(
          (position) =>
              position.itemLeadingEdge < 1 && position.itemTrailingEdge > 0,
        )
        .toList(growable: false);
    if (visibleItems.isEmpty) return;
    _prefetchAheadOfScroll(visibleItems);

    visibleItems.sort((a, b) {
      final aDistance = (a.itemLeadingEdge - 0.08).abs();
      final bDistance = (b.itemLeadingEdge - 0.08).abs();
      return aDistance.compareTo(bDistance);
    });

    final targetPosition = visibleItems.first;
    final sectionIndex = targetPosition.index;
    if (sectionIndex < 0 || sectionIndex >= _continuousSections.length) return;
    // Runs every frame while scrolling; reporting is only needed when a
    // different chapter comes into view.
    if (sectionIndex == _lastSyncedSectionIndex) return;
    _lastSyncedSectionIndex = sectionIndex;

    final visibleReference = BibleReference(
      bookId: _continuousSections[sectionIndex].book.id,
      chapter: _continuousSections[sectionIndex].chapter.number,
    );
    if (visibleReference == _displayReference) return;

    widget.onVisibleReferenceChanged(visibleReference);
  }

  /// Starts loading the chapters about to scroll into view, beyond the edge
  /// of the screen the user is moving towards. Chapters behind were just read
  /// and are still cached; centring the window on the top chapter (as before)
  /// spent half of it on those and left the ones coming up from the bottom
  /// to load only as they appeared, so scrolling down showed placeholders
  /// while scrolling back up was instant.
  void _prefetchAheadOfScroll(List<ItemPosition> visibleItems) {
    var first = visibleItems.first.index;
    var last = first;
    for (final item in visibleItems) {
      if (item.index < first) first = item.index;
      if (item.index > last) last = item.index;
    }
    final previous = _lastVisibleRange;
    if (previous == (first, last)) return;
    _lastVisibleRange = (first, last);

    const ahead = 4;
    // No previous range (just opened or jumped): load both ways.
    if (previous == null || last > previous.$2) {
      _continuousController.prefetchRange(last + 1, last + ahead);
    }
    if (previous == null || first < previous.$1) {
      _continuousController.prefetchRange(first - ahead, first - 1);
    }
  }

  List<Widget> _buildChapterBlocksFor(
    BuildContext context,
    BibleChapter chapter,
  ) {
    final visibleBlocks = _visibleChapterSupportBlocks(chapter);
    if (visibleBlocks.isEmpty) return const [];

    final headings = visibleBlocks
        .where((block) => block.kind == BibleDocumentBlockKind.heading)
        .toList();
    final tableRows = visibleBlocks
        .where(
          (block) =>
              block.kind == BibleDocumentBlockKind.table ||
              block.kind == BibleDocumentBlockKind.tableRow,
        )
        .toList();
    final supportingBlocks = visibleBlocks
        .where(
          (block) =>
              block.kind != BibleDocumentBlockKind.heading &&
              block.kind != BibleDocumentBlockKind.table &&
              block.kind != BibleDocumentBlockKind.tableRow,
        )
        .toList();

    return [
      for (final block in headings)
        _DocumentBlockView(
          block: block,
          fontSize: widget.fontSize,
          lineSpacing: widget.lineSpacing,
          isEmphasized: true,
        ),
      if (tableRows.isNotEmpty)
        _TableBlockSection(
          rows: tableRows,
          fontSize: widget.fontSize,
          lineSpacing: widget.lineSpacing,
        ),
      if (supportingBlocks.isNotEmpty)
        _DocumentBlockSection(
          blocks: supportingBlocks,
          fontSize: widget.fontSize,
          lineSpacing: widget.lineSpacing,
        ),
    ];
  }

  Widget _buildVerseForChapter(
    BuildContext context,
    String bookId,
    int chapterNumber,
    BibleVerse verse, {
    int? sectionIndex,
  }) {
    return _buildVerseCard(
      context,
      bookId: bookId,
      chapterNumber: chapterNumber,
      verse: verse,
      sectionIndex: sectionIndex,
    );
  }

  List<BibleDocumentBlock> _visibleChapterSupportBlocks(BibleChapter chapter) {
    // Paragraph/poetry blocks are rendered by document-mode section builders.
    // Heading blocks with `beforeVerse` are also rendered inline by those
    // section builders — exclude them here to avoid double-rendering.
    // Only chapter-top headings (no `beforeVerse`) stay here.
    //
    // Document mode also renders anchored poetry blocks inline (e.g. Psalm
    // titles from USFX `<d>`), so drop those too. Verse-list mode has no
    // inline poetry pass, so it keeps them here.
    final isDocumentMode = widget.layoutMode == ReaderLayoutMode.document;
    return chapter.blocks
        .where(
          (block) =>
              block.kind != BibleDocumentBlockKind.paragraph &&
              block.text.trim().isNotEmpty &&
              !(block.kind == BibleDocumentBlockKind.heading &&
                  block.metadata.containsKey('beforeVerse')) &&
              !(isDocumentMode &&
                  block.kind == BibleDocumentBlockKind.poetry &&
                  block.metadata.containsKey('beforeVerse')),
        )
        .toList();
  }

  /// One verse in verse-list mode.
  ///
  /// Built as its own element, with its own context, so that selecting the
  /// verse rebuilds this card alone (see [_SelectedVerses]), and the card is
  /// only created when the list builds it.
  Widget _buildVerseCard(
    BuildContext context, {
    required String bookId,
    required int chapterNumber,
    required BibleVerse verse,
    int? sectionIndex,
  }) {
    return Builder(
      builder: (context) => _buildVerseCardContent(
        context,
        bookId: bookId,
        chapterNumber: chapterNumber,
        verse: verse,
        sectionIndex: sectionIndex,
      ),
    );
  }

  Widget _buildVerseCardContent(
    BuildContext context, {
    required String bookId,
    required int chapterNumber,
    required BibleVerse verse,
    int? sectionIndex,
  }) {
    // Single-chapter and continuous verse-list modes now share the exact same
    // verse-card rendering so annotation buttons, selection styling, and
    // highlight treatment stay consistent across both layouts.
    final verseKey = _verseKey(bookId, chapterNumber, verse.number);
    final hasAnnotations = _hasParserNotes(verse);
    final bodyColor = _verseTextColor(context, bookId, chapterNumber, verse);
    final numberColor = _verseNumberColor(
      context,
      bookId,
      chapterNumber,
      verse,
    );
    final verseAnnotations = _annotationsForVerse(bookId, chapterNumber, verse);
    final hasSavedAnnotations = _hasSavedAnnotations(verseAnnotations);
    final highlightColor = _highlightColorForVerse(context, verseAnnotations);
    final isSelected = _isSelectedVerse(context, bookId, chapterNumber, verse);
    final containerColor = _selectionAwareBackground(
      context,
      isSelected: isSelected,
      baseBackground: highlightColor,
    );

    return Padding(
      // See _verseKeySuppressed: in continuous mode, only the one "armed"
      // chapter section may carry real verse GlobalKeys — everywhere else
      // (and this section mid-reposition) must stay keyless to avoid SPL's
      // "Multiple widgets used the same GlobalKey" dual-viewport crash.
      key: _verseKeySuppressed(sectionIndex) ? null : verseKey,
      padding: const EdgeInsets.only(bottom: 8.0),
      child: InkWell(
        onTap: () => _handleVerseTap(bookId, chapterNumber, verse),
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            color: containerColor,
            borderRadius: BorderRadius.circular(14),
            border: isSelected
                ? Border(
                    bottom: BorderSide(
                      color: Theme.of(context).colorScheme.secondary,
                      width: 2.5,
                    ),
                  )
                : null,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                // Taps select the verse through the card's InkWell; the
                // paragraph handles long press / right-click on Strong's words.
                child: _ReaderParagraphText.build(
                  lookup: _inlineLookup,
                  (spans) => TextSpan(
                    style: TextStyle(
                      fontFamily: _readerFontFamily(context),
                      fontSize: widget.fontSize,
                      color: bodyColor,
                      height: 1.5 * widget.lineSpacing,
                    ),
                    children: [
                      TextSpan(
                        text: '${verse.number} ',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: numberColor,
                          fontSize: widget.fontSize - 2,
                        ),
                      ),
                      ..._buildVerseContentSpans(
                        context,
                        bookId,
                        chapterNumber,
                        verse,
                        bodyColor: bodyColor,
                        isSelectedVerse: isSelected,
                        // Verse-list mode should use the card highlight only.
                        // Document mode owns the inline text highlighting style.
                        backgroundColor: null,
                        applySelectionTint: false,
                        paragraph: spans,
                      ),
                    ],
                  ),
                ),
              ),
              if (hasSavedAnnotations)
                Padding(
                  padding: const EdgeInsets.only(left: 8, top: 2),
                  child: _VerseNoteButton(
                    onPressed: () => _showPersonalNotesSheet(
                      context,
                      bookId: bookId,
                      chapterNumber: chapterNumber,
                      verse: verse,
                      verseAnnotations: verseAnnotations,
                    ),
                  ),
                ),
              if (hasAnnotations) ...[
                const SizedBox(width: 10),
                _VerseAnnotationButton(
                  onPressed: () =>
                      _showVerseDetailsSheet(context, chapterNumber, verse),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildVerseListWithInlineHeadings(
    BuildContext context,
    BibleChapter chapter,
  ) {
    return _interleaveVerseListWithHeadings(
      chapter: chapter,
      buildVerse: (verse) => _buildVerse(context, verse),
      buildInlineHeading: (block) => _buildInlineSectionHeading(context, block),
    );
  }

  Widget _buildInlineSectionHeading(
    BuildContext context,
    BibleDocumentBlock block,
  ) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 4),
      child: _DocumentBlockView(
        block: block,
        fontSize: widget.fontSize,
        lineSpacing: widget.lineSpacing,
        isEmphasized: true,
      ),
    );
  }

  Widget _buildContinuousChapterPlaceholder(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    // Height is scaled to the current font size and line spacing so that unhydrated chapter
    // slots approximate their real rendered size. The previous fixed ~72 px
    // placeholder was 20–40× smaller than actual chapters, which caused
    // ScrollablePositionedList to accumulate position errors of 100 000+ px
    // across unhydrated sections — large enough to trigger the RenderViewport
    // layout-cycle overflow when scrolling or dragging the scrollbar.
    // At the default font size of 18, this gives ~1350 px (≈ an average chapter).
    // Clamping prevents extremes from making short books feel padded or
    // long chapters from pushing the scroll range into the millions.
    final estimatedHeight = (widget.fontSize * widget.lineSpacing * 75).clamp(
      600.0,
      4000.0,
    );
    return SizedBox(
      height: estimatedHeight,
      child: Padding(
        padding: const EdgeInsets.only(top: 8, bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var index = 0; index < 3; index++)
              Container(
                height: 14,
                width: index == 2 ? 180 : double.infinity,
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
