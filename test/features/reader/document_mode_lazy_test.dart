// Single-chapter document mode must build only the paragraphs near the
// screen. As one list item for the whole chapter, a long chapter (Psalm 119)
// was built and laid out in full when it opened (about 4x slower to open) and
// on every rebuild, which made scrolling stutter.

import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/annotations/application/view_models/annotation_data_view_models.dart';
import 'package:basic_bible/src/features/reader/application/view_models/bible_library_view_models.dart';
import 'package:basic_bible/src/features/reader/application/view_models/current_chapter_view_model.dart';
import 'package:basic_bible/src/features/reader/presentation/reader_view/bible_viewer_tab.dart';
import 'package:basic_bible/src/models/bible_models.dart';
import 'package:basic_bible/src/services/shared_preferences_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _verseCount = 176;
const _versesPerParagraph = 8;

String _verseText(int verse) =>
    'Verse $verse marker. ${List.filled(5, 'Blessed are the undefiled in the way').join(', ')}.';

final _chapter = BibleChapter(
  number: 119,
  verses: [
    for (var v = 1; v <= _verseCount; v++)
      BibleVerse(number: v, text: _verseText(v)),
  ],
  blocks: [
    for (var v = 1; v <= _verseCount; v += _versesPerParagraph)
      BibleDocumentBlock(
        kind: BibleDocumentBlockKind.paragraph,
        text: ' ',
        metadata: {'beforeVerse': '$v'},
      ),
  ],
);

final _books = [
  BibleBook(
    id: 'PSA',
    name: 'Psalms',
    shortName: 'PSA',
    bookNumber: 19,
    chapters: [
      for (var c = 1; c <= 150; c++)
        c == 119 ? _chapter : BibleChapter(number: c),
    ],
  ),
];

Finder _verseMarker(int verse) =>
    find.textContaining('Verse $verse marker.', findRichText: true);

Future<void> _pumpDocumentReader(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({
    'bible_translation': 'kjv',
    'bible_book': 'PSA',
    'bible_chapter': 119,
    'reader_layout_mode': 'document',
  });
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        readableBibleBooksProvider.overrideWithValue(AsyncValue.data(_books)),
        currentChapterProvider.overrideWith((ref) async => _chapter),
        userAnnotationsProvider.overrideWith((ref) => Stream.value(const [])),
        availableTranslationsProvider.overrideWith((ref) async => const []),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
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
}

void main() {
  testWidgets('opens with only the first paragraphs built', (tester) async {
    await _pumpDocumentReader(tester);

    expect(_verseMarker(1), findsOneWidget);
    expect(
      _verseMarker(_verseCount),
      findsNothing,
      reason: 'the last paragraph was built while far off screen',
    );
  });

  testWidgets('builds later paragraphs as they scroll into view', (
    tester,
  ) async {
    await _pumpDocumentReader(tester);

    await tester.scrollUntilVisible(
      _verseMarker(_verseCount),
      2000,
      scrollable: find.byType(Scrollable).first,
    );

    expect(_verseMarker(_verseCount), findsOneWidget);
    expect(
      _verseMarker(1),
      findsNothing,
      reason: 'the first paragraph should be released once far off screen',
    );
  });
}
