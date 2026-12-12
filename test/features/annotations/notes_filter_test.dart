// Guards NotesFilter, the search and filter state shared by the Notes screen
// and the "Add to Note" picker.

import 'package:basic_bible/src/features/annotations/models/note_filters.dart';
import 'package:basic_bible/src/features/annotations/models/user_annotations.dart';
import 'package:basic_bible/src/models/bible_models.dart';
import 'package:flutter_test/flutter_test.dart';

const _books = [
  BibleBook(id: 'JHN', name: 'John', shortName: 'Jn', bookNumber: 43),
  BibleBook(id: 'ROM', name: 'Romans', shortName: 'Rom', bookNumber: 45),
];

UserAnnotation _note(
  int id, {
  String bookId = 'JHN',
  int chapter = 3,
  int verse = 16,
  String translationId = 'kjv',
  String? text = 'A note',
  int? highlight,
  List<String> labels = const [],
  required DateTime updated,
}) => UserAnnotation(
  id: id,
  type: text == null ? UserAnnotationType.highlight : UserAnnotationType.note,
  primaryVerse: AnnotationVerseLink(
    bookId: bookId,
    chapter: chapter,
    verse: verse,
    translationId: translationId,
    translationName: translationId.toUpperCase(),
  ),
  noteText: text,
  highlightColorValue: highlight,
  labels: labels,
  createdAt: DateTime(2026),
  updatedAt: updated,
);

final _now = DateTime(2026, 6, 1);

List<int?> _ids(NotesFilter filter, List<UserAnnotation> notes) => [
  for (final note in filter.apply(notes, books: _books, now: _now)) note.id,
];

void main() {
  final notes = [
    _note(1, updated: DateTime(2026, 5, 1), labels: const ['Grace']),
    _note(
      2,
      bookId: 'ROM',
      chapter: 8,
      verse: 28,
      translationId: 'web',
      updated: DateTime(2026, 5, 3),
    ),
    _note(3, text: null, highlight: 0xFFFFEB3B, updated: DateTime(2026, 5, 2)),
  ];

  test('no filter lists everything, newest first', () {
    expect(const NotesFilter().isActive, isFalse);
    expect(_ids(const NotesFilter(), notes), [2, 3, 1]);
  });

  test('search matches a verse reference by book name', () {
    final filter = const NotesFilter().copyWith(query: 'romans 8:28');
    expect(filter.isActive, isTrue);
    expect(_ids(filter, notes), [2]);
  });

  test('tags match case-insensitively', () {
    final filter = const NotesFilter().withTag('grace', selected: true);
    expect(_ids(filter, notes), [1]);
    expect(filter.withTag('grace', selected: false).isActive, isFalse);
  });

  test('translation and type filters combine', () {
    final byTranslation = const NotesFilter().withTranslation(
      'kjv',
      selected: true,
    );
    expect(_ids(byTranslation, notes), [3, 1]);
    expect(
      _ids(
        byTranslation.withType(NoteTypeFilter.highlight, selected: true),
        notes,
      ),
      [3],
    );
  });

  test('translation options are distinct and sorted by name', () {
    expect(noteTranslationOptions(notes).map((entry) => entry.key).toList(), [
      'kjv',
      'web',
    ]);
  });
}
