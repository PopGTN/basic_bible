// Guards how little the reader rebuilds on its two most frequent changes:
//
// * Tapping a verse rebuilds that verse (or its paragraph) and the selection
//   tray only. The reader used to watch the selection itself, so every tap
//   rebuilt every built verse (whole chapters in continuous mode) and the
//   shell with its chapter bar.
// * The app bar and tab bar collapsing or returning resize the reader every
//   frame of their animation. In continuous mode ScrollablePositionedList
//   rebuilds its items on every resize; the chapters must come back unchanged
//   instead of being rebuilt each frame.
//
// "Not rebuilt" is checked by widget identity: a verse that wasn't rebuilt
// still shows the very same RichText instance.

import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/annotations/application/view_models/annotation_data_view_models.dart';
import 'package:basic_bible/src/features/library/data/app_bible_repository.dart';
import 'package:basic_bible/src/features/library/data/remote_translation_catalog_service.dart';
import 'package:basic_bible/src/features/reader/application/view_models/bible_library_view_models.dart';
import 'package:basic_bible/src/features/reader/application/view_models/current_chapter_view_model.dart';
import 'package:basic_bible/src/features/reader/presentation/reader_view/bible_viewer_tab.dart';
import 'package:basic_bible/src/features/reader/presentation/reference_picker/chapter_bar.dart';
import 'package:basic_bible/src/models/bible_models.dart';
import 'package:basic_bible/src/services/app_database.dart';
import 'package:basic_bible/src/services/shared_preferences_provider.dart';
import 'package:basic_bible/src/services/translation_database_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _versesPerChapter = 20;
const _versesPerParagraph = 5;

BibleChapter _chapter(int number) => BibleChapter(
  number: number,
  verses: [
    for (var v = 1; v <= _versesPerChapter; v++)
      BibleVerse(number: v, text: 'Chapter $number verse $v marker.'),
  ],
  blocks: [
    for (var v = 1; v <= _versesPerChapter; v += _versesPerParagraph)
      BibleDocumentBlock(
        kind: BibleDocumentBlockKind.paragraph,
        text: ' ',
        metadata: {'beforeVerse': '$v'},
      ),
  ],
);

BibleBook _book({required bool withVerses}) => BibleBook(
  id: 'PSA',
  name: 'Psalms',
  shortName: 'PSA',
  bookNumber: 19,
  chapters: [
    for (var c = 1; c <= 10; c++)
      withVerses ? _chapter(c) : BibleChapter(number: c),
  ],
);

/// Inert storage for [_InMemoryRepository]: the reader never reaches it,
/// because every chapter is already "loaded".
class _Unused {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _UnusedDatabase extends _Unused implements AppDatabase {}

class _UnusedManager extends _Unused implements TranslationDatabaseManager {}

class _UnusedCatalog extends _Unused
    implements RemoteTranslationCatalogService {}

/// Serves the whole book from memory, for continuous mode. A subclass rather
/// than a fake: the continuous reader loads chapters through the
/// repository's extension methods (`loadChapterVerses`), which run the real
/// class's private cache lookups. Those find every chapter already loaded
/// here.
class _InMemoryRepository extends AppBibleRepository {
  _InMemoryRepository()
    : super(_UnusedDatabase(), _UnusedManager(), _UnusedCatalog());

  final _loaded = [_book(withVerses: true)];

  @override
  List<BibleBook>? peekLoadedTranslation(String translationId) => _loaded;
}

Finder _verse(int chapter, int verse) => find.textContaining(
  'Chapter $chapter verse $verse marker.',
  findRichText: true,
);

RichText _richText(WidgetTester tester, int chapter, int verse) =>
    tester.widget<RichText>(_verse(chapter, verse));

Future<void> _pumpReader(
  WidgetTester tester, {
  required String layout,
  bool continuous = false,
  ValueNotifier<double>? height,
}) async {
  SharedPreferences.setMockInitialValues({
    'bible_translation': 'kjv',
    'bible_book': 'PSA',
    'bible_chapter': 3,
    'reader_layout_mode': layout,
    'reader_continuous_scrolling': continuous,
  });
  final prefs = await SharedPreferences.getInstance();
  final reader = BibleViewerTab(
    showBottomNav: () {},
    hideBottomNav: () {},
    showAppBar: () {},
    hideAppBar: () {},
    isSmallDevice: true,
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        readableBibleBooksProvider.overrideWithValue(
          AsyncValue.data([_book(withVerses: false)]),
        ),
        bibleRepositoryProvider.overrideWithValue(_InMemoryRepository()),
        currentChapterProvider.overrideWith((ref) async => _chapter(3)),
        userAnnotationsProvider.overrideWith((ref) => Stream.value(const [])),
        availableTranslationsProvider.overrideWith((ref) async => const []),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: height == null
              ? reader
              : Align(
                  alignment: Alignment.topCenter,
                  child: ValueListenableBuilder<double>(
                    valueListenable: height,
                    builder: (context, value, child) =>
                        SizedBox(height: value, child: child),
                    child: reader,
                  ),
                ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tapVerse(WidgetTester tester, int chapter, int verse) async {
  final rect = tester.getRect(_verse(chapter, verse));
  // Near the top-left of the verse: on its first line, past the number.
  await tester.tapAt(Offset(rect.left + 60, rect.top + 8));
  await tester.pumpAndSettle();
}

/// Taps [verse]'s number in its document paragraph, as readers do.
Future<void> _tapVerseNumber(
  WidgetTester tester,
  int chapter,
  int verse,
) async {
  await tester.tap(
    find.descendant(of: _verse(chapter, verse), matching: find.text('$verse')),
  );
  await tester.pumpAndSettle();
}

/// The verse-list card's background, which selection tints.
Color? _cardColor(WidgetTester tester, int chapter, int verse) {
  final card = tester.widget<AnimatedContainer>(
    find
        .ancestor(
          of: _verse(chapter, verse),
          matching: find.byType(AnimatedContainer),
        )
        .first,
  );
  return (card.decoration as BoxDecoration?)?.color;
}

/// The background of [verse]'s text in its document paragraph.
Color? _textBackground(WidgetTester tester, int chapter, int verse) {
  Color? background;
  _richText(tester, chapter, verse).text.visitChildren((span) {
    if (span is TextSpan &&
        (span.text?.contains('Chapter $chapter verse $verse marker.') ??
            false)) {
      background = span.style?.backgroundColor;
      return false;
    }
    return true;
  });
  return background;
}

void main() {
  testWidgets('verse list: tapping a verse rebuilds that verse alone', (
    tester,
  ) async {
    await _pumpReader(tester, layout: 'verseList');
    final chapterBar = tester.widget(find.byType(ChapterBar));
    final before = {for (var v = 1; v <= 4; v++) v: _richText(tester, 3, v)};
    expect(_cardColor(tester, 3, 2), isNull);

    await _tapVerse(tester, 3, 2);

    expect(_cardColor(tester, 3, 2), isNotNull, reason: 'shown as selected');
    expect(_richText(tester, 3, 2), isNot(same(before[2])));
    for (final v in [1, 3, 4]) {
      expect(
        _richText(tester, 3, v),
        same(before[v]),
        reason: 'verse $v was rebuilt',
      );
    }
    expect(
      tester.widget(find.byType(ChapterBar)),
      same(chapterBar),
      reason: 'the reader shell and its chapter bar were rebuilt',
    );

    await _tapVerse(tester, 3, 2);
    expect(_cardColor(tester, 3, 2), isNull, reason: 'shown as deselected');
  });

  testWidgets('document: tapping a verse rebuilds its paragraph alone', (
    tester,
  ) async {
    await _pumpReader(tester, layout: 'document');
    final chapterBar = tester.widget(find.byType(ChapterBar));
    // Verses 1-5 share the first paragraph, 6-10 the second.
    final firstParagraph = _richText(tester, 3, 2);
    final secondParagraph = _richText(tester, 3, 7);
    expect(_textBackground(tester, 3, 2), isNull);

    await _tapVerseNumber(tester, 3, 2);

    expect(_textBackground(tester, 3, 2), isNotNull);
    expect(_textBackground(tester, 3, 3), isNull);
    expect(_richText(tester, 3, 2), isNot(same(firstParagraph)));
    expect(
      _richText(tester, 3, 7),
      same(secondParagraph),
      reason: 'a paragraph without the verse was rebuilt',
    );
    expect(tester.widget(find.byType(ChapterBar)), same(chapterBar));

    await _tapVerseNumber(tester, 3, 2);
    expect(_textBackground(tester, 3, 2), isNull);
  });

  testWidgets('continuous: the bars resizing the reader rebuild no chapter', (
    tester,
  ) async {
    final height = ValueNotifier<double>(500);
    addTearDown(height.dispose);
    await _pumpReader(
      tester,
      layout: 'verseList',
      continuous: true,
      height: height,
    );
    final before = {for (var v = 1; v <= 4; v++) v: _richText(tester, 3, v)};

    // The bars collapsing: the reader grows a little every frame.
    for (var h = 500.0; h <= 600; h += 10) {
      height.value = h;
      await tester.pump(const Duration(milliseconds: 16));
    }
    await tester.pumpAndSettle();

    for (var v = 1; v <= 4; v++) {
      expect(
        _richText(tester, 3, v),
        same(before[v]),
        reason: 'verse $v was rebuilt by a resize',
      );
    }
  });

  testWidgets('continuous: tapping a verse rebuilds that verse alone', (
    tester,
  ) async {
    await _pumpReader(tester, layout: 'verseList', continuous: true);
    final before = {for (var v = 1; v <= 4; v++) v: _richText(tester, 3, v)};

    await _tapVerse(tester, 3, 2);

    expect(_cardColor(tester, 3, 2), isNotNull);
    for (final v in [1, 3, 4]) {
      expect(
        _richText(tester, 3, v),
        same(before[v]),
        reason: 'verse $v was rebuilt',
      );
    }

    await _tapVerse(tester, 3, 2);
    expect(_cardColor(tester, 3, 2), isNull);
  });
}
