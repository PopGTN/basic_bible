part of 'bible_viewer_tab.dart';

extension _BibleTextViewStateCore on _BibleTextViewState {
  void _exitSelectionMode() {
    _selectionAnchorReference = null;
    ref.read(selectedVersesProvider.notifier).clear();
    ref.read(highlightPaletteExpandedProvider.notifier).state = false;
  }

  void _rebuildContinuousSections() {
    _lastSyncedSectionIndex = null;
    _lastVisibleRange = null;
    _continuousController.rebuildSections(widget.books);
  }

  void _scheduleVerseFocus() {
    if (!_verseFocusRequested) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_verseFocusRequested) return;
      final verseNumber = widget.reference.verse;
      if (verseNumber == null) return;
      final targetContext = _verseKey(
        widget.reference.bookId,
        widget.reference.chapter,
        verseNumber,
      ).currentContext;
      if (targetContext != null) {
        Scrollable.ensureVisible(
          targetContext,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeInOut,
          alignment: 0.18,
        );
      }
    });
  }

  void _scheduleChapterFocus() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !widget.continuousScrolling) return;
      if (_armedVerseSectionIndex != null) {
        // Disarm before repositioning: SPL briefly renders the scroll target
        // in two internal viewports while resolving scrollTo/initialScrollIndex,
        // and a GlobalKey present in both trees at once crashes with "Multiple
        // widgets used the same GlobalKey". Clear it and let that frame settle
        // before continuing.
        _setArmedVerseSectionIndex(null);
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => _performChapterFocus(),
        );
        return;
      }
      _performChapterFocus();
    });
  }

  void _performChapterFocus() {
    if (!mounted || !widget.continuousScrolling) return;
    final targetIndex = _continuousSectionIndexFor(widget.reference);
    if (targetIndex == null) return;

    // Determine how far the jump is from the current visible position.
    // ScrollablePositionedList estimates scroll offsets for unhydrated items
    // using placeholder heights. Over large distances (hundreds of chapters)
    // that estimation error compounds and scrollTo() can land far off target.
    // For jumps > 20 chapters we reset the SPL widget with a new key and
    // initialScrollIndex so it renders at the exact target position immediately.
    // _hydratedContinuousChapters is preserved — already-loaded chapters
    // stay in cache.
    final positions = _continuousItemPositionsListener.itemPositions.value;
    final currentIndex = positions.isEmpty
        ? _scrollableListInitialIndex
        : positions
              .reduce(
                (current, candidate) =>
                    current.itemLeadingEdge <= candidate.itemLeadingEdge
                    ? current
                    : candidate,
              )
              .index;
    final jumpDistance = (targetIndex - currentIndex).abs();

    if (jumpDistance > 20) {
      // Reset: rebuild the SPL widget at the target chapter.
      _resetScrollableListAt(targetIndex);
      // Prefetch again from the new center so surrounding chapters load.
      _prefetchContinuousChapterWindow(widget.reference, radius: 5);
      // The key reset repositions the list immediately but fires no
      // ScrollUpdateNotification, so _syncVisibleChapterFromViewport won't
      // update the chapter bar until the user scrolls. Notify directly.
      final targetSection = _continuousSections[targetIndex];
      widget.onVisibleReferenceChanged(
        BibleReference(
          bookId: targetSection.book.id,
          chapter: targetSection.chapter.number,
        ),
      );
      _armVerseSectionAfterSettle(targetIndex);
    } else if (_continuousItemScrollController.isAttached) {
      // Short hop: animated scroll is accurate enough. Suppress the bar
      // auto-hide while the animation runs — this is navigation, not the
      // user scrolling away.
      _suppressChromeScrollEvents = true;
      _continuousItemScrollController
          .scrollTo(
            index: targetIndex,
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeInOut,
            alignment: 0.02,
          )
          .whenComplete(() {
            _suppressChromeScrollEvents = false;
            _armVerseSectionAfterSettle(targetIndex);
          });
    }
  }

  /// Enables real verse GlobalKeys for [targetIndex]'s chapter, then retries
  /// the verse-level scroll now that the anchor exists. Deferred one more
  /// frame past the scrollTo/reset completion so SPL's positioning pass is
  /// fully done before a GlobalKey is attached — see [_armedVerseSectionIndex].
  void _armVerseSectionAfterSettle(int targetIndex) {
    if (widget.reference.verse == null || !_verseFocusRequested) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _setArmedVerseSectionIndex(targetIndex);
      _scheduleVerseFocus();
    });
  }

  /// Whether [sectionIndex]'s verse anchors must omit their GlobalKey this
  /// build. Only the one armed continuous section may carry real keys — see
  /// [_armedVerseSectionIndex] for why the rest (and the armed one, mid-reposition)
  /// stay keyless.
  bool _verseKeySuppressed(int? sectionIndex) =>
      widget.continuousScrolling && sectionIndex != _armedVerseSectionIndex;

  int? _continuousSectionIndexFor(BibleReference reference) =>
      _continuousController.sectionIndexFor(reference);

  BibleChapter? _hydratedContinuousChapter(String bookId, int chapterNumber) =>
      _continuousController.hydratedChapter(bookId, chapterNumber);

  Future<BibleChapter?> _continuousChapterFuture(
    ContinuousChapterSection section,
  ) => _continuousController.chapterFuture(section);

  void _prefetchContinuousChapterWindow(
    BibleReference reference, {
    int radius = 2,
  }) {
    if (!widget.continuousScrolling) return;
    _continuousController.prefetchWindow(reference, radius: radius);
  }

  bool get _hasActiveVerseFocus =>
      _showSelectedVerseFocus && widget.reference.verse != null;

  void _resetVerseTapRecognizers() {
    for (final recognizer in _verseTapRecognizers.values) {
      recognizer.dispose();
    }
    _verseTapRecognizers.clear();
  }

  GlobalKey _verseKey(String bookId, int chapterNumber, int verseNumber) {
    final key = '$bookId:$chapterNumber:$verseNumber';
    return _verseKeys.putIfAbsent(key, GlobalKey.new);
  }

  TapGestureRecognizer _verseTapRecognizer(
    String bookId,
    int chapterNumber,
    BibleVerse verse,
  ) {
    final key = '$bookId:$chapterNumber:${verse.number}';
    final recognizer = _verseTapRecognizers.putIfAbsent(
      key,
      TapGestureRecognizer.new,
    );
    // RichText spans cannot use the simpler InkWell path. We cache recognizers
    // per verse key so document-mode taps do not recreate gesture recognizers
    // on every build.
    recognizer.onTap = () => _handleVerseTap(bookId, chapterNumber, verse);
    return recognizer;
  }

  bool _isFocusedVerse(String bookId, int chapterNumber, BibleVerse verse) =>
      _hasActiveVerseFocus &&
      _isInVerseFocus(bookId, chapterNumber, verse.number);

  /// Whether the verse is one the navigation asked to emphasise: every verse
  /// of [_verseFocus] (a passage or shared selection), else the target verse.
  bool _isInVerseFocus(String bookId, int chapterNumber, int verseNumber) {
    final focus = _verseFocus;
    if (focus != null) {
      return focus.contains(bookId, chapterNumber, verseNumber);
    }
    return widget.reference.bookId == bookId &&
        widget.reference.chapter == chapterNumber &&
        widget.reference.verse == verseNumber;
  }

  BibleReference _verseReference(
    String bookId,
    int chapterNumber,
    BibleVerse verse,
  ) {
    return BibleReference(
      bookId: bookId,
      chapter: chapterNumber,
      verse: verse.number,
    );
  }

  /// Whether [verse] is selected.
  ///
  /// [context] must be the verse card's or paragraph's own (see
  /// [_buildVerseCard] and [_buildDocumentSection]): that element alone is
  /// rebuilt when the verse is selected or deselected (see [_SelectedVerses]).
  bool _isSelectedVerse(
    BuildContext context,
    String bookId,
    int chapterNumber,
    BibleVerse verse,
  ) => _SelectedVerses.isSelected(context, (
    bookId,
    chapterNumber,
    verse.number,
  ));

  /// Annotations touching this exact verse, resolved through the per-chapter
  /// index so cost scales with the chapter's annotations rather than the
  /// user's entire annotation history. Works identically in single-chapter
  /// and continuous mode because the lookup is keyed by the verse's own
  /// chapter, not by currentReferenceProvider (which does not track scroll
  /// position in continuous mode).
  List<UserAnnotation> _annotationsForVerse(
    String bookId,
    int chapterNumber,
    BibleVerse verse,
  ) {
    final chapterAnnotations = _annotationsForChapter(bookId, chapterNumber);
    if (chapterAnnotations.isEmpty) return const [];
    final translationFilter = ref.watch(annotationTranslationFilterProvider);
    final reference = _verseReference(bookId, chapterNumber, verse);
    return [
      for (final annotation in chapterAnnotations)
        if (annotation.touchesReference(
          reference,
          translationId: translationFilter,
        ))
          annotation,
    ];
  }

  List<UserAnnotation> _annotationsForChapter(
    String bookId,
    int chapterNumber,
  ) {
    final byChapter = ref.watch(annotationsByChapterProvider);
    return byChapter[annotationChapterKey(bookId, chapterNumber)] ?? const [];
  }

  bool _hasSavedAnnotations(List<UserAnnotation> verseAnnotations) {
    // Only show the note button when the verse has an annotation with actual
    // written text. Standalone highlights are already visible via the verse
    // background color — showing the note icon for them confuses users into
    // thinking their note was deleted when only the highlight was cleared.
    return verseAnnotations.any((annotation) => annotation.hasNoteText);
  }

  List<UserAnnotation> _savedVerseAnnotations(
    List<UserAnnotation> verseAnnotations,
  ) {
    final annotations = [...verseAnnotations];
    annotations.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return annotations;
  }

  Color? _highlightColorForVerse(
    BuildContext context,
    List<UserAnnotation> verseAnnotations,
  ) {
    // verseAnnotations already come from _annotationsForVerse, so every entry
    // touches this verse — only the highlight filter is needed here.
    final matches = verseAnnotations
        .where((annotation) => annotation.highlightColorValue != null)
        .toList();
    if (matches.isEmpty) return null;
    matches.sort((a, b) => a.updatedAt.compareTo(b.updatedAt));

    // Multiple highlights on the same verse intentionally blend instead of
    // letting one silently win. That preserves the user's saved data even if
    // the UI later evolves to offer merge/edit tools.
    Color? blendedColor;
    final fallback = Theme.of(context).colorScheme.secondary;
    for (final annotation in matches) {
      final layer = annotationColorFromValue(
        annotation.highlightColorValue,
        fallback,
      ).withValues(alpha: 0.24);
      blendedColor = blendedColor == null
          ? layer
          : Color.alphaBlend(layer, blendedColor);
    }

    return blendedColor;
  }

  Color? _docVerseHighlightColor(
    BuildContext context,
    String bookId,
    int chapterNumber,
    BibleVerse verse,
  ) => _highlightColorForVerse(
    context,
    _annotationsForVerse(bookId, chapterNumber, verse),
  );

  BibleChapter? _chapterForReference(String bookId, int chapterNumber) {
    final hydrated = _hydratedContinuousChapter(bookId, chapterNumber);
    if (hydrated != null) return hydrated;
    for (final book in widget.books) {
      if (book.id != bookId) continue;
      for (final chapter in book.chapters) {
        if (chapter.number == chapterNumber) return chapter;
      }
    }
    return null;
  }

  bool _chapterHasVerse(BibleChapter? chapter, int verseNumber) =>
      chapter?.verses.any((verse) => verse.number == verseNumber) ?? false;

  bool _sharesHighlightedAnnotationWithVerse(
    String bookId,
    int chapterNumber,
    BibleVerse verse,
    int otherVerseNumber,
  ) {
    final chapter = _chapterForReference(bookId, chapterNumber);
    if (!_chapterHasVerse(chapter, otherVerseNumber)) return false;

    final translationFilter = ref.watch(annotationTranslationFilterProvider);
    final annotations = _annotationsForChapter(bookId, chapterNumber);
    if (annotations.isEmpty) return false;
    final currentReference = _verseReference(bookId, chapterNumber, verse);
    final otherReference = BibleReference(
      bookId: bookId,
      chapter: chapterNumber,
      verse: otherVerseNumber,
    );

    return annotations.any(
      (annotation) =>
          annotation.highlightColorValue != null &&
          annotation.touchesReference(
            currentReference,
            translationId: translationFilter,
          ) &&
          annotation.touchesReference(
            otherReference,
            translationId: translationFilter,
          ),
    );
  }

  bool _joinsHighlightedRunWithNext(
    String bookId,
    int chapterNumber,
    BibleVerse verse,
  ) => _sharesHighlightedAnnotationWithVerse(
    bookId,
    chapterNumber,
    verse,
    verse.number + 1,
  );

  Color _selectionTint(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final alpha = Theme.of(context).brightness == Brightness.dark ? 0.16 : 0.1;
    return colors.secondary.withValues(alpha: alpha);
  }

  Color? _selectionAwareBackground(
    BuildContext context, {
    required bool isSelected,
    Color? baseBackground,
  }) {
    if (!isSelected) return baseBackground;
    final selectionTint = _selectionTint(context);
    if (baseBackground == null) return selectionTint;
    return Color.alphaBlend(selectionTint, baseBackground);
  }

  void _handleVerseTap(String bookId, int chapterNumber, BibleVerse verse) {
    if (_isRangeSelectionGesture) {
      final selectedVerses = ref.read(selectedVersesProvider);
      if (selectedVerses.isNotEmpty && _selectionAnchorReference != null) {
        _selectVerseRangeTo(_verseReference(bookId, chapterNumber, verse));
        return;
      }
    }

    _selectVerse(bookId, chapterNumber, verse);
  }

  bool get _isRangeSelectionGesture =>
      (isWebRuntime || isDesktopRuntime) &&
      HardwareKeyboard.instance.isShiftPressed;

  List<BibleReference> _orderedSelectableReferences() {
    if (widget.continuousScrolling) {
      return [
        for (final section in _continuousSections)
          for (final verse
              in _hydratedContinuousChapter(
                    section.book.id,
                    section.chapter.number,
                  )?.verses ??
                  const <BibleVerse>[])
            BibleReference(
              bookId: section.book.id,
              chapter: section.chapter.number,
              verse: verse.number,
            ),
      ];
    }

    return [
      for (final verse in widget.chapter.verses)
        BibleReference(
          bookId: widget.book.id,
          chapter: widget.chapter.number,
          verse: verse.number,
        ),
    ];
  }

  String _referenceSelectionKey(BibleReference reference) {
    return '${reference.bookId}:${reference.chapter}:${reference.verse ?? 0}';
  }

  void _selectVerseRangeTo(BibleReference targetReference) {
    final anchor = _selectionAnchorReference;
    if (anchor == null) {
      ref.read(selectedVersesProvider.notifier).setSingle(targetReference);
      _selectionAnchorReference = targetReference;
      ref.read(highlightPaletteExpandedProvider.notifier).state = false;
      return;
    }

    final orderedReferences = _orderedSelectableReferences();
    final anchorIndex = orderedReferences.indexWhere(
      (reference) =>
          _referenceSelectionKey(reference) == _referenceSelectionKey(anchor),
    );
    final targetIndex = orderedReferences.indexWhere(
      (reference) =>
          _referenceSelectionKey(reference) ==
          _referenceSelectionKey(targetReference),
    );

    if (anchorIndex < 0 || targetIndex < 0) {
      ref.read(selectedVersesProvider.notifier).toggle(targetReference);
      _selectionAnchorReference = targetReference;
      ref.read(highlightPaletteExpandedProvider.notifier).state = false;
      return;
    }

    final start = anchorIndex < targetIndex ? anchorIndex : targetIndex;
    final end = anchorIndex > targetIndex ? anchorIndex : targetIndex;
    final range = orderedReferences.sublist(start, end + 1);
    ref.read(selectedVersesProvider.notifier).replaceAll(range);
    ref.read(highlightPaletteExpandedProvider.notifier).state = false;
  }

  void _selectVerse(String bookId, int chapterNumber, BibleVerse verse) {
    final reference = _verseReference(bookId, chapterNumber, verse);
    final notifier = ref.read(selectedVersesProvider.notifier);
    notifier.toggle(reference);
    final selectedVerses = ref.read(selectedVersesProvider);
    if (selectedVerses.isEmpty) {
      _exitSelectionMode();
      return;
    }

    _selectionAnchorReference = reference;
    ref.read(highlightPaletteExpandedProvider.notifier).state = false;
  }

  List<UserAnnotation> _filterAnnotationsForReference(
    List<UserAnnotation> annotations,
    BibleReference reference, {
    required String? translationFilter,
  }) {
    final filtered = annotations
        .where(
          (annotation) => annotation.touchesReference(
            reference,
            translationId: translationFilter,
          ),
        )
        .toList();
    filtered.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return filtered;
  }

  Future<void> _showPersonalNotesSheet(
    BuildContext context, {
    required String bookId,
    required int chapterNumber,
    required BibleVerse verse,
    required List<UserAnnotation> verseAnnotations,
  }) async {
    final reference = _verseReference(bookId, chapterNumber, verse);
    final translationId = ref.read(currentTranslationProvider);
    final translationFilter = ref.read(annotationTranslationFilterProvider);
    final fallbackTranslationName =
        ref
            .read(availableTranslationsProvider)
            .asData
            ?.value
            .where((t) => t.id == translationId)
            .firstOrNull
            ?.name ??
        AppLocalizations.of(context)!.currentTranslationLabel;
    final initialAnnotations = _savedVerseAnnotations(verseAnnotations);
    if (initialAnnotations.isEmpty) return;

    // Above the reader font, so the sheet's interface keeps the app font.
    final appContext = ReaderFontScope.outside(context);
    await showModalBottomSheet<void>(
      context: appContext,
      isScrollControlled: true,
      showDragHandle: true,
      builder: inReaderScope(appContext, (sheetContext) {
        var isClosing = false;
        return Consumer(
          builder: (context, ref, _) {
            final allAnnotations = ref.watch(userAnnotationsProvider).value;
            final annotations = allAnnotations == null
                ? initialAnnotations
                : _filterAnnotationsForReference(
                    allAnnotations,
                    reference,
                    translationFilter: translationFilter,
                  );
            // Last note for this verse was deleted: close instead of
            // leaving an empty sheet behind.
            if (allAnnotations != null && annotations.isEmpty && !isClosing) {
              isClosing = true;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (sheetContext.mounted) Navigator.of(sheetContext).pop();
              });
            }

            return _PersonalNotesSheet(
              referenceLabel:
                  '${displayBookNameForReference(widget.books, bookId)} '
                  '$chapterNumber:${verse.number}',
              verseText: verse.text,
              books: widget.books,
              annotations: annotations,
              onCreate: () async {
                final translation = await resolveCurrentTranslation(ref);
                if (translation == null || !sheetContext.mounted) return;
                await Navigator.of(sheetContext).push<bool>(
                  MaterialPageRoute(
                    builder: inReaderScope(
                      sheetContext,
                      (context) => NoteEditorScreen(
                        primaryVerse: buildAnnotationVerseLink(
                          reference: reference,
                          translation: translation,
                        ),
                      ),
                    ),
                  ),
                );
              },
              onPreviewVerses: (verses) {
                return showModalBottomSheet<void>(
                  context: sheetContext,
                  isScrollControlled: true,
                  showDragHandle: true,
                  builder: inReaderScope(sheetContext, (previewContext) {
                    return ReferencePreviewSheet(
                      referenceLabel: verses.label(
                        displayBookNameForReference(
                          widget.books,
                          verses.bookId,
                        ),
                      ),
                      reference: verses.first.reference,
                      range: verses.passage,
                      preferredTranslationId: verses.first.translationId,
                      preferredTranslationName: verses.first.translationName,
                      fallbackTranslationId: translationId,
                      fallbackTranslationName: fallbackTranslationName,
                      books: widget.books,
                      returnLabel: AppLocalizations.of(
                        context,
                      )!.backToNoteAction,
                      onOpenInBible: (previewSheetContext, preview) async {
                        await ref
                            .read(currentTranslationProvider.notifier)
                            .setTranslation(preview.translationId);
                        await ref
                            .read(currentReferenceProvider.notifier)
                            .setReference(
                              preview.reference,
                              focus: preview.focus,
                            );
                        if (previewSheetContext.mounted) {
                          Navigator.of(previewSheetContext).pop();
                        }
                        if (sheetContext.mounted) {
                          Navigator.of(sheetContext).pop();
                        }
                      },
                    );
                  }),
                );
              },
              onOpenReference: (annotation) async {
                if (!sheetContext.mounted) return;
                final translationId = annotation.primaryVerse.translationId;
                final available = await ref.read(
                  availableTranslationsProvider.future,
                );
                if (!sheetContext.mounted) return;
                final exists = available.any((t) => t.id == translationId);
                if (exists) {
                  await ref
                      .read(currentTranslationProvider.notifier)
                      .setTranslation(translationId);
                }
                if (!sheetContext.mounted) return;
                await ref
                    .read(currentReferenceProvider.notifier)
                    .setReference(
                      annotation.primaryVerse.reference,
                      focus: annotation.primaryPassageFocus,
                    );
                if (sheetContext.mounted) Navigator.of(sheetContext).pop();
              },
              onViewDetails: (annotation) async {
                if (!sheetContext.mounted) return;
                await Navigator.of(sheetContext).push(
                  MaterialPageRoute(
                    builder: inReaderScope(
                      sheetContext,
                      (context) => AnnotationDetailScreen(
                        annotation: annotation,
                        books: widget.books,
                        onPreviewVerses: (verses) => showModalBottomSheet<void>(
                          context: context,
                          isScrollControlled: true,
                          showDragHandle: true,
                          builder: inReaderScope(
                            context,
                            (previewContext) => ReferencePreviewSheet(
                              referenceLabel: verses.label(
                                displayBookNameForReference(
                                  widget.books,
                                  verses.bookId,
                                ),
                              ),
                              reference: verses.first.reference,
                              range: verses.passage,
                              preferredTranslationId:
                                  verses.first.translationId,
                              preferredTranslationName:
                                  verses.first.translationName,
                              fallbackTranslationId: translationId,
                              fallbackTranslationName: fallbackTranslationName,
                              books: widget.books,
                              returnLabel: AppLocalizations.of(
                                context,
                              )!.backToNoteAction,
                              onOpenInBible:
                                  (previewSheetContext, preview) async {
                                    await ref
                                        .read(
                                          currentTranslationProvider.notifier,
                                        )
                                        .setTranslation(preview.translationId);
                                    await ref
                                        .read(currentReferenceProvider.notifier)
                                        .setReference(
                                          preview.reference,
                                          focus: preview.focus,
                                        );
                                    if (previewSheetContext.mounted) {
                                      Navigator.of(previewSheetContext).pop();
                                    }
                                    if (sheetContext.mounted) {
                                      Navigator.of(sheetContext).pop();
                                    }
                                  },
                            ),
                          ),
                        ),
                        onOpenReference: () async {
                          await ref
                              .read(currentReferenceProvider.notifier)
                              .setReference(
                                annotation.primaryVerse.reference,
                                focus: annotation.primaryPassageFocus,
                              );
                          if (context.mounted) Navigator.of(context).pop();
                          if (sheetContext.mounted) {
                            Navigator.of(sheetContext).pop();
                          }
                        },
                        onEdit: () async {
                          if (context.mounted) Navigator.of(context).pop();
                          await Navigator.of(sheetContext).push<bool>(
                            MaterialPageRoute(
                              builder: inReaderScope(
                                sheetContext,
                                (context) => NoteEditorScreen(
                                  primaryVerse: annotation.primaryVerse,
                                  existingAnnotation: annotation,
                                ),
                              ),
                            ),
                          );
                        },
                        onDelete: () async {
                          final id = annotation.id;
                          if (id == null || !context.mounted) return;
                          final confirmed = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: Text(
                                AppLocalizations.of(
                                  context,
                                )!.deleteAnnotationTitle,
                              ),
                              content: Text(
                                AppLocalizations.of(
                                  context,
                                )!.deleteAnnotationDescription,
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.of(ctx).pop(false),
                                  child: Text(
                                    AppLocalizations.of(context)!.cancelAction,
                                  ),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.of(ctx).pop(true),
                                  child: Text(
                                    AppLocalizations.of(context)!.deleteAction,
                                  ),
                                ),
                              ],
                            ),
                          );
                          if (confirmed != true) return;
                          await ref
                              .read(userAnnotationRepositoryProvider)
                              .deleteAnnotation(id);
                          if (context.mounted) Navigator.of(context).pop();
                        },
                      ),
                    ),
                  ),
                );
              },
              onEdit: (annotation) async {
                if (!sheetContext.mounted) return;
                await Navigator.of(sheetContext).push<bool>(
                  MaterialPageRoute(
                    builder: inReaderScope(
                      sheetContext,
                      (context) => NoteEditorScreen(
                        primaryVerse: annotation.primaryVerse,
                        existingAnnotation: annotation,
                      ),
                    ),
                  ),
                );
              },
              onDelete: (annotation) async {
                final id = annotation.id;
                if (id == null || !sheetContext.mounted) return;
                final confirmed = await showDialog<bool>(
                  context: sheetContext,
                  builder: (ctx) => AlertDialog(
                    title: Text(
                      AppLocalizations.of(context)!.deleteAnnotationTitle,
                    ),
                    content: Text(
                      AppLocalizations.of(context)!.deleteAnnotationDescription,
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(ctx).pop(false),
                        child: Text(AppLocalizations.of(context)!.cancelAction),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(ctx).pop(true),
                        child: Text(AppLocalizations.of(context)!.deleteAction),
                      ),
                    ],
                  ),
                );
                if (confirmed != true) return;
                await ref
                    .read(userAnnotationRepositoryProvider)
                    .deleteAnnotation(id);
              },
            );
          },
        );
      }),
    );
  }

  void _dismissSelectedVerseFocus() {
    if (!_hasActiveVerseFocus) return;
    // Once the user interacts, stop steering the scroll back to the verse
    // (e.g. when a late chapter hydration would otherwise retry it).
    _verseFocusRequested = false;
    _setSelectedVerseFocusVisible(false);
  }

  /// On-screen boxes of the emphasised verses that are laid out and have a
  /// size. Empty when none are (e.g. paragraph mode's zero-size anchors).
  List<Rect> _focusedVerseHitRects() {
    if (!_hasActiveVerseFocus) return const [];
    final rects = <Rect>[];
    for (final entry in _verseKeys.entries) {
      // Keys are "<book>:<chapter>:<verse>" (see _verseKey).
      final parts = entry.key.split(':');
      if (parts.length != 3) continue;
      final chapter = int.tryParse(parts[1]);
      final verse = int.tryParse(parts[2]);
      if (chapter == null || verse == null) continue;
      if (!_isInVerseFocus(parts[0], chapter, verse)) continue;

      final renderBox =
          entry.value.currentContext?.findRenderObject() as RenderBox?;
      if (renderBox == null || !renderBox.attached) continue;
      final size = renderBox.size;
      if (size.isEmpty) continue;
      rects.add(renderBox.localToGlobal(Offset.zero) & size);
    }
    return rects;
  }

  Color? _verseTextColor(
    BuildContext context,
    String bookId,
    int chapterNumber,
    BibleVerse verse,
  ) {
    final baseColor = Theme.of(context).textTheme.bodyLarge?.color;
    if (!_hasActiveVerseFocus) return baseColor;
    return _isFocusedVerse(bookId, chapterNumber, verse)
        ? baseColor
        : baseColor?.withValues(alpha: 0.5);
  }

  Color _verseNumberColor(
    BuildContext context,
    String bookId,
    int chapterNumber,
    BibleVerse verse,
  ) {
    final colors = Theme.of(context).colorScheme;
    // Reader numbers need their own contrast path because monochrome themes
    // intentionally set `primary` to the page background.
    final base =
        Color.lerp(colors.onSurfaceVariant, colors.onSurface, 0.3) ??
        colors.onSurfaceVariant;
    if (!_hasActiveVerseFocus ||
        _isFocusedVerse(bookId, chapterNumber, verse)) {
      return base;
    }
    return base.withValues(alpha: 0.58);
  }
}
