// Guards the Notes screen filter bar layout: the filter buttons must never
// overlap the notes below them (they used to sit in a fixed 44px box that
// clipped them at larger text sizes, with no gap before the list), and must
// line up with the cards' 16px page margin.

import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/annotations/application/view_models/annotation_data_view_models.dart';
import 'package:basic_bible/src/features/annotations/models/user_annotations.dart';
import 'package:basic_bible/src/features/annotations/presentation/notes_screen.dart';
import 'package:basic_bible/src/features/reader/application/view_models/bible_library_view_models.dart';
import 'package:basic_bible/src/models/bible_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

UserAnnotation _note(int i) => UserAnnotation(
  id: i,
  type: UserAnnotationType.note,
  primaryVerse: AnnotationVerseLink(
    bookId: 'MAT',
    chapter: 10,
    verse: i,
    translationId: 'kjv',
    translationName: 'King James Version',
  ),
  noteText: 'Note number $i',
  labels: const ['christian living'],
  createdAt: DateTime(2026, 1, i),
  updatedAt: DateTime(2026, 1, i),
);

Future<void> _pump(WidgetTester tester, {double textScale = 1}) async {
  tester.view.physicalSize = const Size(411, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        userAnnotationsProvider.overrideWith(
          (ref) => Stream.value([for (var i = 1; i <= 8; i++) _note(i)]),
        ),
        readableBibleBooksProvider.overrideWithValue(
          const AsyncData(<BibleBook>[]),
        ),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: const NotesScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Rect _firstFilterButton(WidgetTester tester) =>
    // OutlinedButton.icon is a private subclass, which byType doesn't match.
    tester.getRect(find.byWidgetPredicate((w) => w is OutlinedButton).first);

Rect _notesListViewport(WidgetTester tester) => tester.getRect(
  find.byWidgetPredicate(
    (widget) =>
        widget is Scrollable && widget.axisDirection == AxisDirection.down,
  ),
);

void main() {
  for (final textScale in [1.0, 1.3, 2.0]) {
    testWidgets('filter buttons sit above the list at text scale $textScale', (
      tester,
    ) async {
      await _pump(tester, textScale: textScale);

      final button = _firstFilterButton(tester);
      final list = _notesListViewport(tester);
      expect(button.bottom, lessThan(list.top), reason: 'no overlap');
      expect(button.left, 16, reason: 'lines up with the cards');

      // Scrolled, the cards slide under the bar, not over the buttons.
      await tester.drag(find.text('Note number 8'), const Offset(0, -200));
      await tester.pumpAndSettle();
      expect(_firstFilterButton(tester).bottom, lessThan(list.top));
    });
  }

  testWidgets('a card paints its hover ink on itself, clipped by the list', (
    tester,
  ) async {
    await _pump(tester, textScale: 1.0);

    // Ink is drawn on the nearest Material. If that were the Scaffold's, the
    // list would not clip it and a card scrolled under the filter bar would
    // draw its hover highlight over the bar.
    final cardInk = find
        .ancestor(
          of: find.text('Note number 8'),
          matching: find.byType(InkWell),
        )
        .last;
    final inkMaterial = tester.widget<Material>(
      find.ancestor(of: cardInk, matching: find.byType(Material)).first,
    );
    expect(inkMaterial.clipBehavior, isNot(Clip.none));
    expect(
      find.ancestor(
        of: find.byWidget(inkMaterial),
        matching: find.byType(Scrollable),
      ),
      findsWidgets,
      reason: 'the ink surface is inside the list',
    );
  });
}
