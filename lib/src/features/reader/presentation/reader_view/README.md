# Reader View Module

This module owns the main reading screen.

How the reader loads and works, start to finish: `docs/READER_HOW_IT_WORKS.md`.

## Entry Point

- `bible_viewer_tab.dart`
  - Coordinator for the reader shell and the `_BibleTextView` flow.

## Part File Ownership

- `bible_viewer_tab_sections.dart`
  - Shared local section models and support types.
- `bible_viewer_tab_shell_snapshot.dart`
  - Small snapshot model for the outer reader shell so `build()` can read more clearly.
- `bible_viewer_tab_annotation_widgets.dart`
  - Annotation-related widgets and bottom sheets used by the reader.
- `bible_viewer_tab_document_widgets.dart`
  - Document-mode-specific helper widgets.
- `bible_viewer_tab_state_core.dart`
  - Selection state, focus behavior, annotation lookup helpers.
- `bible_viewer_tab_state_rendering.dart`
  - Verse-list and continuous-layout rendering orchestration.
- `bible_viewer_tab_state_document.dart`
  - Document-mode paragraph and poetry rendering.
- `bible_viewer_tab_state_annotations.dart`
  - Parser-note sheets, span rendering helpers, inline annotation markers.
- `bible_viewer_tab_span_style.dart`
  - `_SpanStyle`: colours, weights and underlines of verse spans from the
    display settings, shared by the reader and the verse details sheet.
- `bible_viewer_tab_reader_paragraph.dart`
  - `_ReaderParagraphText`: the verse-text `RichText` of both layouts. Routes
    a press on a span to the verse's tap or to a Strong's word's long press /
    right-click, without recognizers on the spans.
- `bible_viewer_tab_state_inline_lookup.dart`
  - What a looked-up word shows: the Strong's tooltip and sheet.
- `reader_inline_lookup.dart` (its own library)
  - `ReaderInlineLookup`: hover tooltip timing and opening sheets for any
    `ReaderInlineTarget` (Strong's words today, footnote markers later), and
    `ReaderInlineTooltipLayer`, which draws the tooltip.

## Performance Rules

Rebuilding the reader re-renders every verse of every visible chapter (twice
over in split view, which runs two readers). Work that fires while reading
must not do it:

- A chapter finishing loading rebuilds only its own `FutureBuilder`
  (`ContinuousReaderController` does not notify the reader).
- The visible chapter lives in the `_visibleReference` notifier; only the
  chapter bar listens. Set it with `_setVisibleReference`.
- Per-frame scroll handling (`_syncVisibleChapterFromViewport`) does nothing
  unless a different chapter came into view.
- Chapters are preloaded ahead of the scroll direction, past the edge of the
  screen being scrolled towards (`_prefetchAheadOfScroll`), not around the top
  chapter.
- Don't read animated values in the reader's `build`. The bottom safe area
  animates while the bars hide (`CollapsingBottomBarInset`); the reader lets a
  `SafeArea` absorb it. Reading `MediaQuery.paddingOf` (or `MediaQuery.of`)
  there rebuilt every verse on every frame of that animation. Use the narrow
  accessors (`MediaQuery.sizeOf`, `paddingOf`) in small widgets, never the
  full `MediaQuery.of(context)`.
- Single-chapter mode gives its list one item per verse (verse list) or per
  paragraph (document, `_buildDocumentReadingItems`). Never wrap the whole
  chapter in one item: the list then builds and lays out every verse when the
  chapter opens and on every rebuild (Psalm 119 opened about 4x slower and
  stuttered). Guarded by `test/features/reader/document_mode_lazy_test.dart`.
- The bars collapsing and returning resize the reader's viewport mid-scroll.
  Both reader lists use `ReaderScrollPhysics` (`reader_scroll_behavior.dart`)
  so the end of the text stays in view across that resize instead of sliding
  under the returning tab bar or bouncing back on a fast fling. Bar show/hide
  decisions come from `readerChromeRequestFor`, which uses each update's
  `scrollDelta`: the physics moves the position without a notification, so
  comparing positions between notifications misreads it as scrolling.
- Selecting verses rebuilds only the verses whose selection changed (each
  verse card or paragraph depends on its own verses through
  `_SelectedVersesScope`), the tray and the list's bottom padding. Don't watch
  `selectedVersesProvider` in the shell or `_BibleTextView`, and read the
  selection while rendering only through `_isSelectedVerse` with the verse's
  own context.
- Continuous-mode chapters are wrapped in `_ReuseUntilChanged`: the list
  rebuilds its items whenever its height changes (every frame of the bars
  animating), and they must come back unchanged instead of being rebuilt.
  Both guarded by `test/features/reader/verse_selection_rebuild_test.dart`.
- Verse text doesn't put recognizers on its spans: the paragraph, poetry
  line or verse card handles presses itself (`_ReaderParagraphText`), both
  the verse's tap (document mode) and a Strong's word's long press /
  right-click.
  Flutter gives every span with a recognizer its own accessibility node, and
  KJV verses are a span per word, so KJV Luke 1's long paragraph was ~1,800
  nodes. With an accessibility service on (TalkBack, or a password manager
  such as Bitwarden) they were all sent to Android every frame while
  scrolling, and Luke 1 dropped to about 19 fps. Guarded by
  `test/features/reader/document_verse_text_semantics_test.dart`.

Details: `docs/READER_STATE_MEMORY.md`, "Rebuild rules".

## Editing Rule

Do not grow `bible_viewer_tab.dart` with unrelated logic again.
If a change clearly belongs to one of the ownership areas above, place it there first.
