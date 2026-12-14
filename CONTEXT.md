# Basic Bible App Context

## Purpose
This repository contains a Flutter Bible app that serves two roles:

- It is a simple Bible-reading app.
- It is also a learning project that the maintainer is using to build toward a future, larger Bible app.

`README.md` is the public-facing roadmap and feature checklist. This file is the engineering context document for future coding agents and maintainers who need to understand the current codebase quickly.

Use `TODO_STATUS.md` beside this file as the execution tracker:
- record what was completed
- record what is in progress
- record the next recommended engineering step
- add a reminder whenever `README.md` should be updated to match repo reality

## Current Product State
- The core implemented feature is Bible reading.
- Bible content is bundled in `assets/bible/` and can also be fetched from GitHub-defined translation URLs.
- The app has translation selection for Bible data with `kjv`, `asv`, and `web` currently defined in code.
- UI scaffolding exists for authentication, settings, themes, language selection, and menu-driven feature areas.
- Personal notes/highlights now exist as a separate user-data feature with a reader selection bar, note editor, and Notes screen.
- The prayer list (`lib/src/features/prayer/`, `/home/prayer-list`): prayers with a title, optional
  details and an optional Bible passage (`PrayerVerse`), in "Praying" and "Answered" tabs.
  `/home/prayer-list/pray` is Pray mode (one card at a time, least recently prayed first);
  when each was last prayed is device-only (`PrayerActivityStore`), deliberately outside the
  synced record so a prayer session cannot overwrite an edit made on another device.
  `PrayerItem` keeps JSON fields it does not know (`unknownFields`), so older versions never
  drop data newer ones add; the title is stored under the old key `text`.
  Versions from before unknown-field preservation still drop fields, so any field they would
  lose also needs `prayerSyncSchema` raised: older apps then leave the Drive file alone (a
  stripped rewrite once erased answered prayers on every device). Same rule for every
  `.sync` file. The reader's
  selection bar has a "Pray" action that starts a prayer with the selected passage.
  The daily reminder (`prayer_reminder.dart`, per device, Android/iOS/macOS) is a repeating
  local notification using an inexact alarm; all notifications share
  `services/local_notifications.dart`.
- It is a persistent, undoable list.
  It is stored in SharedPreferences (`PrayerListRepository`); removals are kept as
  hidden tombstones for 60 days. When signed in with Google it syncs as ONE file,
  `prayer_list.sync`, in the Drive appDataFolder (`PrayerSyncRepository`, merge rules
  in `sync/data/prayer_merge_engine.dart`: newest `updatedAt` per entry wins, a removal
  wins ties). The `.sync` suffix is deliberate: notes sync treats every `.json` file there
  as a note. It runs inside the same `SyncController` pass as notes (same debounce,
  throttle and backoff) through `AppDataSyncRunner` (`sync/data/app_data_sync.dart`).
- Battery rules for single-file syncs (keep them when adding more):
  - one access token and ONE Drive lookup per pass for all such files (`findAll`),
    right after the notes listing while the radio is awake; all Drive calls share
    one `http.Client` (`driveHttpClientProvider`) so the connection is reused;
  - a file is downloaded only when its `digest` appProperty differs from local, and
    uploaded only when the merged content differs; nothing is created for empty data;
  - a corrupt file is replaced (each device re-merges its own data), a file with a
    newer `schema` is left alone; neither fails the pass, so no endless retry loop.
- Settings sync (#103) and reading-position sync run in the same pass, each as one
  `.sync` file (`AppDataFiles` in `sync/data/drive_app_data_file_api.dart`):
  - `settings.sync`: the list of synced settings is `syncedSettings` in
    `settings/application/synced_settings.dart`. Add a setting there to sync it;
    device-specific settings (sync mode, split view, selected font, catalog URL) stay out
    on purpose. `syncChangeTrackerProvider` stamps each edit with its edit time; the
    merge (`settings_merge_engine.dart`) is three-way against the last synced baseline,
    newest edit wins per setting. On a device's first sync the cloud wins, so a new
    device adopts the account's settings.
  - `reading_position.sync`: the reader is never moved by sync. A newer position from
    another device is offered once ("Continue reading ...", `reading_position_offer.dart`)
    and opened through `ReaderLinkOpener`. Reader moves only mark sync pending (no
    network per page turn); the app syncs when it goes to the background.
- "Choose what to sync" (`/home/settings/sync`, `sync_choices_screen.dart`) works like
  Chrome: "Sync everything" (default; includes types added later) or one switch per
  `SyncDataType` (notes, prayer list, settings, reading position). Device-only, not
  synced. A turned-off type is skipped by the pass (`SyncController` reads the choice
  each pass; `AppDataSyncRunner.syncAll(only:)` makes no network call if nothing is on)
  and its edits don't wake sync (`localChangeSyncTriggerProvider(type)`). Edits are still
  recorded, so they go out when the type is turned back on. A new single-file sync must
  declare its `dataType` and get a switch.
- Hymn favourites (`hymn_favorites.sync`) and the hymn book list (`hymn_library.sync`) use the
  shared last-writer-wins engine in `sync/data/lww_document_sync.dart` (per-entry `updatedAt`,
  removals kept 60 days as tombstones). Reuse it for any new keyed-list sync.
  - Favourites: `HymnFavoritesStore` (one prefs key; migrates the old `hymn_favorites_<bookId>` lists).
  - Book list: `HymnLibrarySyncRepository` finds edits by diffing installed books against the last
    pass, so install/delete code only schedules a sync. Nothing from other devices is destructive:
    books added elsewhere are *offered* ("From your other devices" in the hymn library), removals
    elsewhere leave local copies alone, only renames are applied. Repository books sync by reference
    (repo URL + id); imported files upload to Drive only with the opt-in `importedHymnBooks` switch
    (not covered by "Sync everything").
- "Delete your data" (`/home/settings/delete-data`, `AppDataEraser`): per type, on this device,
  Google Drive, or both. One-sided deletes turn that type's sync off first, or the next sync would
  copy it back; deleting from Drive also clears the device's copy of the cloud book list.
- Every synced change is stamped with `TrustedClock.instance` (`services/trusted_clock.dart`), not
  `DateTime.now()`: device time corrected by the `Date` header of Drive responses, so a device
  with a wrong clock cannot win every "newest change wins" conflict. Use it for any new stamp.
- Several non-reader features are still placeholders, "coming soon" destinations, or partially scaffolded.
- Localization support exists in code/assets for English, French, Spanish, German, and Chinese.
  - `lib/l10n/app_en.arb` is the template; `flutter gen-l10n` (via `generate: true`) writes `AppLocalizations` into `lib/l10n/`. Every key in `app_en.arb` must also be in the other four ARB files; check with `flutter gen-l10n --untranslated-messages-file=<file>`.
  - The chosen language is `languageProvider` (`settings/application/view_models/language_view_model.dart`), saved as `languageCode` in SharedPreferences. It defaults to the device language and feeds `MaterialApp.locale` in `app.dart`.
  - New user-facing text goes in the ARB files, not inline literals. Enum display names (notes filters, search scope) are localized via `lib/src/utils/localized_labels.dart`. Code without a `BuildContext` (download notifications) uses `lookupAppLocalizations` with the saved language.
  - Widget tests that pump localized widgets must pass `AppLocalizations.localizationsDelegates` and `supportedLocales` to `MaterialApp`.
  - Older reader, notes, reference-picker, and settings screens still contain hard-coded English that has not been moved to ARB yet.

## Architecture Overview

### Project structure pattern
- The app now follows a pragmatic MVVM-style feature layout on top of Riverpod.
- Use this mental model when adding or moving code:
  - `models/` = durable domain objects and DTO-style data structures
  - `data/` = repositories and persistence/integration code
  - `application/view_models/` = Riverpod state, UI-facing orchestration, and screen/session state
  - `presentation/` = widgets, screens, layout, and interaction rendering
- This is intentionally an incremental MVVM setup, not a framework-heavy rewrite.
  - Riverpod remains the state tool.
  - Repositories remain the data boundary.
  - Widgets still own local ephemeral UI state when it is truly view-only.

### App bootstrap
- `lib/main.dart` initializes Flutter bindings, sets up database factory behavior for web and desktop, configures desktop window sizing, and launches the app inside a `ProviderScope`.
- Platform-only runtime work now goes through helper files under `lib/src/platform/` and platform-specific database executor helpers under `lib/src/services/` so web builds do not pull native `dart:io` / FFI code into the browser target.

### App shell and routing
- `lib/src/app.dart` is the main app entry inside Flutter.
- It wires Riverpod state into:
  - `GoRouter` auth-aware navigation
  - theme selection
  - locale selection
- Current registered routes are:
  - `/`
  - `/login`
  - `/home`
  - `/home/settings` (+ `/home/settings/advanced`, `/home/settings/legal`)
  - `/home/verse-of-the-day`
  - `/home/hymns/library`, `/home/hymns/repos`
  - `/home/hymns/<bookId>/<number>` (deep link; sets providers, redirects to `/home`)

### Main UI structure
- `lib/src/views/home/home_screen.dart` is the main authenticated shell.
- It provides a responsive layout:
  - bottom navigation on smaller screens
  - `NavigationRail` on wider screens
- The four primary tabs are (indexes are the `HomeTabs` constants in
  `home_navigation_view_model.dart` — never use bare numbers):
  - Home (YouVersion-style landing page: greeting, Verse of the Day card, Continue reading, shortcuts)
  - Bible
  - Hymns
  - Menu
- A tab definition can supply its own app-bar `titleWidget` and `actions`
  (the Hymns tab uses them for the book switcher, favorites, sort, library).
- The Bible tab also owns the app-bar actions for search/audio placeholders, translation selection, and Bible text size selection.

### Reader presentation structure
- The reader presentation layer now uses a coordinator-plus-parts layout instead of keeping the full screen implementation in one giant file.
- The reader presentation layer is now organized into subfolders by responsibility:
  - `lib/src/features/reader/presentation/reader_view/`
  - `lib/src/features/reader/presentation/reference_picker/`
- Each of those folders now also has a small local `README.md` so maintainers can quickly see file ownership without reconstructing it from imports and part directives.
- `reader_view/bible_viewer_tab.dart` is now the coordinating screen/state entry.
- Heavy reader responsibilities are split into focused part files under `reader_view/` for:
  - core state and selection behavior
  - rendering orchestration
  - document-mode rendering
  - annotation-sheet / span helpers
  - extracted widget sections
- The outer reader shell file was also cleaned up so the chapter-bar behavior and verse-selection actions now route through named methods instead of one large callback-heavy build block.
- The outer reader shell now uses a small snapshot model for watched state so `bible_viewer_tab.dart` reads more like screen composition and less like one long provider/spacing calculation block.
- Shared verse-card and chapter-support rendering now flow through common helpers in the reader rendering layer instead of maintaining separate near-duplicate implementations for current-chapter and continuous-chapter paths.
- The reference-picker UI lives under `reference_picker/` so:
  - `reference_picker/chapter_bar.dart` owns the chapter bar
  - `reference_picker/reference_picker_screen.dart` owns the main picker screen
  - `reference_picker/reference_screen.dart` owns the separate references screen
- Desktop/web style verse-range selection now exists only inside the Bible viewer. `Shift+Click` extends selection from a local reader anchor verse, but this behavior is intentionally scoped to `reader_view/` and should not be copied into reference pickers, editors, or future split-view note/document panes without an explicit product decision.
- Source-study metadata in the verse details sheet such as `Strong's`, lemma,
  morphology, and quote-speaker values is controlled by the reader setting
  `Show Source Details` and is intentionally off by default for cleaner reading.
- Strong's-tagged words get an underline, accent colour and medium weight
  while `Highlight Strong's Words` is on (stored as
  `reader_underline_word_metadata`, on by default since the lookup landed;
  a saved "off" is kept). One switch, applied by `_SpanStyle`
  (`reader_view/bible_viewer_tab_span_style.dart`) in both the reader and the
  verse details sheet. "Tagged" is read from the span's Strong's metadata, so
  tagged red-letter, poetry and divine-name words count too.
- Strong's lookup (`lib/src/features/strongs/`, data layer ported from
  Atrion's fork): long press (touch) or right-click (mouse) on a tagged word
  opens its sheet (with the verse's other tagged words as chips to switch
  to); resting the mouse on it shows a tooltip; a plain tap still selects the
  verse. The gestures are routed by `_ReaderParagraphText`
  (no recognizers on word spans, for accessibility performance) and
  `ReaderInlineLookup` (`reader_view/reader_inline_lookup.dart`), built for
  more `ReaderInlineTarget` kinds later (footnote markers). The bundled
  dictionary is `assets/strongs/strongs_lexicon.json.gz` (public domain,
  OpenScriptures e-texts, `tool/strongs/build_strongs_lexicon.py`), with
  STEPBible's senses for each number merged in from
  `assets/strongs/stepbible_brief_lexicon.json.gz` (CC BY 4.0,
  `tool/strongs/build_stepbible_lexicon.py`: modern glosses for Hebrew and
  Greek, Abbott-Smith meanings for Greek; TBESH's Hebrew meanings are Online
  Bible's copyrighted Abridged BDB and are deliberately left out). On first
  use both are copied, off the UI thread, into a database of their own
  (`StrongsDatabaseLexicon`: `strongs.sqlite`, IndexedDB `basic_bible_strongs`
  on web), again only when the bundled files change; each lookup reads one
  row, so the dictionary is not held in memory (decoded into Dart maps it
  took about 18 MB). `Find all verses` / `H430` in Bible search use
  `TranslationDatabase.searchStrongs`. Lookups work for every translation
  whose file tags words; only the KJV's tags are hand-made, other eBible
  texts were aligned automatically and contain mistakes.
- Strong's meanings in the app's language (`strongs/data/strongs_meanings.dart`):
  Spanish, French and Chinese (simplified) get the United Bible Societies'
  open dictionaries (CC BY-SA 4.0; glosses and a short definition per
  meaning, `tool/strongs/build_ubs_meanings.py`), German gets STEPBible's
  glosses machine-translated (`tool/strongs/stepbible_glosses_de.tsv`, built
  by `tool/strongs/build_translated_glosses.py`; the sheet says so). The
  files are not bundled: they live in `strongs/` of the public bible-data
  repository (so this one can be private) and are downloaded from a fixed
  commit the first time a word is looked up in that language, checked against the size and SHA-256 in
  `strongs_meanings_manifest.dart` (written by
  `tool/strongs/write_meanings_manifest.py <bible-data commit>`: commit and
  push the files to bible-data first, then the manifest here), and imported into the dictionary
  database (`strongs_local_senses`, `strongs_gloss_translations`). Until a
  language's file has arrived, and offline, the meanings are STEPBible's
  English ones (`strongsMeaningsReadyProvider`, tried once per run). English
  needs no file. The Strong's definition and KJV renderings stay English in
  every language.

### Split view
- Split view (#84) runs a second `BibleViewerTab` (the same reader widget, not a copy) inside a child Riverpod scope, `splitPaneContainerProvider` in `reader/application/view_models/split_view_view_models.dart`. The pane gets its own translation, chapter and verse selection; settings, fonts and notes storage are shared.
- Riverpod 3.0.3 does not give the child scope its own copy of a derived provider the main reader already used, so derived providers are listed explicitly in `_derivedReaderProviders`. `test/features/reader/split_view_scoping_guard_test.dart` fails if one is missing.
- Screens and sheets the reader opens must wrap their builder in `inReaderScope(context, ...)` (`reader/presentation/reader_scope.dart`), or from the second pane they act on the main reader.
- Split view is offered in landscape or on screens 700px wide or more (`SplitReaderLayout.isAvailable`). A phone held upright hides the split button, and rotating upright hides split view without turning it off.
- On the desktop app each reader in split view opens its screens inside its own half; on phones, tablets and the web they open full page.
- Full details and maintenance rules: `lib/src/features/reader/presentation/split_view/README.md`.
- Continuous-scrolling rebuild rules (keep per-scroll and per-load work off the reader's `setState`): `lib/src/features/reader/presentation/reader_view/README.md` and `docs/READER_STATE_MEMORY.md`.

This split is a structural maintenance improvement, not a feature change. Treat the current priority as regression confidence, not more reader-surface expansion.

### Bible state and loading
- Reader-facing state is now split into explicit ViewModel files under `lib/src/features/reader/application/view_models/`.
- The main reader ViewModel groups are:
  - `reader_session_view_models.dart`
    - selected translation
    - current Bible reference
  - `reader_preferences_view_models.dart`
    - layout mode
    - continuous scrolling
    - intro/selector visibility preferences
  - `bible_library_view_models.dart`
    - repository provider
    - available translations
    - shell/full Bible loading
  - `current_chapter_view_model.dart`
    - chapter hydration on demand
- Translation and reference state are persisted with `SharedPreferences`.
- Session-only remote reads are the exception: when a translation is opened
  from the remote catalog without downloading, the current translation is moved
  into memory for the current run only and is intentionally not written back to
  `SharedPreferences`.
- Bible content loading is exposed through Riverpod state notifiers and `AsyncValue`.

### Feature-by-feature MVVM map
- `lib/src/features/home/`
  - `application/view_models/home_navigation_view_model.dart`
  - `presentation/home_screen.dart`
- `lib/src/features/settings/`
  - `application/view_models/app_launch_preferences_view_models.dart`
  - `application/view_models/reader_display_preferences_view_models.dart`
  - `presentation/settings_screen.dart`
  - `presentation/advanced_settings_screen.dart`
- `lib/src/features/annotations/`
  - `models/user_annotations.dart`
  - `data/user_annotation_repository.dart`
  - `application/view_models/annotation_data_view_models.dart`
  - `application/view_models/annotation_selection_view_models.dart`
  - `presentation/notes_screen.dart`
  - `presentation/note_editor_screen.dart`
- `lib/src/features/reader/`
  - `application/view_models/` for reader/session/loading state
  - `presentation/reader_view/` for the reading surface
  - `presentation/reference_picker/` for reference selection flows

### Permanent architecture rule
- If a change affects what the user sees or taps, start in `presentation/`.
- If a change affects screen state, selection, loading, or UI orchestration, place it in `application/view_models/`.
- If a change affects storage, parsing, persistence, or integration boundaries, place it in `data/` or `services/`.
- If a type needs to survive across layers, make it a model instead of hiding it inside a widget or repository.
- Avoid adding fresh business logic directly into screens when the same logic could be tested as a ViewModel or repository method.

### Anti-drift rules for future AI work
- Treat the MVVM-style feature layout as the default architecture for all new work.
- Do not recreate old top-level feature provider files under `application/`.
  - Add the real implementation under `application/view_models/`.
  - Import the concrete `view_models/` file directly.
- Do not add repository or persistence logic directly inside widgets or screens.
- Do not add parser/content-source concerns into personal-annotation code paths.
- Before creating a new file, first check whether the code belongs in an existing feature folder under:
  - `models/`
  - `data/`
  - `application/view_models/`
  - `presentation/`

### Large-file guardrails
- Prefer splitting by responsibility before a file becomes hard to scan.
- File-length rubric:
  - `0-200` lines: excellent
    - Keep doing what you're doing.
  - `200-500` lines: acceptable
    - Monitor for complexity; consider extracting widgets.
  - `500-1000` lines: heavy
    - Refactor immediately. Split logic from UI.
  - `1000+` lines: critical
    - Treat this as a God Object. It is likely difficult to test or maintain safely.
- Split by ownership, not arbitrarily.
  - Good splits:
    - screen widget vs reusable child widgets
    - rendering helpers vs state orchestration
    - repository vs mapper/serializer helpers
    - session state vs preferences vs derived UI state
  - Bad splits:
    - one file per tiny helper with no clear ownership
    - moving code into random `utils` files just to reduce line count
- If a widget file has multiple major `switch` branches, multiple modal/sheet builders, and multiple long callbacks, that is usually a signal to extract subwidgets or view-model helpers.
- If a provider file starts owning unrelated concerns, split it into focused `view_models/` files instead of creating another "god provider" file.

### Review checklist for maintainers and AI
- Ask:
  - Does this code live in the right layer?
  - Would this logic be easier to test outside the widget tree?
  - Did this change make an existing file meaningfully harder to re-enter later?
  - Should this be a new focused file rather than another section in a large one?
- If the answer is "yes" to the last two questions, split the file before continuing feature work.

### Bible repository and parsing
- `lib/src/repositories/app_bible_repository.dart` is the main repository for Bible data.
- It can:
  - load Bible content from bundled assets
  - merge bundled translations with a GitHub-hosted remote translation catalog
  - download Bible content from GitHub
  - open supported remote XML translations in a session-only mode without persisting them locally
  - parse Bible files with `bible_parser_flutter`
  - cache parsed data through the app database layer
- Parsing is offloaded with `compute(...)` so large Bible files do not block the UI thread.
- Persisted remote downloads now prefer catalog `sqlite` artifacts when the
  current platform can install raw SQLite files directly. Session-only reads
  currently support XML-family artifacts (`usfx`, `osis`, `zefania`) only.
- Manual import now explicitly recognizes future `usfm` / `.zip` inputs and
  returns clear "not connected yet" errors instead of pretending they are XML.

### Hymns (`lib/src/features/hymns/`)
- Two accepted JSON formats, both read by `parseHymnalBytes` (in `compute()`):
  the legacy bare array of `{id, title, author, meter, tuneName, verses,
  chorus, addedChorus}`, and "hymnal" v1 `{format, schemaVersion, book, hymns}`
  whose `book` block carries publisher/copyright/permission text. Format
  details: `tool/hymnals/README.md`.
- Bundled books are **built, not hand-edited**: `tool/hymnals/build_hymnal.dart`
  turns `tool/hymnals/sources/*.json` + `<id>.meta.json` + `<id>.overrides.json`
  into `assets/hymnals/<id>.json.gz`. `bundled_hymnals_test.dart` is the release
  gate for the legal text (fails while `TODO_` placeholders remain).
- **Hymn text never goes in this public repo.** `tool/hymnals/sources` is a
  submodule of the private `PopGTN/basic_bible_hymnals`; built assets are
  gitignored and made by `make hymnals` (also run by `make deploy`). Without
  the submodule the app lists no bundled books (asset-manifest check in
  `HymnalRepository`) and the bundled tests skip. Setup, editing workflow,
  CI and safety rules: `docs/hymnal_sources_setup.md`.
- Imported/downloaded books live in a separate drift DB (`hymnals.sqlite`,
  IndexedDB `basic_bible_hymnals` on web) opened with plain SQL — no codegen,
  and `AppDatabase` migrations are untouched. Favorites and display settings
  are SharedPreferences.
- All Hymns tab state is in providers (`hymnal_view_models.dart`) because the
  home shell rebuilds tabs on every switch. `hymnResultsProvider` is a sync
  derived provider; search is a linear scan over a prebuilt normalized index.
- `hymn_layout.dart` is the single place chorus placement is decided; screen,
  copy, share and print all use it, and plain text always ends with
  `hymnCreditLines` (copyright must travel with copied hymns).
- Repositories (F-Droid style, `content_repo_service.dart`): index format
  `{"format": "basic-bible-repo", "repo": {...}, "hymnals": [...],
  "withdrawn": [...], "bibles": []}`. The official repo can be disabled, not
  removed; third-party repos need the disclaimer accepted; `withdrawn` ids are
  deleted from devices on refresh (takedown kill-switch). `bibles` is reserved
  for a later branch.
- Downloads use `lib/src/services/verified_download.dart` (https only, size
  cap, SHA-256), shared with Bible translation downloads.

### Database layer
- `lib/src/services/app_database.dart` defines the Drift-backed storage layer.
- It stores parsed Bible data as books, chapters, and verses.
- The repository reads from and writes to this layer for caching-oriented workflows.
- It also stores personal annotations in dedicated user-annotation tables separate from parser-originated footnotes/references.

### Personal annotations
- The personal annotations feature lives under `lib/src/features/annotations/`.
- It is intentionally separate from parser-provided footnotes and cross-references.
- The current model supports:
  - standalone highlights
  - standalone notes
  - notes with connected highlight colors
  - extra linked verses with saved translation metadata
- The first version is whole-verse only; partial-verse anchors are future work.

## Important Implementation Caveats

### Translation asset lookup mismatch
- The repository looks for local files using patterns like `assets/bible/$translationId.$ext`.
- Current bundled files use names such as:
  - `eng-kjv2006_usfx.xml`
  - `eng-web.usfx.xml`
  - `asv_osis.xml`
- Because the IDs in code are `kjv`, `web`, and `asv`, local lookup may miss bundled assets and fall back to download behavior.

### Web storage
- Non-web platforms use a file-backed SQLite path.
- Web translation databases are persisted in IndexedDB through drift's legacy
  `WebDatabase` (`translation_database_executor_web.dart`); a parsed or
  downloaded Bible survives a page reload. That drift API is deprecated in
  favour of `package:drift/wasm.dart`.

### Concurrent-load dedup
- `AppBibleRepository` shares one in-progress load/download/session-read per
  translation through `InFlightRequests`. Do not hand-roll
  `map.putIfAbsent(id, () => f.whenComplete(() => map.remove(id)))`: the arrow
  returns the stored future, so it waits on itself forever (issues #52/#91).
- Personal annotations on web still depend on the current web database path and
  should be treated separately from Bible-content loading behavior.

### Menu routes outpace registered routes
- Most placeholder menu routes still go through `/coming-soon/...`.
- `Notes` is now a real route and should be treated as a live feature, not a placeholder.
- Future navigation work should verify route registration before assuming a destination exists.

### Mixed old and new code structure
- The main app architecture lives under `lib/src/`.
- There is also older or non-core code in root-level files such as:
  - `lib/TodoModal.dart`
  - `lib/providerTodo.dart`
  - `lib/todo_repository.dart`
- Treat these as legacy or unrelated unless a task clearly requires them.

## Preferred Working Model
- Treat `lib/src/` as the primary application code.
- Use `README.md` for roadmap intent, but validate current behavior against the actual code before making changes.
- Verify route, provider, and storage assumptions before extending features.
- Keep the app functioning as a simple Bible reader first; add roadmap features in layers rather than assuming the scaffolding is already complete.
- When touching Bible loading or caching, check both the translation ID flow and the real persistence behavior.
- When touching notes/highlights, keep personal annotations separate from parser content at every layer.
- When touching the reader, prefer extending the split presentation files by responsibility instead of growing `bible_viewer_tab.dart` back into a giant mixed-responsibility file.
- When re-entering the reader after time away, start with the local `README.md` files under `lib/src/features/reader/presentation/` before diving into the implementation files.

## Plain-Language Note On Bible Formatting
Supporting Bible formatting from USFX, OSIS, and Zefania does not mean "just read the XML and save one string per verse."

The safer long-term approach is:
- parse the source file
- convert it into one shared app model
- save plain verse text for search and simple fallback display
- also save structured formatting data for real rendering

That structured data is where features such as these should live:
- footnotes
- cross-references
- red-letter text / words of Jesus
- poetry and quote indentation
- translator-added words
- word-level metadata such as Strong's numbers

In plain terms:
- raw XML is the import format
- normalized local database rows are the app's runtime format
- plain text is for search and simple reading
- structured spans/notes/references are for faithful display

If the app stores only flattened verse text, it loses too much meaning and later formatting features become much harder to build correctly.

## Plain-Language Note On Introductions And Book Lists
The parser can already give you the list of books. In practice, that comes from the parser's `books` stream, which yields each parsed Bible book one at a time.

What it does **not** preserve well yet is the non-verse content around those books, such as:
- Bible prefaces
- book introductions
- TOC labels
- canonical titles and headings
- other front matter that appears before normal chapter/verse text

This matters because some real Bible XML files already include that content. For example:
- the WEB USFX file includes a `FRT` preface book and TOC/title data
- USFX files include tags such as `h` and `toc`
- OSIS files often include `title` and other section/front-matter elements

So the short version is:
- yes, the parser can already produce the list of books
- no, it does not yet treat introductions and front matter as first-class content

If the app should eventually show introductions, then the parser and app model need to keep that content instead of dropping everything that is not a normal verse.

## Long-Term Fidelity Goal
The long-term goal for this project is not just "parse enough to show chapters and verses."

The stronger goal is:
- support as much meaningful content from USFX, OSIS, and Zefania as the app can safely model
- normalize that content into one shared internal representation
- store enough structure locally so future reader and study features do not need the source XML to be reparsed every time

In practical terms, that means the project should eventually support:
- books, chapters, and verses
- introductions and front matter
- section titles and navigation labels
- footnotes and cross-references
- red-letter text
- poetry and quote structure
- translator-added words
- word-level metadata where useful

It does **not** mean every raw source tag must be exposed directly to the UI.
The senior-developer approach is to map source-specific XML into shared app concepts first, then render those shared concepts in the app.

## Phase 1 Spec: Shared Model Before Full Fidelity
Before adding more parser features, the project should define one shared model that both the parser package and the app can understand.

Phase 1 is **not** "support every XML feature yet."
Phase 1 is:
- define the canonical app/parser model
- keep current plain-text reading working
- make room for richer metadata without redesigning storage again

### Phase 1 Goal
Create a shared data model that can support:
- plain verse text
- structured inline spans
- footnotes
- cross-references
- introductions and front matter
- section titles / TOC labels

### Phase 1 Non-Goals
These can come later after the model is stable:
- rendering every style in the UI
- lossless round-trip export of every source tag
- exposing raw XML tags directly to widgets

### Canonical Model Direction
The current model is too small because it mainly assumes:
- `Book`
- `Chapter`
- `Verse`

Phase 1 should move toward these shared concepts:

- `BibleDocument`
  - translation-level metadata
  - optional Bible-level introduction / preface blocks
  - list of parsed books
- `BibleBook`
  - id
  - number
  - title
  - short title / TOC labels
  - optional book introduction blocks
  - chapters
- `BibleChapter`
  - chapter number
  - optional structured blocks that belong at chapter level
  - verses
- `BibleVerse`
  - verse number
  - `plainText`
  - `spans`
  - `footnotes`
  - `references`

### Structured Types To Add
These names can change, but the concepts should exist.

- `VerseSpan`
  - `text`
  - `kind`
  - optional metadata

Suggested `kind` values:
- normal
- wordsOfJesus
- translatorAddition
- quote
- poetry
- word

- `Footnote`
  - marker / caller
  - optional label
  - text or structured content
  - optional nested references

- `CrossReference`
  - label text
  - normalized target if available

- `DocumentBlock`
  - kind
  - text or structured inline content
  - optional level / metadata

Suggested `DocumentBlock` uses:
- preface paragraph
- book introduction paragraph
- heading
- TOC/title label
- poetry block

### Storage Direction For Phase 1
Do not store only one flattened verse string.

Phase 1 storage should keep:
- plain text for fast search
- structured metadata for richer rendering later

Senior-friendly storage direction:
- keep normalized book/chapter/verse rows
- add JSON columns or related tables for:
  - spans
  - footnotes
  - references
  - introduction/front-matter blocks

For this project, JSON-backed columns are acceptable in Phase 1 if they reduce migration complexity.
The key requirement is: do not force another full schema redesign before richer reader features can be built.

### Parser Rollout Order
Implement in this order:
1. shared model in `bible_parser_flutter`
2. app-side matching model/storage changes in `basic_bible`
3. USFX support first
4. OSIS support second
5. Zefania support third

Why this order:
- USFX already has partial notes/reference support and matches local app assets well
- OSIS has important red-letter/title semantics
- Zefania should follow once the canonical model is stable

### Phase 1 Acceptance Criteria
Phase 1 is complete when:
- parser and app agree on one richer shared model
- plain-text reading still works
- footnotes, references, and introduction/front-matter content can be preserved in parsed output
- storage can retain that richer output locally
- the next parser enhancements can be added without redesigning the model again

### Beginner Summary
Phase 1 means:
- stop thinking "a verse is just one string"
- start thinking "a verse is text plus structured meaning"
- build the data model first
- then teach each parser format how to fill that model
- then render it in the app

## Practical Starting Points
- Start with `lib/main.dart` and `lib/src/app.dart` to understand app startup and routing.
- Move next to `lib/src/views/home/home_screen.dart` to understand the main shell.
- For Bible-reader work, inspect:
  - `lib/src/providers/bible_provider.dart`
  - `lib/src/repositories/app_bible_repository.dart`
  - `lib/src/services/app_database.dart`
- For feature/status questions, prefer repo truth over the README checklist.
- For execution tracking, update `TODO_STATUS.md` in the same commit or task that changes project behavior.
