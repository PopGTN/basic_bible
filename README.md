# From Gravel Hill Bible

A Bible reader with notes, highlights, a prayer list, a verse of the day, split
view and optional Google Drive sync. Built and maintained by
[From Gravel Hill Enterprises](https://fromgravelhill.ca/).

> **Built on Basic Bible by PopGTN.** This app exists because of
> [PopGTN](https://github.com/PopGTN) (Joshua Mckenna), who created
> [Basic Bible](https://github.com/PopGTN/basic_bible), shared it openly under
> the Apache License 2.0, and inspired the direction this app has taken. The
> reader, the notes and highlights, the translation catalog and downloads, the
> split view, the Bible search, the Google Drive notes sync and the Bible parser
> are his work. Thank you. See [NOTICE](NOTICE) and [LICENSE](LICENSE).

---

# Basic Bible App

`basic_bible` is the Flutter app in this workspace. It is both a working Bible reader and a prototype app for testing parser, reader, and UI ideas before they are carried into larger Bible-study apps later.

This README is intentionally status-focused. It should reflect what the repo actually does now.

To Start
```
flutter run --profile -d linux --dart-define-from-file=dart_defines.json

```
## Current App Status

### Working now

- Read Bible content inside the app.
- Switch between bundled, cached, downloaded, and imported translations.
- Import local Bible XML files in USFX, OSIS, and Zefania formats.
- Use the dedicated `Versions` screen to select translations, with:
  - download progress on the screen and a system notification per download (Android/iOS/desktop; not on web)
  - session-only translations that can be downloaded to keep them
  - a copyright/license sheet per translation (info button)
- See the translation's copyright line at the end of every chapter; tapping it opens the same copyright/license sheet.
- Search the Bible text from the reader's search button, limited to the whole Bible, either testament, the current book, or the current chapter.
- Read a second, independent translation/passage side by side in split view (tablets, computers, and phones in landscape; rotating a phone upright hides it until it turns back), with every reader feature in both panes: highlights, notes, verse details, continuous scrolling. Each pane has its own translation button and chapter bar; split view opens where the main reader is and remembers the second pane's place until the app is relaunched (Settings → "Open Split View At The Current Chapter" to always follow the main reader).
- Open the reader from links such as `basicbible://bible/JHN/3/16?translation=kjv` (Android/iOS/web).
- Share verses with a link: the reader's Share button opens the phone's share sheet (copies on desktop/web) with the selected verses followed by a link such as `https://bible.fromgravelhill.ca/bible/MRK/13/11-12?t=kjv`, which opens those verses (emphasised) on the website, with an offer to open them in the app on phones. "Open in Bible" from a note or passage preview also emphasises the whole passage.
- Read hymns on the `Hymns` tab, with The Believers Hymn Book and The New Believers Hymnbook included by permission of John Ritchie Ltd:
  - search by number, title, words or author as you type; sort by number or A–Z
  - favorites per book, kept on the device
  - on tablets, computers and the web the list stays beside the open hymn and keeps updating as you type
  - chorus once after verse 1 (as printed) or after every verse (Settings → Hymns)
  - copy, share and print a hymn, always with its copyright lines
  - `About this book` with publisher and copyright details and a `Report a copyright concern` link
- Add hymn books from a JSON file (also in the browser), or download them from repositories under `Hymn books` → `Manage repositories`. Third-party repositories need a disclaimer accepted first; books a repository withdraws are removed on the next refresh.
- Read how content rights and takedown requests work under Settings → `Legal & takedown requests`.
- Control startup behavior from Settings, including:
  - opening directly on the Bible tab by default
  - turning the sample login gate on or off
- Open a full-screen `References` picker with:
  - search
  - canonical or alphabetical ordering
  - recent-reference history
  - optional verse selection
- Read in:
  - `Verse List` mode
  - `Document` mode
  - `Continuous Scrolling` mode
- Adjust reading in the Bible viewer settings:
  - text size and line spacing (Compact / Normal / Relaxed / Loose)
  - reader font: System Default, bundled fonts in `assets/fonts/`, imported `.ttf`/`.otf` files, or fonts installed on the device
  - words of Jesus in red, optionally bold
  - `Highlight Strong's Words` (off by default): underlines and colours words the source links to Strong's numbers
  - Strong's dictionary (bundled, offline): tap a verse, then a word under `Strong's words`, to see the original word, pronunciation, definition, origin and KJV renderings; `Find all verses` lists every verse using that number in the translation being read; typing `H430` or `G25` in Bible search does the same. Dictionary text is public domain (see `tool/strongs/`)
- Render partial rich Bible formatting from supported files, including:
  - words of Jesus
  - footnotes
  - cross-references
  - section headings rendered inline at the correct verse position with level-aware styles (`<ms>`, `<s>`, `<s2>`)
  - translator additions rendered italic with `[brackets]`
  - book introductions / some front-matter blocks
  - paragraph and poetry-style structure where the source exposes it
- Open verse notes from the side annotation button and view structured note/reference sheets.
- Render inline note/reference markers in the reader where parser metadata is available.
- Select verses in the reader and save:
  - standalone highlights
  - personal notes
  - notes with connected highlight colors
- Link extra verses to a personal note and preserve the translation label used when each verse was added.
- Add selected verses to an existing note straight from the reader (`Add to Note` in the selection bar): pick the note from a searchable list, then manage it from its details page.
- Browse and edit saved personal notes/highlights from a dedicated `Notes` screen, filtered by type, tag, translation, and date (created or last modified).
- Memorize verses with the `Memory Game` (Menu), in short Duolingo-style rounds:
  - save a passage (up to 10 verses of one book) from the reader's `Memorize` button, a note's details page, or the game's `Add verse`
  - fill in the blanks from a word bank, put the words in order, or type the first letter of each word; `Mixed` picks the exercise by how well you know the passage
  - tag passages and play only the tags you pick, or all of them
  - spaced repetition: passages you know come back less often; a daily XP goal and streak; optional hearts
  - synced through Google Drive with the rest of your data
- Use multiple themes, including:
  - system
  - light
  - dark
  - soft dark
  - pure black
  - pure white
  - blue
  - red
- Change the app language in Settings: English, German, Spanish, French, or Chinese. It follows the device language on first launch. Some older reader, notes, and settings screens still show English text.
- Persist parsed Bible content locally on non-web platforms.
- Build and read bundled or downloaded Bible content in the browser with the web target.

### Partially done

- Rich-format support works across USFX, OSIS, and Zefania, but it is still partial and not full format fidelity for every source tag.
- Introductions and front matter now render in the reader, but Bible-level front matter is still not fully modeled end to end.
- Continuous scrolling works as a whole-Bible lazy reader, but it still has an open regression item around keeping the scroller and reference controls fully in sync during some interactions.
- Translation-library management is much better than before, but online-only translation access and fuller library lifecycle management are still not finished.
- Offline persistence works on non-web platforms; web now has a browser-safe database path, but local file import/export workflows are still limited there.
- Personal annotations now save and reopen, but:
  - partial-verse annotation is still future work
  - native platform share/export/sync are still follow-up work

### Not done yet

- Sync (notes, prayer list, memory verses, settings and reading position sync through Google Drive)
- Audio / TTS playback
- Daily verse features
- Prayer features (prayer list with Google Drive sync is built; reminders and groups are not)
- Screen-reader / accessibility polish
- Full Bible-study feature set
- Browser import of local Bible XML/SQLite files
- Browser export of cached translation databases

## Bible Format Support

The app uses the local `bible_parser_flutter` package and stores parsed Bible data in a shared local model.

The goal is to support **every meaningful feature** each format can express — not just plain verse text. The tables below show current progress. Every `❌ Not yet` row is planned work, not an intentional omission.

**Status key:**

- ✅ Supported — preserved through parser and stored in the app
- ⚠️ Partial — some coverage but incomplete or lossy
- ❌ Not yet — format supports it; parser and app do not yet preserve it

### USFX

| Feature | Status |
| --- | --- |
| Books / chapters / verses | ✅ |
| Words of Jesus (`<wj>`) | ✅ Supported — preserved as rich spans and rendered in the reader |
| Translator additions (`<add>`) | ✅ Supported — rendered italic with `[brackets]` |
| Footnotes (`<f>`) with label (`<fr>`) and body (`<ft>`) | ✅ Supported — structured footnotes preserved in app storage and reader sheet |
| Footnote quote / alt quote (`<fq>`, `<fqa>`) | ✅ Supported — shown as quoted text in the reader sheet |
| Cross-references (`<x>`) with targets (`<ref tgt="...">`) | ✅ Supported — structured references preserved with tappable targets |
| Cross-ref origin (`<xo>`) | ✅ Supported — preserved as origin metadata in the app |
| Quote attribution (`<q who="...">`) | ✅ Supported — preserved in verse metadata and surfaced in source details |
| Poetry / quote lines (`<q level="...">`) | ✅ Supported — quote level and poetry structure drive reader layout |
| Strong's word metadata (`<w s="...">`) | ✅ Supported — preserved in span metadata, surfaced in source details, and optionally underlined/coloured in the reader (`Highlight Strong's Words`, off by default) |
| Word morphology (`<w m="...">`) and lemma (`<w l="...">`) | ✅ Supported — preserved in span metadata and surfaced in source details |
| Book heading (`<h>`) | ✅ |
| TOC labels (`<toc>`) | ✅ |
| Section headings (`<ms>`, `<s>`, `<s2>`) | ✅ Supported — inline at correct verse, level-aware styles |
| Paragraph starts / breaks (`<p>`, `<b>`) | ✅ Supported — preserved as chapter document blocks |
| Intro paragraphs (`<ip>`, `<imt>`, `<is>`) | ✅ Supported — rendered as introduction blocks |
| Intro outline entries (`<io1>`, `<io2>`) | ✅ Supported — preserved with level metadata |
| Chapter description (`<cd>`) | ✅ Supported — preserved as chapter-level document content |
| List items (`<li1>`, `<li2>`, `<li3>`) | ✅ |
| Intro list items (`<ili1>`, `<ili2>`) | ✅ |
| Divine name / LORD (`<nd>`) | ✅ Supported — rendered with optional bold emphasis |
| Proper name (`<pn>`) | ✅ Supported — rendered with optional underline emphasis |
| Selah / music cue (`<qs>`) | ✅ Supported — preserved as a dedicated span kind |
| Acrostic heading (`<qa>`) | ✅ Supported — preserved as a dedicated span kind |
| Inline emphasis (`<em>`, `<bd>`, `<it>`) | ✅ Supported — preserved and rendered as emphasis/bold/italic spans |
| Foreign language (`<fl>`) | ✅ Supported — preserved and rendered as italicized foreign-language spans |
| Keyword (`<k>`) | ✅ Supported — preserved and rendered as highlighted keyword spans |

### OSIS

| Feature | Status |
| --- | --- |
| Books / chapters / verses (including milestone sID/eID) | ✅ |
| Words of Jesus (`<q who="Jesus">`) | ⚠️ Partial |
| Translator additions (`<transChange type="added">`) | ⚠️ Partial |
| Footnotes (`<note type="footnote">`) | ⚠️ Partial — nested parts incomplete |
| Study notes (`<note type="study">`) | ❌ Not yet — not distinguished from footnotes |
| Cross-references (`<note type="crossReference">`) | ⚠️ Partial |
| Reference targets (`<reference osisRef="...">`) | ⚠️ Partial |
| Book title (`<title type="main">`) | ✅ |
| Section heading (`<title type="section">`) | ⚠️ Partial |
| Running head (`<title type="runningHead">`) | ❌ Not yet |
| Canonical title / short title | ✅ |
| Psalm superscription (`<title type="psalm">`) | ⚠️ Partial — positioning partial |
| Poetry line group (`<lg>`) | ✅ |
| Poetry line (`<l level="...">`) | ⚠️ Partial |
| Paragraph (`<p>`) | ⚠️ Partial |
| Line break (`<lb />`) | ✅ |
| Speaker attribution (`<speaker>`) | ✅ |
| Tables (`<table>`, `<row>`, `<cell>`) | ❌ Not yet |
| Lists / items (`<list>`, `<item>`) | ✅ |
| Strong's numbers (`<w lemma="strong:H1">`) | ⚠️ Partial |
| Morphology (`<w morph="...">`) | ❌ Not yet |
| Nested section divs | ✅ |
| Book introduction (`<div type="introduction">`) | ⚠️ Partial |
| Colophon (`<div type="colophon">`) | ❌ Not yet |
| Catchword / gloss | ❌ Not yet |

### Zefania

| Feature | Status |
| --- | --- |
| Books / chapters / verses | ✅ |
| Bible metadata (`<INFORMATION>`) | ✅ |
| Book prolog (`<PROLOG>`) | ✅ |
| Chapter caption (`<CAPTION>`) | ✅ |
| Footnotes (`<NOTE>`) | ⚠️ Partial |
| Cross-references (`<XREF>`) | ⚠️ Partial |
| Styled text (`<STYLE type="...">`) | ⚠️ Partial — span kind inferred from type name |
| Words of Jesus (via `<STYLE>`) | ⚠️ Partial — inferred, not explicit |
| Translator additions (via `<STYLE>`) | ⚠️ Partial — inferred, not explicit |
| Paragraph (`<PARA>`) | ✅ |
| Line break (`<BR />`) | ❌ Not yet |
| Grammar metadata (`<gr>`) | ⚠️ Partial |

For the complete per-tag breakdown including specific XML attributes, see `bible_parser_flutter/README.md`.

## Project Structure

Most active app code lives under `lib/src/features/`:

- `auth`
- `home`
- `hymns`
- `library`
- `menu`
- `reader`
- `settings`

The codebase now uses a pragmatic MVVM-style feature layout:

- `models/` for shared structured types
- `data/` for repositories and persistence
- `application/view_models/` for Riverpod-based screen state and UI orchestration
- `presentation/` for widgets, screens, and rendering

Shared models, services, providers, and a few older placeholder/shared pieces still live in shared folders under `lib/src/`.

## Internal Project Docs

These files are the main internal docs for the app:

- `CONTEXT.md`
- `TODO_STATUS.md`
- `ANNOTATIONS_CONTEXT.md`
- `ANNOTATIONS_STATUS.md`

Module READMEs sit next to the code they describe, for example
`lib/src/features/reader/presentation/split_view/README.md` and
`lib/src/features/hymns/presentation/README.md` (Hymns pages). Bundled hymn
books are built as described in `tool/hymnals/README.md`; the hymn text itself
is in a private submodule, so run `make hymnals` before building a release.
Setting that up on a new computer, editing the hymn text, and building with
or without access: `docs/hymnal_sources_setup.md`.

## Running The Web App

Start from the app folder:

```bash
cd "/home/joshua/Documents/Flutter Apps/Bible App Projects/basic_bible"
```

To include the bundled hymn books, build them first with `make hymnals`
(needs access to the private hymnal sources; see
`docs/hymnal_sources_setup.md`). Without it the app runs with no bundled
hymn books.

For normal web development, use Flutter's web runner:

```bash
flutter run -d chrome
```

That gives you hot reload and is the best option while actively changing code.

If you want to test the production-style web build instead:

```bash
flutter build web
python3 -m http.server 8000 --directory build/web
```

Then open:

```text
http://127.0.0.1:8000
```

Notes:

- The production web build must be served over HTTP. Opening `build/web/index.html` directly from the file system is not enough.
- Browser-persisted downloaded translations use the web database/cache path, so they should survive reloads after a successful build and load.
- Local file import is still not available in the browser yet.

## Near-Term Focus

The current high-value work is still:

- improving parser-side format fidelity
- reducing UI-side guessing in the reader
- tightening continuous-scrolling behavior
- keeping docs aligned with repo truth

## Longer-Term Ideas

- study notes and study tools
- sync and import/export workflows
- audio support
- daily-verse and habit features

