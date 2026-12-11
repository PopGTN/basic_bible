// Guards "Add to Note" from the reader's verse selection bar, end to end:
// select a verse, tap "Add to Note", pick an existing note, land on that
// note's details with the verse added, and go back to the reader with the
// selection cleared.

import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/annotations/application/view_models/annotation_data_view_models.dart';
import 'package:basic_bible/src/features/annotations/models/user_annotations.dart';
import 'package:basic_bible/src/features/library/data/app_bible_repository.dart';
import 'package:basic_bible/src/features/library/data/remote_translation_catalog_service.dart';
import 'package:basic_bible/src/features/reader/application/view_models/bible_library_view_models.dart';
import 'package:basic_bible/src/features/reader/application/view_models/current_chapter_view_model.dart';
import 'package:basic_bible/src/features/reader/presentation/reader_view/bible_viewer_tab.dart';
import 'package:basic_bible/src/models/bible_models.dart';
import 'package:basic_bible/src/services/app_database.dart';
import 'package:basic_bible/src/services/shared_preferences_provider.dart';
import 'package:basic_bible/src/services/translation_database_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../annotations/in_memory_annotation_repository.dart';

BibleChapter _chapter(int number) => BibleChapter(
  number: number,
  verses: [
    for (var v = 1; v <= 6; v++)
      BibleVerse(number: v, text: 'Chapter $number verse $v marker.'),
  ],
);

BibleBook _book({required bool withVerses}) => BibleBook(
  id: 'PSA',
  name: 'Psalms',
  shortName: 'Psalms',
  bookNumber: 19,
  chapters: [
    for (var c = 1; c <= 5; c++)
      withVerses ? _chapter(c) : BibleChapter(number: c),
  ],
);

class _Unused {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _UnusedDatabase extends _Unused implements AppDatabase {}

class _UnusedManager extends _Unused implements TranslationDatabaseManager {}

class _UnusedCatalog extends _Unused
    implements RemoteTranslationCatalogService {}

/// Every chapter already "loaded", so the reader never reaches storage.
class _InMemoryBibleRepository extends AppBibleRepository {
  _InMemoryBibleRepository()
    : super(_UnusedDatabase(), _UnusedManager(), _UnusedCatalog());

  final _loaded = [_book(withVerses: true)];

  @override
  List<BibleBook>? peekLoadedTranslation(String translationId) => _loaded;
}

const _kjv = BibleTranslation(
  id: 'kjv',
  name: 'King James Version',
  language: 'en',
  description: '',
);

Finder _verse(int chapter, int verse) => find.textContaining(
  'Chapter $chapter verse $verse marker.',
  findRichText: true,
);

void main() {
  testWidgets('adds the selected verse to an existing note', (tester) async {
    tester.view.physicalSize = const Size(600, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({
      'bible_translation': 'kjv',
      'bible_book': 'PSA',
      'bible_chapter': 3,
      'reader_layout_mode': 'verseList',
      'reader_continuous_scrolling': false,
    });
    final prefs = await SharedPreferences.getInstance();
    final notes = InMemoryAnnotationRepository([
      UserAnnotation(
        type: UserAnnotationType.note,
        primaryVerse: const AnnotationVerseLink(
          bookId: 'PSA',
          chapter: 1,
          verse: 1,
          translationId: 'kjv',
          translationName: 'King James Version',
        ),
        noteText: 'Blessed is the man',
        createdAt: DateTime(2026, 1, 1),
        updatedAt: DateTime(2026, 1, 1),
      ),
    ]);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          readableBibleBooksProvider.overrideWithValue(
            AsyncValue.data([_book(withVerses: false)]),
          ),
          bibleRepositoryProvider.overrideWithValue(_InMemoryBibleRepository()),
          currentChapterProvider.overrideWith((ref) async => _chapter(3)),
          userAnnotationRepositoryProvider.overrideWithValue(notes),
          availableTranslationsProvider.overrideWith((ref) async => [_kjv]),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: Scaffold(
            body: BibleViewerTab(
              showBottomNav: () {},
              hideBottomNav: () {},
              showAppBar: () {},
              hideAppBar: () {},
              isSmallDevice: true,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Select verse 2.
    final verse = tester.getRect(_verse(3, 2));
    await tester.tapAt(Offset(verse.left + 60, verse.top + 8));
    await tester.pumpAndSettle();

    final addToNote = find.widgetWithText(OutlinedButton, 'Add to Note');
    expect(addToNote, findsOneWidget);
    expect(find.byTooltip('Add to an existing note'), findsOneWidget);

    await tester.tap(addToNote);
    await tester.pumpAndSettle();

    // The picker: what is being added, and the user's notes.
    expect(find.text('Psalms 3:2 · King James Version'), findsOneWidget);
    expect(find.text('Blessed is the man'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Add'));
    await tester.pumpAndSettle();

    // The note's details, with the verse now on it.
    expect(find.text('Note Details'), findsOneWidget);
    expect(find.text('Psalms 3:2'), findsOneWidget);
    final saved = await notes.getAnnotationById(1);
    expect(saved!.linkedVerses.single.reference.verse, 2);
    expect(saved.linkedVerses.single.translationId, 'kjv');

    // Back returns to the reader, its selection cleared.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(_verse(3, 2), findsOneWidget);
    expect(find.text('Note Details'), findsNothing);
    expect(addToNote, findsNothing, reason: 'selection bar closed');
  });
}
