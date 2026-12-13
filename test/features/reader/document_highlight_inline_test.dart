// Guards #43: in document mode a verse highlight is painted as the
// background of each text span, so widgets sitting inline in the verse
// (its number, footnote/cross-reference marker letters, and the trailing
// note/footnote buttons) must carry that same background. Before the fix
// the markers and buttons stayed unlit boxes inside highlighted verses
// (Joshua 1 in the issue photo), breaking up the highlight.
//
// Verse 1 is highlighted; verse 2 is not. Both have a marker and a
// footnote button, so the lit/unlit pair can be compared directly.

import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/annotations/application/view_models/annotation_data_view_models.dart';
import 'package:basic_bible/src/features/annotations/models/user_annotations.dart';
import 'package:basic_bible/src/features/reader/application/view_models/bible_library_view_models.dart';
import 'package:basic_bible/src/features/reader/application/view_models/current_chapter_view_model.dart';
import 'package:basic_bible/src/features/reader/presentation/reader_view/bible_viewer_tab.dart';
import 'package:basic_bible/src/models/bible_models.dart';
import 'package:basic_bible/src/services/shared_preferences_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _highlightValue = 0xFF8BC34A;

/// The colour `_highlightColorForVerse` produces for a single highlight:
/// the saved colour at 0.24 alpha.
final _expectedHighlight = const Color(_highlightValue).withValues(alpha: 0.24);

final _highlight = UserAnnotation(
  type: UserAnnotationType.highlight,
  primaryVerse: const AnnotationVerseLink(
    bookId: 'JOS',
    chapter: 1,
    verse: 1,
    translationId: 'kjv',
    translationName: 'King James Version',
  ),
  highlightColorValue: _highlightValue,
  createdAt: DateTime(2026, 1, 1),
  updatedAt: DateTime(2026, 1, 1),
);

final _chapter = BibleChapter(
  number: 1,
  verses: [
    BibleVerse(
      number: 1,
      text: 'Alpha highlighted verse.',
      spans: const [
        BibleVerseSpan(
          text: 'Alpha highlighted verse.',
          metadata: {'footnoteMarkers': 'a'},
        ),
      ],
      footnotes: const [BibleFootnote(text: 'A footnote', marker: 'a')],
    ),
    BibleVerse(
      number: 2,
      text: 'Beta plain verse.',
      spans: const [
        BibleVerseSpan(
          text: 'Beta plain verse.',
          metadata: {'referenceMarkers': 'b'},
        ),
      ],
      crossReferences: const [
        BibleCrossReference(label: 'Gen 1:1', marker: 'b'),
      ],
    ),
    const BibleVerse(number: 3, text: 'Gamma third verse.'),
  ],
  blocks: const [
    BibleDocumentBlock(
      kind: BibleDocumentBlockKind.paragraph,
      text: '',
      metadata: {'beforeVerse': '1'},
    ),
  ],
);

Future<void> _pumpDocumentReader(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({
    'bible_translation': 'kjv',
    'bible_book': 'JOS',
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
              id: 'JOS',
              name: 'Joshua',
              shortName: 'JOS',
              bookNumber: 6,
              chapters: [_chapter],
            ),
          ]),
        ),
        currentChapterProvider.overrideWith((ref) async => _chapter),
        userAnnotationsProvider.overrideWith(
          (ref) => Stream.value([_highlight]),
        ),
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

/// The paragraph RichText holding [markerText].
Finder _paragraphWith(String markerText) => find.byWidgetPredicate(
  (widget) =>
      widget is RichText && widget.text.toPlainText().contains(markerText),
);

/// Colour painted behind the inline marker letter [marker].
Color? _markerColor(WidgetTester tester, String marker) {
  final container = tester.widget<Container>(
    find
        .ancestor(of: find.text(marker), matching: find.byType(Container))
        .first,
  );
  return container.color;
}

/// Colour painted behind/beside the [index]-th footnote button (the
/// notes icon): the container the document builder wraps it in.
Color? _buttonColor(WidgetTester tester, int index) {
  final buttons = find.byIcon(Icons.notes_outlined);
  final container = tester.widget<Container>(
    find
        .ancestor(of: buttons.at(index), matching: find.byType(Container))
        .first,
  );
  return container.color;
}

/// Background of [verseNumber]'s inline number selector box.
Color? _verseNumberColor(WidgetTester tester, int verseNumber) {
  final number = find.descendant(
    of: _paragraphWith('Alpha highlighted verse.'),
    matching: find.text('$verseNumber'),
  );
  final box = tester.widget<AnimatedContainer>(
    find.ancestor(of: number, matching: find.byType(AnimatedContainer)).first,
  );
  return (box.decoration as BoxDecoration?)?.color;
}

/// Background of the first text span of the verse containing [verseText].
Color? _textBackground(WidgetTester tester, String verseText) {
  Color? background;
  tester.widget<RichText>(_paragraphWith(verseText)).text.visitChildren((span) {
    if (span is TextSpan && (span.text?.contains(verseText) ?? false)) {
      background = span.style?.backgroundColor;
      return false;
    }
    return true;
  });
  return background;
}

void main() {
  testWidgets('highlighted verse lights its markers, number and buttons', (
    tester,
  ) async {
    await _pumpDocumentReader(tester);

    // The verse text itself is lit (the pre-existing behaviour).
    expect(
      _textBackground(tester, 'Alpha highlighted verse.'),
      _expectedHighlight,
    );
    expect(_textBackground(tester, 'Beta plain verse.'), isNull);

    // #43: the footnote marker letter inside the highlighted verse is
    // lit too, and the plain verse's reference marker is not.
    expect(_markerColor(tester, 'a'), _expectedHighlight);
    expect(_markerColor(tester, 'b'), isNull);

    // The verse number box carries the highlight, with no unlit gap
    // between it and the text.
    expect(_verseNumberColor(tester, 1), _expectedHighlight);
    expect(_verseNumberColor(tester, 2), isNull);

    // The trailing footnote buttons: lit for verse 1, plain for verse 2.
    expect(find.byIcon(Icons.notes_outlined), findsNWidgets(2));
    expect(_buttonColor(tester, 0), _expectedHighlight);
    expect(_buttonColor(tester, 1), isNull);
  });
}
