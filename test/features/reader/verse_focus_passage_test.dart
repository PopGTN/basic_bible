// "Open in Bible" on a passage (Mark 13:11-12 from a note, a shared link of
// a selection) must keep every verse of it bright. Only the first verse used
// to be emphasised, so the rest of the passage was dimmed with the chapter.

import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/annotations/application/view_models/annotation_data_view_models.dart';
import 'package:basic_bible/src/features/reader/application/view_models/bible_library_view_models.dart';
import 'package:basic_bible/src/features/reader/application/view_models/current_chapter_view_model.dart';
import 'package:basic_bible/src/features/reader/application/view_models/reader_session_view_models.dart';
import 'package:basic_bible/src/features/reader/presentation/reader_view/bible_viewer_tab.dart';
import 'package:basic_bible/src/models/bible_models.dart';
import 'package:basic_bible/src/services/shared_preferences_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

BibleChapter _chapter() => BibleChapter(
  number: 13,
  verses: [
    for (var v = 1; v <= 20; v++)
      BibleVerse(number: v, text: 'Mark verse $v marker.'),
  ],
);

BibleBook _book() => BibleBook(
  id: 'MRK',
  name: 'Mark',
  shortName: 'MRK',
  bookNumber: 41,
  chapters: [for (var c = 1; c <= 16; c++) BibleChapter(number: c)],
);

Future<ProviderContainer> _pumpReader(
  WidgetTester tester, {
  required String layout,
}) async {
  SharedPreferences.setMockInitialValues({
    'bible_translation': 'kjv',
    'bible_book': 'MRK',
    'bible_chapter': 13,
    'reader_layout_mode': layout,
    'reader_continuous_scrolling': false,
  });
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        readableBibleBooksProvider.overrideWithValue(
          AsyncValue.data([_book()]),
        ),
        currentChapterProvider.overrideWith((ref) async => _chapter()),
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

/// The colour [verse]'s text is drawn in: the nearest colour set on the
/// spans leading to it.
Color? _verseColor(WidgetTester tester, int verse) {
  final marker = 'Mark verse $verse marker.';
  final richText = tester.widget<RichText>(
    find.textContaining(marker, findRichText: true),
  );
  Color? find_(InlineSpan span, Color? inherited) {
    final color = span.style?.color ?? inherited;
    if (span is TextSpan) {
      if (span.text?.contains(marker) ?? false) return color;
      for (final child in span.children ?? const <InlineSpan>[]) {
        final found = find_(child, color);
        if (found != null) return found;
      }
    }
    return null;
  }

  return find_(richText.text, null);
}

void main() {
  for (final layout in ['verseList', 'document']) {
    testWidgets('$layout: a passage stays bright, the rest is dimmed', (
      tester,
    ) async {
      final container = await _pumpReader(tester, layout: layout);
      const start = BibleReference(bookId: 'MRK', chapter: 13, verse: 11);
      await container
          .read(currentReferenceProvider.notifier)
          .setReference(
            start,
            focus: VerseFocus([
              const BibleReferenceRange(start: start, endVerse: 12),
            ]),
          );
      await tester.pumpAndSettle();

      final bright = _verseColor(tester, 11)!;
      expect(bright.a, 1.0);
      expect(_verseColor(tester, 12), bright);
      expect(_verseColor(tester, 10)!.a, lessThan(1.0));
      expect(_verseColor(tester, 13)!.a, lessThan(1.0));
    });
  }
}
