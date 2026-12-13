// The verse details sheet and a verse's Strong's-tagged words:
// - with "Highlight Strong's Words" (on by default) each tagged word is
//   underlined on its own, as in the reader, so neighbouring words don't run
//   together into one long underline;
// - "Source details" doesn't list Strong's numbers (a long press or
//   right-click on a word opens its entry); lemmas and morphology stay.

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

BibleVerseSpan _word(String text, String strongs, {String? lemma}) =>
    BibleVerseSpan(
      text: text,
      kind: BibleVerseSpanKind.word,
      metadata: {'strongs': strongs, 'lemma': ?lemma},
    );

final _chapter = BibleChapter(
  number: 1,
  verses: [
    BibleVerse(
      number: 1,
      text: 'In the beginning God created',
      spans: [
        const BibleVerseSpan(text: 'In the'),
        _word('beginning', 'H7225'),
        _word('God', 'H0430'),
        _word('created', 'H1254'),
      ],
      // A footnote, so the verse has its details button.
      footnotes: const [BibleFootnote(text: 'Or, first', marker: 'a')],
    ),
  ],
);

/// The same verse, with a lemma on its first tagged word.
final _chapterWithLemma = BibleChapter(
  number: 1,
  verses: [
    BibleVerse(
      number: 1,
      text: 'In the beginning God',
      spans: [
        const BibleVerseSpan(text: 'In the'),
        _word('beginning', 'H7225', lemma: 'reshith'),
        _word('God', 'H0430'),
      ],
      footnotes: const [BibleFootnote(text: 'Or, first', marker: 'a')],
    ),
  ],
);

Future<void> _pumpReader(
  WidgetTester tester, {
  BibleChapter? chapter,
  Map<String, Object> prefs = const {},
}) async {
  final shown = chapter ?? _chapter;
  SharedPreferences.setMockInitialValues({
    'bible_translation': 'kjv',
    'bible_book': 'GEN',
    'bible_chapter': 1,
    ...prefs,
  });
  final sharedPreferences = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(sharedPreferences),
        readableBibleBooksProvider.overrideWithValue(
          AsyncValue.data([
            BibleBook(
              id: 'GEN',
              name: 'Genesis',
              shortName: 'GEN',
              bookNumber: 1,
              chapters: [shown],
            ),
          ]),
        ),
        currentChapterProvider.overrideWith((ref) async => shown),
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
  testWidgets('tagged words are underlined one by one in the verse details', (
    tester,
  ) async {
    await _pumpReader(tester);
    await tester.tap(find.byIcon(Icons.notes_outlined).first);
    await tester.pumpAndSettle();

    final verseText = tester.widget<RichText>(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is RichText &&
              widget.text.toPlainText().contains('beginning God'),
        ),
      ),
    );
    final spans = <TextSpan>[];
    verseText.text.visitChildren((span) {
      if (span is TextSpan && span.text != null) spans.add(span);
      return true;
    });

    for (final word in ['beginning', 'God', 'created']) {
      final index = spans.indexWhere((span) => span.text == word);
      expect(index, greaterThan(0), reason: '"$word" is a span of its own');
      expect(spans[index].style?.decoration, TextDecoration.underline);
      expect(spans[index - 1].text, ' ', reason: 'the space before "$word"');
      expect(spans[index - 1].style?.decoration, isNull);
    }
    expect(
      spans.firstWhere((span) => span.text == 'In the').style?.decoration,
      isNull,
    );
  });

  group('source details', () {
    const sourceDetailsOn = {'reader_show_source_details': true};

    Future<void> openDetails(WidgetTester tester) async {
      await tester.tap(find.byIcon(Icons.notes_outlined).first);
      await tester.pumpAndSettle();
    }

    testWidgets('lists the lemma but not the Strong\'s numbers', (
      tester,
    ) async {
      await _pumpReader(
        tester,
        chapter: _chapterWithLemma,
        prefs: sourceDetailsOn,
      );
      await openDetails(tester);

      expect(find.text('Source details'), findsOneWidget);
      expect(find.text('reshith'), findsOneWidget);
      expect(find.text("Strong's"), findsNothing);
      expect(find.text('H7225'), findsNothing);
      expect(find.text('H0430'), findsNothing);
    });

    testWidgets('is left out when the verse only has Strong\'s numbers', (
      tester,
    ) async {
      await _pumpReader(tester, prefs: sourceDetailsOn);
      await openDetails(tester);

      expect(find.text('Or, first'), findsOneWidget, reason: 'sheet is open');
      expect(find.text('Source details'), findsNothing);
      expect(find.text('H7225'), findsNothing);
    });
  });
}
