# How the Bible Reader Loads and Works

This explains the Bible reader from start to finish. It follows what happens
from opening the app to verses on screen, then what happens when you
scroll, tap, navigate and switch modes. Read it before changing the reader.

Related docs, for the details this one skips:

- `docs/READER_STATE_MEMORY.md`: which state lives where (disk, Riverpod,
  widget), and the rebuild rules that keep scrolling smooth.
- `lib/src/features/reader/presentation/reader_view/README.md`: which file
  owns what, and the performance rules.
- `lib/src/features/reader/presentation/split_view/README.md`: the second
  reader in split view.
- Translation downloading, importing and parsing are not covered here; they
  live in `lib/src/features/library/data/` (`AppBibleRepository`).

## The big picture

The reader never loads the whole Bible to show a chapter. It loads in two
steps:

1. **The shell:** every book with its chapters, but no verse text. This is
   small and fast, and it is enough for the chapter bar, the book picker and
   the chapter list.
2. **The verses:** one chapter at a time, when that chapter is about to be
   shown.

```
SharedPreferences                    which translation and chapter to open
      │
      ▼
currentTranslationProvider   currentReferenceProvider
      │                              │
      ▼                              │
bibleBooksShellProvider ──► readableBibleBooksProvider (the shell)
      │                              │
      ▼                              ▼
          currentChapterProvider (one chapter, verses loaded)
                         │
                         ▼
BibleViewerTab (shell of the screen: chapter bar, selection tray)
      └─ _BibleTextView (the text)
            ├─ single-chapter mode: ListView, one chapter
            └─ continuous mode: ScrollablePositionedList, every chapter
```

## 1. Opening the app: what to show

Two notifiers read the last position from `SharedPreferences`
(`reader_session_view_models.dart`):

- `currentTranslationProvider` (`TranslationNotifier`): key
  `bible_translation`, `kjv` if nothing is saved.
- `currentReferenceProvider` (`ReferenceNotifier`): keys `bible_book`,
  `bible_chapter`, `bible_verse`. Genesis 1 if nothing is saved.

Display settings come from their own providers
(`reader_preferences_view_models.dart`): `continuousScrollingProvider`,
`readerLayoutModeProvider` (verse list or document),
`showBookIntroductionsProvider` and `showVerseSelectorProvider`. Font size and
line spacing come from `FontSizeService` and `LineSpacingService`; the reader
font comes from `readerFontFamilyProvider`.

## 2. Loading the shell (books and chapters, no verses)

`bibleBooksShellProvider` (`bible_library_view_models.dart`) creates a
`BibleBooksShellNotifier`, which calls
`AppBibleRepository.loadLocalBibleShell(translationId)`. That method tries
the fastest source first:

1. **Memory:** the translation was already loaded in this run.
2. **The translation's SQLite database:** if it is installed and was built by
   the current parser version (`_isCacheValid`, `kCurrentParserVersion`), it
   reads the books and chapters only (`getBooksShell`).
3. **First use:** `loadLocalBible` prepares the translation. The bundled KJV
   is restored from `assets/bible/kjv.sqlite.gz`, a database built in
   advance. Other sources are parsed in a background isolate and written
   to SQLite, so the next launch takes step 2.

If loading fails, the notifier tries a full load, then falls back to
another translation it can read (`resolveReadableTranslationId`), without
saving that choice.

`readableBibleBooksProvider` wraps the shell for the UI. Books that have text
but no chapters (a preface, a glossary) get one page each, chapter
`kFrontMatterChapter`, so they can be opened like a chapter. **UI code should
watch `readableBibleBooksProvider`**, not the raw shell provider.

When a shell arrives (at launch or after a translation switch), the current
reference is corrected if the translation lacks that book or chapter. For
example, switching to a New Testament–only translation while in Genesis moves
the reader to its first book.

`BibleBooksNotifier` (`bibleBooksProvider`), the full load with every verse,
is not used for reading. It only runs for downloading, importing and deleting
translations.

## 3. Loading one chapter's verses

`currentChapterProvider` (`current_chapter_view_model.dart`) finds the
current chapter in the shell. If it has no verses yet, it calls
`repository.loadChapterVerses(translation, book, chapter)`, which tries:

1. a small cache of recently read chapters (12 per translation);
2. the full translation in memory, which only a session-only read has (it
   has no database). An installed translation, whether bundled, downloaded or
   imported, is kept in memory as its shell only, so its verses always come
   from step 1 or 3. Keeping every verse after a download or import held the
   whole Bible in memory (about 180 MB for the KJV with Strong's tags);
3. one query to the translation's SQLite database (`getChapter`).

While the shell is still loading, this provider returns `null`, and the screen
shows the loading skeleton.

## 4. The screen: `BibleViewerTab`

`bible_viewer_tab.dart` is the outer reader. Its `build` stacks three layers:

1. **The text** (`_buildReaderContentLayer`), inside a `SafeArea` and
   `ReaderFontScope`. It shows:
   - `_LoadingView` while the shell or the chapter loads;
   - `_ErrorView` if either fails, or "Chapter not found";
   - otherwise `_BibleTextView`, inside an `AnimatedSwitcher`. That gives
     the 140 ms fade-and-slide when the chapter changes.
2. **The chapter bar** (`ChapterBar`): previous, next, and the reference
   button that opens the picker. In continuous mode it names the chapter on
   screen. That chapter comes from the `_visibleReference` notifier, so a new
   chapter scrolling into view rebuilds only the bar.
3. **The selection tray** (highlight, note, copy, share, pray). It appears
   when verses are selected and watches the selection by itself.

`_BibleTextView` has a key made of the translation, layout mode and scrolling
mode, plus the book and chapter in single-chapter mode. A new key builds a
fresh text view:

- **Single-chapter mode:** changing chapter, translation or layout gives a
  fresh view.
- **Continuous mode:** the book and chapter are left out of the key on
  purpose. Scrolling to another chapter must not throw away the loaded
  chapters and the scroll position.

## 5. The text: `_BibleTextView`

`bible_viewer_tab_text_view.dart`. Its `build` sets up the selection scope
(`_SelectedVersesScope`), listeners that clear the "jumped-to verse"
emphasis once you start scrolling, and then one of the two modes below.

### Single-chapter mode

`_buildSingleChapterView` (`bible_viewer_tab_state_rendering.dart`) makes a
flat list of items:

1. the chapter header;
2. the book introduction (chapter 1 and front-matter pages, if enabled);
3. chapter-level blocks (for example, a psalm's title);
4. the text:
   - **Verse list:** one card per verse, with section headings between them
     (`_buildVerseListWithInlineHeadings`, `_buildVerseCard`).
   - **Document:** one item per paragraph or poetry group
     (`_buildDocumentReadingItems` in `bible_viewer_tab_state_document.dart`).
     Each paragraph is one `RichText`, with verse numbers inline.
5. the translation's copyright footer.

These go into a `ListView.builder`, which builds only the items near the
screen. A long chapter like Psalm 119 opens quickly because its later
paragraphs aren't built until you scroll to them. Never put a whole chapter
in one item; `document_mode_lazy_test.dart` guards this.

**Jumping to a verse** (from search, the picker or a note):
`cacheExtent` is raised so the whole chapter is built. After the frame,
`_scheduleVerseFocus` scrolls to the verse's `GlobalKey` with
`Scrollable.ensureVisible`, and the verse is emphasised until you touch the
screen.

### Continuous mode

`_buildContinuousReadingView` shows every chapter of the translation, Genesis
1 to Revelation 22, as one scrolling list.

**The chapter list.** `ContinuousReaderController`
(`application/continuous_reader_controller.dart`) flattens the shell into a
list of `ContinuousChapterSection`s, one per chapter. The list widget is
`ScrollablePositionedList`, which can open at an item index
(`initialScrollIndex`) and scroll to one (`scrollTo`). That matters, because
chapters off screen have no known height.

**Loading verses.** Each chapter item is a `FutureBuilder`:

- The future is `controller.chapterFuture(section)`, which calls
  `loadChapterVerses`. It is memoised, so rebuilding never loads a chapter
  twice.
- `initialData` is the chapter if it is already loaded (the controller keeps
  the last 48 loaded chapters), so returning to a chapter shows it at once.
- Until the verses arrive, the chapter shows a shimmering placeholder
  (`_buildContinuousChapterPlaceholder`).
- When they arrive, only that chapter's `FutureBuilder` rebuilds. The
  controller deliberately doesn't notify the reader.

`_ChapterSectionView` (`bible_viewer_tab_sections.dart`) lays out one
chapter: introduction, header, the verses or paragraphs, and the footer. In
continuous mode a whole chapter is one list item.

**Loading ahead.** When the reader opens or jumps, it loads 5 chapters on
each side of the target (`_prefetchContinuousChapterWindow`). While you
scroll, `_prefetchAheadOfScroll` loads the 4 chapters past the edge you're
moving towards, so the next chapter is usually ready before it appears.

**Which chapter is on screen.** On scroll updates,
`_syncVisibleChapterFromViewport` picks the chapter nearest the top. When
that chapter changes (and only then), it reports it with
`onVisibleReferenceChanged`. That calls `_setVisibleReference` in
`BibleViewerTab`, which updates the chapter bar and
`visibleReaderReferenceProvider`.

`currentReferenceProvider` is **not** updated by scrolling. Actions that
should follow what you're reading (switching translation, leaving continuous
mode, search context) read the visible reference first. See
`READER_STATE_MEMORY.md` for why.

**Jumping to a chapter** (`_performChapterFocus` in
`bible_viewer_tab_state_core.dart`):

- **Up to 20 chapters away:** an animated `scrollTo`. While it runs, the bars
  are kept from hiding.
- **Further:** the list is rebuilt with a new key, opening at the target
  (`_resetScrollableListAt`). Scroll estimates over hundreds of chapters of
  unknown height land in the wrong place.

**Jumping to a verse** works only after the chapter has settled. Verse
`GlobalKey`s are turned on for the one target chapter (the "armed" section,
`_armedVerseSectionIndex`) and kept off everywhere else.
`ScrollablePositionedList` briefly builds an item in two places at once,
and a `GlobalKey` in both places crashes Flutter.

**Resizing.** `ScrollablePositionedList` rebuilds its items whenever its
height changes, which happens on every frame of the bars sliding in and out.
Each chapter is wrapped in `_ReuseUntilChanged`, which returns the chapter it
already built, so those frames cost almost nothing.

## 6. Tapping verses: selection

- A tap on a verse card (verse list) or a verse in a paragraph (document,
  through a cached `TapGestureRecognizer`) calls `_handleVerseTap`. It adds
  or removes the verse in `selectedVersesProvider`. On the web and desktop,
  Shift-click selects a range.
- In document mode the recognizer is **not** put on the text spans. The
  paragraph or poetry line (`_ReaderParagraphText`, a `RichText` whose
  render object is `_ReaderParagraph`) finds the span under the finger and
  hands the tap to that verse's recognizer. Flutter gives every span with a
  recognizer its own accessibility node, and the KJV has a span per word:
  Luke 1's long paragraph was ~1,800 nodes, sent to Android every scroll
  frame whenever an accessibility service (TalkBack, a password manager) was
  on, and it scrolled at about 19 fps. Now each verse's text is one node.
  Guarded by `document_verse_text_semantics_test.dart`.

## 6a. Looking up a word: Strong's numbers

- Words the source tags with a Strong's number (`metadata['strongs']`, or
  `strong` from USFM) can be looked up in both layouts. Verse cards use the
  same `_ReaderParagraphText` as document mode, so this works the same way
  everywhere.
- **Long press** (phones) or **right-click** (mouse): the paragraph's render
  object finds the word under the pointer and runs its own long-press and
  secondary-tap recognizers, which open the word's sheet
  (`showStrongsWordSheet` in `features/strongs/presentation/`). A quick tap
  still goes to the verse's tap and selects it. No recognizer is put on the
  word spans, for the same accessibility reason as above.
- **Mouse hover**: tagged word spans carry `onEnter`/`onExit`, which add no
  accessibility nodes. After 400 ms, a tooltip with the original word, its
  number, its gloss and the start of the definition appears next to the mouse
  (`ReaderInlineLookup` and `ReaderInlineTooltipLayer` in
  `reader_view/reader_inline_lookup.dart`, one per reader). The callbacks are
  cached per word, because a span's `onEnter`/`onExit` are part of its
  equality: new closures would relayout every paragraph on each rebuild.
- The sheet lists the verse's tagged words as a strip of chips under the
  heading (`StrongsVerseWordsStrip`); tapping one switches the sheet to that
  word. The reader finds the verse at open time (`_verseAt`: the open chapter,
  or a loaded chapter in continuous scrolling), so rendering pays nothing
  for it.
- The sheet's **Find all verses** searches the translation's database
  (`TranslationDatabase.searchStrongs`) and moves the reader that opened it.
  Typing `H430` in Bible search shows the same list.
- The dictionary (Strong's, public domain) is bundled at
  `assets/strongs/strongs_lexicon.json.gz`, with STEPBible's glosses (and
  Abbott-Smith's meanings for Greek) for each number at
  `assets/strongs/stepbible_brief_lexicon.json.gz` (CC BY 4.0). On first
  use both are copied, off the UI thread, into a SQLite database of their
  own (`StrongsDatabaseLexicon` in `strongs/data/strongs_lexicon.dart`; again
  only when the bundled files change, recognised by their gzip trailers).
  A lookup reads one row, `strongsEntryProvider(id)`, so the dictionary is
  not held in memory (decoded into Dart maps it took about 18 MB); each
  entry carries its STEPBible senses (`StrongsEntry.senses`). Resting the
  mouse on a word starts reading its entries. References between
  entries (`{H7218}` in the data) show as links naming the word,
  "H7218 rôʼsh “head”" (`strongsReferenceLabel`), each referenced entry read
  through its own `strongsEntryProvider`. Rebuild the files with
  `tool/strongs/build_strongs_lexicon.py` and
  `tool/strongs/build_stepbible_lexicon.py`.
- In Spanish, French and Chinese the Meaning section is the United Bible
  Societies' dictionary in that language ("Significado · UBS": each
  meaning's glosses over its short definition, the first four and "Show
  more" when there are many); in German it is STEPBible's glosses
  machine-translated, marked as such. These files are downloaded the first
  time a word is looked up in the language (`strongsMeaningsReadyProvider`
  downloads, checks and imports; `strongsEntryProvider` watches it, so the
  sheet shows English with a "downloading" note and then switches). See
  `strongs/README.md` in the bible-data repository.
- `ReaderInlineTarget` is a sealed class with one subtype today,
  `StrongsWordTarget`. Footnote markers are meant to become another subtype,
  using the same tooltip, long press and right-click.
- "Highlight Strong's Words" (on by default) only changes how tagged words
  look; lookups work either way.
- Selection reaches the verses through `_SelectedVersesScope`, an
  `InheritedModel` keyed by verse. Each verse card or paragraph depends only
  on its own verses, so a tap rebuilds only the card or paragraph tapped.
  Read selection while rendering only through
  `_isSelectedVerse(context, ...)`, with the verse's own `context`.
- The tray appears, and the list's bottom padding grows by the tray's height,
  so the last verses can still scroll above it.
- The tray's actions are in `bible_viewer_tab_state_selection.dart`
  (highlight colours, notes, copy, share) and `_handlePrayPressed`.

`verse_selection_rebuild_test.dart` guards that a tap rebuilds only what it
should.

## 7. Highlights and notes on the text

`userAnnotationsProvider` streams the user's highlights and notes from the
database. `annotationsByChapterProvider` indexes them by chapter, so a verse
looks only through its own chapter's annotations
(`_annotationsForVerse`, `_annotationsForChapter`). Highlight colours become
the verse card's background, or the text's background in document mode.
Notes show as markers that open the note. The code is in
`bible_viewer_tab_state_annotations.dart` and the
`bible_viewer_tab_annotation_*.dart` files.

## 8. Scrolling and the bars

The home screen's app bar and tab bar hide when you scroll down and return
when you scroll up.

- Scroll notifications from either mode go to
  `BibleViewerTab._handleScrollNotification`.
- `readerChromeRequestFor` (`reader_scroll_behavior.dart`) decides show or
  hide from each update's `scrollDelta`.
- The home screen animates the bars over 950 ms. That resizes the reader
  every frame.
- Both lists use `ReaderScrollPhysics`. It keeps the end of the chapter in
  view while the viewport resizes, so the last lines don't slide under the
  returning tab bar or bounce back after a fast fling.
- The bottom safe-area inset also animates. Only the `SafeArea` in
  `BibleViewerTab` reads it, so the text doesn't rebuild on each frame.

`reader_scroll_physics_test.dart` and `continuous_scroll_chrome_test.dart`
guard this.

## 9. Changing chapter, translation or mode

| Action | What happens |
|---|---|
| Previous / next in the chapter bar | Single-chapter: `ReferenceNotifier.goToPreviousChapter` / `goToNextChapter`, and the text view is replaced (fade). Continuous: `_jumpToAdjacentContinuousChapter` scrolls the list. |
| Picking a reference | `_handleReferenceChanged` → `currentReferenceProvider.setReference` (saved to disk). Continuous mode also sets the visible reference and scrolls there. |
| Switching translation | The shell notifier loads the new translation's shell. Continuous mode clears its loaded chapters and reopens at the chapter on screen. |
| Verse list ↔ document | New text view key: rebuilt in the new layout at the same chapter. |
| Continuous on/off | New text view key. Turning it off first anchors `currentReference` to the chapter on screen. |
| Font size / line spacing | `FontSizeService` / `LineSpacingService` notifiers rebuild the text with the new values. |

## 10. Split view

In split view a second `BibleViewerTab` runs in its own Riverpod scope, with
its own translation, chapter and selection. Every reader cost is paid twice.
See `split_view/README.md`.

## Where to look

| To change… | Start in |
|---|---|
| What loads and when | `current_chapter_view_model.dart`, `bible_library_view_models.dart`, `app_bible_repository_loading.dart` |
| Continuous loading, prefetch, cache | `continuous_reader_controller.dart`, `bible_viewer_tab_state_rendering.dart` |
| Verse list rendering | `bible_viewer_tab_state_rendering.dart` (`_buildVerseCardContent`) |
| Document rendering | `bible_viewer_tab_state_document.dart` |
| Jumping to chapters / verses | `bible_viewer_tab_state_core.dart` |
| Selection and the tray | `bible_viewer_tab_state_core.dart`, `bible_viewer_tab_state_selection.dart`, `bible_viewer_tab.dart` |
| Bars and end-of-chapter scrolling | `reader_scroll_behavior.dart` |

## Testing reader speed

Judge smoothness with `flutter run --profile` on a phone; debug builds are
several times slower. For a widget benchmark in `flutter test`, warm up at
least 6 rounds and take the median of 20 or more samples. Single samples of
the same code varied by 3x.
