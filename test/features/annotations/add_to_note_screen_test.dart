// Guards the "Add to Note" picker: it lists notes (not bare highlights) like
// the Notes screen, marks notes that already hold the verses, and picking a
// note saves the verses into it, then shows that note's details in the
// picker's place so Back returns to where the picker was opened from.

import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/annotations/application/view_models/annotation_data_view_models.dart';
import 'package:basic_bible/src/features/annotations/models/user_annotations.dart';
import 'package:basic_bible/src/features/annotations/presentation/add_to_note_screen.dart';
import 'package:basic_bible/src/features/reader/application/view_models/bible_library_view_models.dart';
import 'package:basic_bible/src/models/bible_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'in_memory_annotation_repository.dart';

const _books = [
  BibleBook(id: 'JHN', name: 'John', shortName: 'John', bookNumber: 43),
];

AnnotationVerseLink _verse(int verse) => AnnotationVerseLink(
  bookId: 'JHN',
  chapter: 3,
  verse: verse,
  translationId: 'kjv',
  translationName: 'KJV',
);

UserAnnotation _annotation(
  AnnotationVerseLink primary, {
  String? text,
  List<AnnotationVerseLink> linked = const [],
}) => UserAnnotation(
  type: text == null ? UserAnnotationType.highlight : UserAnnotationType.note,
  primaryVerse: primary,
  linkedVerses: linked,
  noteText: text,
  highlightColorValue: text == null ? 0xFFFFEB3B : null,
  createdAt: DateTime(2026, 1, 1),
  updatedAt: DateTime(2026, 1, 1),
);

void main() {
  const loveId = 2;
  late InMemoryAnnotationRepository repository;

  setUp(() {
    repository = InMemoryAnnotationRepository([
      _annotation(_verse(1), text: 'Night visit', linked: [_verse(18)]),
      _annotation(_verse(16), text: 'Love'),
      _annotation(_verse(10)),
    ]);
  });

  /// A stand-in for the reader: a page that opens the picker and records
  /// what the picker's route completed with.
  Future<List<bool?>> pumpPicker(WidgetTester tester) async {
    tester.view.physicalSize = const Size(600, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final results = <bool?>[];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          userAnnotationRepositoryProvider.overrideWithValue(repository),
          readableBibleBooksProvider.overrideWithValue(const AsyncData(_books)),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () async => results.add(
                    await Navigator.of(context).push<bool>(
                      MaterialPageRoute(
                        builder: (_) =>
                            AddToNoteScreen(verses: [_verse(18), _verse(19)]),
                      ),
                    ),
                  ),
                  child: const Text('Reader'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Reader'));
    await tester.pumpAndSettle();
    return results;
  }

  testWidgets('lists notes only, showing what is being added', (tester) async {
    await pumpPicker(tester);

    expect(find.text('Add to Note'), findsOneWidget);
    expect(find.text('John 3:18-19 · KJV'), findsOneWidget);
    expect(find.text('Love'), findsOneWidget);
    expect(find.text('Night visit'), findsOneWidget);
    expect(
      find.text('Saved highlight'),
      findsNothing,
      reason: 'a bare highlight is not a note to add to',
    );
    expect(find.text('Type'), findsNothing, reason: 'notes only');
    // Night visit holds 3:18 but not 3:19, so both notes can take them.
    expect(find.widgetWithText(FilledButton, 'Add'), findsNWidgets(2));
  });

  testWidgets('picking a note adds the verses and opens its details', (
    tester,
  ) async {
    final results = await pumpPicker(tester);

    final loveCard = find.ancestor(
      of: find.text('Love'),
      matching: find.byType(InkWell),
    );
    await tester.tap(
      find.descendant(
        of: loveCard.last,
        matching: find.widgetWithText(FilledButton, 'Add'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Note Details'), findsOneWidget);
    expect(find.text('2 verses added to note.'), findsOneWidget);
    expect(find.text('John 3:16'), findsOneWidget, reason: 'the heading');
    expect(find.text('John 3:18-19'), findsOneWidget, reason: 'added range');
    expect(results, [true], reason: 'the picker completed for the reader');

    final stored = await repository.getAnnotationById(loveId);
    expect(stored!.allVerses.map((verse) => verse.verse).toSet(), {16, 18, 19});

    // Back from the details returns to the page that opened the picker.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Reader'), findsOneWidget);
    expect(find.text('Add to Note'), findsNothing);
  });

  testWidgets('a note that already holds the verses is marked as added', (
    tester,
  ) async {
    await repository.addVersesToAnnotation(loveId, [_verse(18), _verse(19)]);
    await pumpPicker(tester);

    expect(find.text('Already added'), findsOneWidget);
    await tester.tap(find.text('Already added'));
    await tester.pumpAndSettle();

    expect(find.text('Note Details'), findsOneWidget);
    expect(find.text('Already in this note.'), findsOneWidget);
  });
}
