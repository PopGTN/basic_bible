// Issue #100: with a custom reader font, the sheets the reader opens must use
// it for the verse and footnote text only. Drives the real reader, because the sheets inherit
// theme and text style from whichever context opened them.

import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/annotations/application/view_models/annotation_data_view_models.dart';
import 'package:basic_bible/src/features/annotations/models/user_annotations.dart';
import 'package:basic_bible/src/features/reader/application/view_models/bible_library_view_models.dart';
import 'package:basic_bible/src/features/reader/application/view_models/current_chapter_view_model.dart';
import 'package:basic_bible/src/features/reader/presentation/reader_view/bible_viewer_tab.dart';
import 'package:basic_bible/src/features/settings/application/view_models/reader_font_view_models.dart';
import 'package:basic_bible/src/models/bible_models.dart';
import 'package:basic_bible/src/services/shared_preferences_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _family = 'TestReaderFont';
const _verseText = 'For God so loved the world';
const _noteText = 'My own note';

const _verse = BibleVerse(
  number: 1,
  text: _verseText,
  footnotes: [
    BibleFootnote(text: 'A footnote', marker: 'a'),
    // A note with an origin label, drawn as "1:1 Labelled note".
    BibleFootnote(
      text: 'Labelled note',
      marker: 'b',
      label: '1:1',
      bodyText: 'Labelled note',
    ),
  ],
);
const _chapter = BibleChapter(number: 1, verses: [_verse]);
const _books = [
  BibleBook(
    id: 'GEN',
    name: 'Genesis',
    shortName: 'GEN',
    bookNumber: 1,
    chapters: [_chapter],
  ),
];

final _note = UserAnnotation(
  id: 1,
  type: UserAnnotationType.note,
  primaryVerse: const AnnotationVerseLink(
    bookId: 'GEN',
    chapter: 1,
    verse: 1,
    translationId: 'kjv',
    translationName: 'King James Version',
  ),
  noteText: _noteText,
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
);

/// The font family each visible run of text containing [text] is drawn with.
Set<String?> _familiesOf(WidgetTester tester, String text, Finder within) {
  final families = <String?>{};
  final paragraphs = find.descendant(
    of: within,
    matching: find.byType(RichText),
  );
  for (final widget in tester.widgetList<RichText>(paragraphs)) {
    void visit(InlineSpan span, String? inherited) {
      if (span is! TextSpan) return;
      final family = span.style?.fontFamily ?? inherited;
      if (span.text?.contains(text) ?? false) families.add(family);
      for (final child in span.children ?? const <InlineSpan>[]) {
        visit(child, family);
      }
    }

    visit(widget.text, null);
  }
  return families;
}

Future<void> _pumpReader(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({
    'bible_translation': 'kjv',
    'bible_book': 'GEN',
    'bible_chapter': 1,
  });
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        readerFontFamilyProvider.overrideWithValue(_family),
        readableBibleBooksProvider.overrideWithValue(
          const AsyncValue.data(_books),
        ),
        currentChapterProvider.overrideWith((ref) async => _chapter),
        userAnnotationsProvider.overrideWith((ref) => Stream.value([_note])),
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
  testWidgets('verse details sheet: verse and footnote use the reader font', (
    tester,
  ) async {
    await _pumpReader(tester);
    await tester.tap(find.byIcon(Icons.notes_outlined).first);
    await tester.pumpAndSettle();
    final sheet = find.byType(BottomSheet);

    expect(_familiesOf(tester, _verseText, sheet), {_family});
    expect(_familiesOf(tester, 'Genesis 1:1', sheet), isNot(contains(_family)));
    expect(_familiesOf(tester, 'A footnote', sheet), {_family});
    expect(_familiesOf(tester, 'Labelled note', sheet), {_family});
    // The note's origin label is interface text, like the verse numbers.
    expect(_familiesOf(tester, '1:1', sheet), isNot(contains(_family)));
  });

  testWidgets('verse button tooltips keep the app font', (tester) async {
    await _pumpReader(tester);
    await tester.longPress(find.byIcon(Icons.sticky_note_2_outlined).first);
    await tester.pump(const Duration(seconds: 1));
    final families = _familiesOf(
      tester,
      'View personal notes',
      find.byType(MaterialApp),
    );
    expect(families, isNotEmpty);
    expect(families, isNot(contains(_family)));
  });

  testWidgets('notes sheet: only the verse uses the reader font', (
    tester,
  ) async {
    await _pumpReader(tester);
    await tester.tap(find.byIcon(Icons.sticky_note_2_outlined).first);
    await tester.pumpAndSettle();
    final sheet = find.byType(BottomSheet);

    expect(_familiesOf(tester, _verseText, sheet), {_family});
    for (final text in ['Genesis 1:1', _noteText, 'Saved Annotation']) {
      final families = _familiesOf(tester, text, sheet);
      expect(families, isNotEmpty, reason: text);
      expect(families, isNot(contains(_family)), reason: text);
    }
  });
}
