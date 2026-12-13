import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/settings/application/view_models/book_name_view_models.dart';
import 'package:basic_bible/src/utils/localized_labels.dart';
import 'package:basic_bible/src/features/reader/application/view_models/bible_books_notifier.dart';
import 'package:basic_bible/src/features/annotations/application/view_models/annotation_data_view_models.dart';
import 'package:basic_bible/src/features/annotations/application/view_models/annotation_selection_view_models.dart';
import 'package:basic_bible/src/features/annotations/data/user_annotation_repository.dart';
import 'package:basic_bible/src/features/annotations/models/annotation_verse_ranges.dart';
import 'package:basic_bible/src/features/annotations/models/user_annotations.dart';
import 'package:basic_bible/src/features/annotations/presentation/annotation_detail_screen.dart';
import 'package:basic_bible/src/features/annotations/presentation/linked_verses_section.dart';
import 'package:basic_bible/src/features/annotations/presentation/annotation_theme.dart';
import 'package:basic_bible/src/features/annotations/presentation/note_editor_screen.dart';
import 'package:basic_bible/src/features/library/data/app_bible_repository.dart';
import 'package:basic_bible/src/features/reader/application/continuous_reader_controller.dart';
import 'package:basic_bible/src/features/reader/application/view_models/bible_library_view_models.dart';
import 'package:basic_bible/src/features/reader/application/view_models/current_chapter_view_model.dart';
import 'package:basic_bible/src/features/reader/application/view_models/reader_preferences_view_models.dart';
import 'package:basic_bible/src/features/reader/application/view_models/reader_session_view_models.dart';
import 'package:basic_bible/src/features/reader/models/reader_deep_link.dart';
import 'package:basic_bible/src/features/reader/models/reader_inline_target.dart';
import 'package:basic_bible/src/features/reader/presentation/reader_scope.dart';
import 'package:basic_bible/src/features/reader/presentation/reference_picker/chapter_bar.dart';
import 'package:basic_bible/src/features/reader/presentation/reference_picker/reference_preview_sheet.dart';
import 'package:basic_bible/src/features/settings/application/view_models/reader_display_preferences_view_models.dart';
import 'package:basic_bible/src/features/settings/application/view_models/reader_font_view_models.dart';
import 'package:basic_bible/src/features/strongs/application/view_models/strongs_view_models.dart';
import 'package:basic_bible/src/features/strongs/models/strongs_models.dart';
import 'package:basic_bible/src/features/strongs/presentation/strongs_sheet.dart';
import 'package:basic_bible/src/features/strongs/presentation/strongs_tooltip.dart';
import 'package:basic_bible/src/models/bible_models.dart';
import 'package:basic_bible/src/platform/runtime_support.dart';
import 'package:basic_bible/src/services/font_size_service.dart';
import 'package:basic_bible/src/services/line_spacing_service.dart';
import 'package:basic_bible/src/features/reader/presentation/reader_view/reader_font_scope.dart';
import 'package:basic_bible/src/features/reader/presentation/reader_view/reader_inline_lookup.dart';
import 'package:basic_bible/src/features/reader/presentation/reader_view/reader_scroll_behavior.dart';
import 'package:basic_bible/src/features/reader/presentation/reader_view/translation_rights_footer.dart';
import 'package:basic_bible/src/utils/reference_range_parser.dart';
import 'package:basic_bible/src/utils/reference_utils.dart';
import 'package:basic_bible/src/widgets/horizontal_mouse_scroll_list.dart';
import 'package:flutter/foundation.dart' show ValueListenable, setEquals;
import 'package:flutter/gestures.dart'
    show
        HitTestEntry,
        HitTestTarget,
        LongPressGestureRecognizer,
        PointerDownEvent,
        PointerEvent,
        PointerScrollEvent,
        TapGestureRecognizer;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show BoxHitTestResult, RenderParagraph;
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:basic_bible/src/features/prayer/models/prayer_item.dart';
import 'package:basic_bible/src/features/prayer/presentation/prayer_editor_screen.dart';
import 'package:go_router/go_router.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shimmer/shimmer.dart';

// File map for this reader module:
// - this file:                  shell coordinator (BibleViewerTab + _BibleViewerTabState)
// - *_text_view.dart:           _BibleTextView + _BibleTextViewState widget declaration
// - *_state_selection.dart:     copy/share/highlight/note action handlers
// - *_state_core.dart:          selection state / focus / annotation lookup helpers
// - *_state_rendering.dart:     verse-list + continuous rendering flow
// - *_state_document.dart:      document-mode rendering details
// - *_state_annotations.dart:   parser-note sheets + inline span helpers
// - *_state_inline_lookup.dart: Strong's word tooltip + sheet (long press /
//                               right-click / hover), see reader_inline_lookup
// - *_reader_paragraph.dart:    the verse-text RichText that routes presses
// - *_span_style.dart:          span colours/weights/underlines from settings
// - *_sections.dart:            support types and shared layout helpers
part 'bible_viewer_tab_sections.dart';
part 'bible_viewer_tab_shell_snapshot.dart';
part 'bible_viewer_tab_span_style.dart';
part 'bible_viewer_tab_annotation_controls.dart';
part 'bible_viewer_tab_annotation_details.dart';
part 'bible_viewer_tab_document_widgets.dart';
part 'bible_viewer_tab_reader_paragraph.dart';
part 'bible_viewer_tab_personal_notes.dart';
part 'bible_viewer_tab_text_view.dart';
part 'bible_viewer_tab_state_selection.dart';
part 'bible_viewer_tab_state_core.dart';
part 'bible_viewer_tab_state_rendering.dart';
part 'bible_viewer_tab_state_document.dart';
part 'bible_viewer_tab_state_annotations.dart';
part 'bible_viewer_tab_state_inline_lookup.dart';

class BibleViewerTab extends ConsumerStatefulWidget {
  final VoidCallback showBottomNav;
  final VoidCallback hideBottomNav;
  final VoidCallback showAppBar;
  final VoidCallback hideAppBar;
  final bool isSmallDevice;

  const BibleViewerTab({
    super.key,
    required this.showBottomNav,
    required this.hideBottomNav,
    required this.showAppBar,
    required this.hideAppBar,
    required this.isSmallDevice,
  });

  @override
  ConsumerState<BibleViewerTab> createState() => _BibleViewerTabState();
}

/// Owns the outer reader shell: loading async data, wiring reader controls,
/// and keeping the floating chapter bar in sync with what the user sees.
class _BibleViewerTabState extends ConsumerState<BibleViewerTab> {
  static const _readerBarHeight = 56.0;
  static const _readerBarBottomInset = 12.0;
  static const _readerBarBottomPadding =
      _readerBarHeight + _readerBarBottomInset + 8;
  static const _chapterTransitionDuration = Duration(milliseconds: 140);

  // The chapter on screen in continuous scrolling. A notifier, not State:
  // it changes at every chapter boundary while scrolling, and only the chapter
  // bar shows it. Rebuilding this whole screen for it rebuilt every visible
  // chapter's verses each time.
  final _visibleReference = ValueNotifier<BibleReference?>(null);

  void _setVisibleReference(BibleReference reference) {
    if (_visibleReference.value == reference) return;
    // The reader also reports from didUpdateWidget, mid-build, when neither a
    // listener nor a provider may be changed: apply it after the frame.
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _setVisibleReference(reference);
      });
      return;
    }
    _visibleReference.value = reference;
    ref.read(visibleReaderReferenceProvider.notifier).state = reference;
  }

  @override
  void dispose() {
    _visibleReference.dispose();
    super.dispose();
  }

  bool _selectionActionInFlight = false;

  void _handleScrollNotification(ScrollNotification notification) {
    // The bars are shared by both split-view panes, so whether they are
    // hidden is the home screen's to track (its show/hide calls are no-ops
    // when already there), not this reader's.
    final request = readerChromeRequestFor(notification);
    if (request == null) return;
    _toggleBars(show: request == ReaderChromeRequest.show);
  }

  void _toggleBars({required bool show}) {
    if (show) {
      widget.showBottomNav();
      if (widget.isSmallDevice) widget.showAppBar();
    } else {
      widget.hideBottomNav();
      if (widget.isSmallDevice) widget.hideAppBar();
    }
  }

  void _setSelectionActionInFlight(bool value) {
    if (!mounted || _selectionActionInFlight == value) return;
    setState(() {
      _selectionActionInFlight = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Rebuild when the "Book names" setting or app language changes.
    ref.watch(bookNameStyleProvider);
    final readerState = _watchReaderShellState();
    // Shell books are always available quickly (metadata only, no verses).
    // Use them for the nav bar and picker so they work instantly regardless
    // of whether the full verse data has finished loading in continuous mode.
    final navBooks = readerState.shellBooksAsync.value ?? const [];
    final canOpenReferencePicker =
        !readerState.shellBooksAsync.isLoading &&
        !readerState.chapterAsync.isLoading &&
        navBooks.isNotEmpty;

    return Stack(
      children: [
        // Main Bible content layer, ending above the bottom safe area like
        // the chapter bar does. That inset animates while the bars hide
        // (CollapsingBottomBarInset); only this SafeArea depends on it, so
        // the reader itself is not rebuilt on every frame of that animation.
        SafeArea(
          left: false,
          top: false,
          right: false,
          child: ReaderFontScope(child: _buildReaderContentLayer(readerState)),
        ),

        // Floating chapter/reference controls.
        ValueListenableBuilder(
          valueListenable: _visibleReference,
          builder: (context, visible, _) => _buildChapterNavigationBar(
            readerBarHeight: _readerBarHeight,
            displayReference:
                (readerState.continuousScrolling ? visible : null) ??
                readerState.currentReference,
            books: navBooks,
            canOpenReferencePicker: canOpenReferencePicker,
            showVerseSelector: readerState.showVerseSelector,
            continuousScrolling: readerState.continuousScrolling,
          ),
        ),

        // Selection action tray for highlight / note / copy / share.
        // Selection actions use shell books for labels while verse text is
        // resolved lazily from chapter storage when needed.
        //
        // The tray watches the selection itself, as the verses do (see
        // _SelectedVersesScope), so selecting a verse doesn't rebuild this
        // shell or its chapter bar. It watches all four unconditionally: the
        // selection providers are autoDispose, and this keeps them alive
        // while the reader is shown.
        Consumer(
          builder: (context, ref, _) {
            final selectedVerses = ref.watch(selectedVersesProvider);
            final selectedVerse = ref.watch(selectedVerseProvider);
            final selectedVerseAnnotations = ref.watch(
              selectedVerseAnnotationsProvider,
            );
            final showHighlightPalette = ref.watch(
              highlightPaletteExpandedProvider,
            );
            if (selectedVerses.isEmpty || selectedVerse == null) {
              return const SizedBox.shrink();
            }
            return _buildSelectionOverlay(
              selectedVerses: selectedVerses,
              books: navBooks,
              selectedVerseAnnotations: selectedVerseAnnotations,
              showHighlightPalette: showHighlightPalette,
            );
          },
        ),

        // Translation selector removed — translations are selected from HomeScreen
      ],
    );
  }

  _ReaderShellStateSnapshot _watchReaderShellState() {
    final continuousScrolling = ref.watch(continuousScrollingProvider);
    // Shell books always watch the fast metadata-only provider so the reference
    // bar and picker are populated immediately, regardless of scroll mode.
    // Full books (with verses) are only needed in continuous mode for content
    // rendering and are watched separately.
    final shellBooksAsync = ref.watch(readableBibleBooksProvider);
    return _ReaderShellStateSnapshot(
      layoutMode: ref.watch(readerLayoutModeProvider),
      continuousScrolling: continuousScrolling,
      shellBooksAsync: shellBooksAsync,
      currentReference: ref.watch(currentReferenceProvider),
      chapterAsync: ref.watch(currentChapterProvider),
      showBookIntroductions: ref.watch(showBookIntroductionsProvider),
      showVerseSelector: ref.watch(showVerseSelectorProvider),
    );
  }

  Widget _buildReaderContentLayer(_ReaderShellStateSnapshot readerState) {
    // The async content layer is isolated here so loading/error/data branching
    // stays separate from the shell overlays above it.
    return ListenableBuilder(
      listenable: Listenable.merge([
        FontSizeService.instance.notifier,
        LineSpacingService.instance.notifier,
      ]),
      builder: (context, child) {
        final size = FontSizeService.instance.size;
        final lineSpacing = LineSpacingService.instance.spacing.factor;
        final translationId = ref.read(currentTranslationProvider);
        return readerState.shellBooksAsync.when(
          data: (books) => readerState.chapterAsync.when(
            skipLoadingOnReload: true,
            skipLoadingOnRefresh: true,
            data: (chapter) => chapter != null
                ? AnimatedSwitcher(
                    duration: _chapterTransitionDuration,
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeOutCubic,
                    layoutBuilder: (currentChild, previousChildren) => Stack(
                      fit: StackFit.expand,
                      children: [
                        ...previousChildren,
                        if (currentChild != null) currentChild,
                      ],
                    ),
                    transitionBuilder: (child, animation) {
                      final fade = CurvedAnimation(
                        parent: animation,
                        curve: Curves.easeOutCubic,
                      );
                      final slide = Tween<Offset>(
                        begin: const Offset(0, 0.012),
                        end: Offset.zero,
                      ).animate(fade);
                      return FadeTransition(
                        opacity: fade,
                        child: SlideTransition(position: slide, child: child),
                      );
                    },
                    child: _BibleTextView(
                      key: ValueKey(
                        [
                          translationId,
                          // In continuous mode the reference changes as the user
                          // scrolls — don't include book/chapter in the key or
                          // _BibleTextViewState is destroyed (losing all hydrated
                          // chapters and scroll position) every time the visible
                          // chapter changes via navigation.
                          if (!readerState.continuousScrolling) ...[
                            readerState.currentReference.bookId,
                            readerState.currentReference.chapter,
                          ],
                          readerState.layoutMode.name,
                          readerState.continuousScrolling,
                        ].join(':'),
                      ),
                      onScrollNotification: _handleScrollNotification,
                      books: books,
                      translationId: translationId,
                      book: _resolveCurrentBook(
                        books,
                        readerState.currentReference.bookId,
                      ),
                      chapter: chapter,
                      reference: readerState.currentReference,
                      visibleReference: _visibleReference,
                      fontSize: size,
                      lineSpacing: lineSpacing,
                      layoutMode: readerState.layoutMode,
                      continuousScrolling: readerState.continuousScrolling,
                      showBookIntroductions: readerState.showBookIntroductions,
                      isSmallDevice: widget.isSmallDevice,
                      barOverlayPadding: _readerBarBottomPadding,
                      onVisibleReferenceChanged: _setVisibleReference,
                    ),
                  )
                : _ErrorView(
                    message: AppLocalizations.of(context)!.chapterNotFound,
                  ),
            loading: () => const _LoadingView(),
            error: (error, stack) => _ErrorView(
              message: AppLocalizations.of(
                context,
              )!.readerErrorMessage(_loadErrorText(context, error)),
            ),
          ),
          loading: () => const _LoadingView(),
          error: (error, stack) => _ErrorView(
            message: AppLocalizations.of(
              context,
            )!.failedToLoadBible(_loadErrorText(context, error)),
          ),
        );
      },
    );
  }

  void _jumpToAdjacentContinuousChapter(
    WidgetRef ref,
    List<BibleBook> books,
    BibleReference baseReference, {
    required int direction,
  }) {
    final targetReference = adjacentChapterReference(
      books,
      baseReference,
      direction,
    );
    if (targetReference == null) return;

    _setVisibleReference(targetReference);
    ref.read(currentReferenceProvider.notifier).setReference(targetReference);
  }

  /// Starts a new prayer with the selected passage attached: the selected
  /// verses as one range when they share a chapter, else the first verse.
  void _handlePrayPressed(List<BibleReference> selected) {
    if (selected.isEmpty) return;
    final sorted = [...selected]..sort(compareReferencesInReadingOrder);
    final first = sorted.first;
    final last = sorted.last;
    final oneChapter = sorted.every(
      (r) => r.bookId == first.bookId && r.chapter == first.chapter,
    );
    final end = last.verse;
    _clearSelectionUi();
    context.push(
      PrayerEditorScreen.newRoutePath,
      extra: PrayerVerse(
        bookId: first.bookId,
        chapter: first.chapter,
        verse: first.verse,
        endVerse: oneChapter && end != null && end > (first.verse ?? end)
            ? end
            : null,
      ),
    );
  }

  void _clearSelectionUi() {
    ref.read(selectedVersesProvider.notifier).clear();
    ref.read(highlightPaletteExpandedProvider.notifier).state = false;
  }

  Widget _buildChapterNavigationBar({
    required double readerBarHeight,
    required BibleReference displayReference,
    required List<BibleBook> books,
    required bool canOpenReferencePicker,
    required bool showVerseSelector,
    required bool continuousScrolling,
  }) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: SafeArea(
        top: false,
        bottom: true,
        child: ChapterBar(
          barHeight: readerBarHeight,
          reference: displayReference,
          books: books,
          canOpenReferencePicker: canOpenReferencePicker,
          showVerseSelector: showVerseSelector,
          onReferenceChanged: (reference) => _handleReferenceChanged(
            reference,
            continuousScrolling: continuousScrolling,
          ),
          onPreviousChapter: () => _handleAdjacentChapter(
            books,
            displayReference,
            continuousScrolling: continuousScrolling,
            direction: -1,
          ),
          onNextChapter: () => _handleAdjacentChapter(
            books,
            displayReference,
            continuousScrolling: continuousScrolling,
            direction: 1,
          ),
        ),
      ),
    );
  }

  void _handleReferenceChanged(
    BibleReference reference, {
    required bool continuousScrolling,
  }) {
    _clearSelectionUi();
    if (continuousScrolling) _setVisibleReference(reference);
    ref.read(currentReferenceProvider.notifier).setReference(reference);
  }

  void _handleAdjacentChapter(
    List<BibleBook> books,
    BibleReference displayReference, {
    required bool continuousScrolling,
    required int direction,
  }) {
    _clearSelectionUi();
    if (books.isEmpty) return;

    // Continuous mode navigates by jumping to the next mounted chapter section.
    // Non-continuous mode delegates to the reference notifier, which owns
    // normal chapter stepping for the single-chapter reader.
    if (continuousScrolling) {
      _jumpToAdjacentContinuousChapter(
        ref,
        books,
        displayReference,
        direction: direction,
      );
      return;
    }

    final navigator = ref.read(currentReferenceProvider.notifier);
    if (direction < 0) {
      navigator.goToPreviousChapter(books);
    } else {
      navigator.goToNextChapter(books);
    }
  }

  Widget _buildSelectionOverlay({
    required List<BibleReference> selectedVerses,
    required List<BibleBook> books,
    required List<UserAnnotation> selectedVerseAnnotations,
    required bool showHighlightPalette,
  }) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: SafeArea(
        top: false,
        bottom: true,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
          child: _VerseSelectionBar(
            references: selectedVerses,
            books: books,
            existingAnnotations: selectedVerseAnnotations,
            showHighlightPalette: showHighlightPalette,
            isBusy: _selectionActionInFlight,
            onDismiss: () {
              if (_selectionActionInFlight) return;
              _clearSelectionUi();
            },
            onHighlightPressed: _toggleHighlightPalette,
            onHighlightSelected: _handleHighlightColorSelected,
            onClearHighlightPressed: _handleClearHighlightPressed,
            onNotePressed: _handleNotePressed,
            onCopyPressed: () => _handleSelectionCopy(
              books,
              copiedMessage: AppLocalizations.of(context)!.verseCopiedMessage,
            ),
            onSharePressed: () => _handleSelectionShare(books),
            onPrayPressed: () => _handlePrayPressed(selectedVerses),
          ),
        ),
      ),
    );
  }
}

BibleBook _resolveCurrentBook(List<BibleBook> books, String bookId) {
  if (books.isEmpty) {
    return BibleBook(
      id: bookId,
      name: humanizeBookId(bookId),
      shortName: bookId,
      bookNumber: 0,
    );
  }

  return resolveBookFromReference(books, bookId) ?? books.first;
}

/// A load error in the app's language. The chapter provider passes the books
/// loader's errors through, so both reader error views can receive one.
String _loadErrorText(BuildContext context, Object error) =>
    error is BibleLoadError
    ? error.localizedMessage(AppLocalizations.of(context)!)
    : '$error';

BibleVerse? _findVerseInChapter(BibleChapter? chapter, int? verseNumber) {
  if (chapter == null || verseNumber == null) return null;
  for (final verse in chapter.verses) {
    if (verse.number == verseNumber) return verse;
  }
  return null;
}
