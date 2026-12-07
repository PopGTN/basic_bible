// Guards the fix for document mode stuttering on long paragraphs with an
// accessibility service on (TalkBack, or a password manager such as
// Bitwarden).
//
// Sources like the KJV split each verse into a span per word. When every word
// carried the verse's tap recognizer, Flutter gave every word its own
// accessibility node: KJV Luke 1's long paragraph had ~1,800 of them, all
// updated and sent to Android on every frame it crossed the screen edge. The
// paragraph now handles taps on verse text itself (_DocumentParagraphText),
// so each verse's text is a single node, and tapping any word still selects
// its verse.

import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/annotations/application/view_models/annotation_data_view_models.dart';
import 'package:basic_bible/src/features/annotations/application/view_models/annotation_selection_view_models.dart';
import 'package:basic_bible/src/features/reader/application/view_models/bible_library_view_models.dart';
import 'package:basic_bible/src/features/reader/application/view_models/current_chapter_view_model.dart';
import 'package:basic_bible/src/features/reader/presentation/reader_view/bible_viewer_tab.dart';
import 'package:basic_bible/src/models/bible_models.dart';
import 'package:basic_bible/src/services/shared_preferences_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _verseCount = 6;

List<String> _words(int verse) => [
  'Alpha$verse',
  'beta$verse',
  'gamma$verse',
  'delta$verse',
];

/// Word-per-span verses, like the KJV with Strong's numbers. Verses 1-6 form
/// one paragraph; 4-6 are a poetry group, which renders a line per verse.
final _chapter = BibleChapter(
  number: 1,
  verses: [
    for (var v = 1; v <= _verseCount; v++)
      BibleVerse(
        number: v,
        text: _words(v).join(' '),
        spans: [
          for (final word in _words(v))
            BibleVerseSpan(
              text: word,
              kind: BibleVerseSpanKind.word,
              metadata: const {'strongs': 'G0001'},
            ),
        ],
      ),
  ],
  blocks: const [
    BibleDocumentBlock(
      kind: BibleDocumentBlockKind.paragraph,
      text: '',
      metadata: {'beforeVerse': '1'},
    ),
    BibleDocumentBlock(
      kind: BibleDocumentBlockKind.poetry,
      text: '',
      metadata: {'beforeVerse': '4'},
    ),
  ],
);

Future<ProviderContainer> _pumpDocumentReader(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({
    'bible_translation': 'kjv',
    'bible_book': 'LUK',
    'bible_chapter': 1,
    'reader_layout_mode': 'document',
  });
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        readableBibleBooksProvider.overrideWithValue(
          AsyncValue.data([
            BibleBook(
              id: 'LUK',
              name: 'Luke',
              shortName: 'LUK',
              bookNumber: 42,
              chapters: [_chapter],
            ),
          ]),
        ),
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
  return ProviderScope.containerOf(tester.element(find.byType(BibleViewerTab)));
}

/// Every accessibility label in the tree.
List<String> _semanticsLabels(WidgetTester tester) {
  final labels = <String>[];
  void visit(SemanticsNode node) {
    if (node.label.isNotEmpty) labels.add(node.label);
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  visit(
    tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return labels;
}

/// The paragraph or poetry line whose text contains [word].
Finder _textWith(String word) => find.byWidgetPredicate(
  (widget) => widget is RichText && widget.text.toPlainText().contains(word),
);

/// Taps the middle of [word] inside its paragraph.
Future<void> _tapWord(WidgetTester tester, String word) async {
  final paragraph = tester.renderObject<RenderParagraph>(_textWith(word));
  final start = paragraph.text.toPlainText().indexOf(word);
  final box = paragraph
      .getBoxesForSelection(
        TextSelection(baseOffset: start, extentOffset: start + word.length),
      )
      .first
      .toRect();
  await tester.tapAt(paragraph.localToGlobal(box.center));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'each verse\'s text is one accessibility node, not one per word',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await _pumpDocumentReader(tester);

      final labels = _semanticsLabels(tester);
      for (var v = 1; v <= _verseCount; v++) {
        expect(
          labels.where((label) => label.contains('Alpha$v')).single,
          contains(_words(v).join(' ')),
          reason: 'verse $v\'s words should be read together',
        );
        expect(
          labels,
          isNot(contains('gamma$v')),
          reason: 'a word of verse $v has its own node',
        );
      }
      semantics.dispose();
    },
  );

  testWidgets('tapping any word of a paragraph verse selects that verse', (
    tester,
  ) async {
    final container = await _pumpDocumentReader(tester);

    await _tapWord(tester, 'gamma2');
    expect(container.read(selectedVersesProvider), [
      const BibleReference(bookId: 'LUK', chapter: 1, verse: 2),
    ]);

    await _tapWord(tester, 'delta2');
    expect(
      container.read(selectedVersesProvider),
      isEmpty,
      reason: 'a second tap on the verse deselects it',
    );

    await _tapWord(tester, 'Alpha3');
    expect(container.read(selectedVersesProvider), [
      const BibleReference(bookId: 'LUK', chapter: 1, verse: 3),
    ]);
  });

  testWidgets('tapping any word of a poetry line selects that verse', (
    tester,
  ) async {
    final container = await _pumpDocumentReader(tester);

    await _tapWord(tester, 'beta5');
    expect(container.read(selectedVersesProvider), [
      const BibleReference(bookId: 'LUK', chapter: 1, verse: 5),
    ]);
  });
}
