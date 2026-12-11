import 'package:basic_bible/src/features/annotations/models/tag_catalog.dart';
import 'package:basic_bible/src/features/annotations/models/user_annotations.dart';
import 'package:basic_bible/src/models/bible_models.dart';
import 'package:basic_bible/src/utils/reference_utils.dart';

/// Which timestamp the Notes date filter and sort use (#39).
enum NoteDateField {
  modified('Last modified'),
  created('Created');

  const NoteDateField(this.label);
  final String label;

  DateTime of(UserAnnotation annotation) => switch (this) {
    NoteDateField.modified => annotation.updatedAt,
    NoteDateField.created => annotation.createdAt,
  };
}

/// How far back the Notes date filter reaches.
enum NoteDateRange {
  any('Any time'),
  today('Today'),
  pastWeek('Past week'),
  pastMonth('Past month'),
  pastYear('Past year');

  const NoteDateRange(this.label);
  final String label;

  /// Earliest moment included, or null for [any]. "Today" starts at local
  /// midnight; the others are rolling windows ending [now].
  DateTime? since(DateTime now) => switch (this) {
    NoteDateRange.any => null,
    NoteDateRange.today => DateTime(now.year, now.month, now.day),
    NoteDateRange.pastWeek => now.subtract(const Duration(days: 7)),
    NoteDateRange.pastMonth => now.subtract(const Duration(days: 30)),
    NoteDateRange.pastYear => now.subtract(const Duration(days: 365)),
  };
}

/// Note type filter values. A note can be both (note text + highlight).
enum NoteTypeFilter {
  note('Note'),
  highlight('Highlight only');

  const NoteTypeFilter(this.label);
  final String label;

  bool matches(UserAnnotation annotation) => switch (this) {
    // Any annotation with note text, with or without a highlight colour.
    // (Previously only notes that *also* had a highlight matched "Note".)
    NoteTypeFilter.note => annotation.hasNoteText,
    NoteTypeFilter.highlight =>
      annotation.hasHighlight && !annotation.hasNoteText,
  };
}

bool matchesNoteTypes(UserAnnotation annotation, Set<NoteTypeFilter> types) =>
    types.isEmpty || types.any((type) => type.matches(annotation));

bool matchesNoteDateRange(
  UserAnnotation annotation, {
  required NoteDateField field,
  required NoteDateRange range,
  required DateTime now,
}) {
  final since = range.since(now);
  return since == null || !field.of(annotation).isBefore(since);
}

/// Newest first by [field]; ties keep their incoming order.
List<UserAnnotation> sortNotesByDate(
  List<UserAnnotation> annotations,
  NoteDateField field,
) {
  final indexed = annotations.indexed.toList()
    ..sort((a, b) {
      final byDate = field.of(b.$2).compareTo(field.of(a.$2));
      return byDate != 0 ? byDate : a.$1.compareTo(b.$1);
    });
  return [for (final (_, annotation) in indexed) annotation];
}

/// Distinct translations used as a primary verse across [annotations],
/// sorted by display name, for the Translation filter (id → name).
List<MapEntry<String, String>> noteTranslationOptions(
  Iterable<UserAnnotation> annotations,
) {
  final translations = <String, String>{};
  for (final annotation in annotations) {
    translations[annotation.primaryVerse.translationId] =
        annotation.primaryVerse.translationName;
  }
  return translations.entries.toList()
    ..sort((a, b) => a.value.toLowerCase().compareTo(b.value.toLowerCase()));
}

/// Matches free text against note content, tags, translation names, and
/// verse references (e.g. "John 3:16", "3:16", or a book name/id) across the
/// primary verse and any linked verses.
bool annotationMatchesNoteQuery(
  UserAnnotation annotation,
  List<BibleBook> books,
  String query,
) {
  final buffer = StringBuffer()
    ..writeln(annotation.noteText ?? '')
    ..writeln(annotation.labels.join(' '));
  for (final verse in annotation.allVerses) {
    final bookName = displayBookNameForReference(books, verse.bookId);
    buffer
      ..writeln(verse.translationName)
      ..writeln(bookName)
      ..writeln(verse.bookId)
      ..writeln('$bookName ${verse.chapter}:${verse.verse}');
  }
  return buffer.toString().toLowerCase().contains(query.toLowerCase());
}

/// Everything a notes list is narrowed by: the search text and the filter
/// bar's choices. Shared by the Notes screen and the "Add to Note" picker so
/// both search and filter notes the same way.
///
/// Immutable: a screen keeps one and swaps it on every change.
class NotesFilter {
  const NotesFilter({
    this.query = '',
    this.tags = const {},
    this.translationIds = const {},
    this.types = const {},
    this.dateField = NoteDateField.modified,
    this.dateRange = NoteDateRange.any,
  });

  /// Trimmed search text; empty matches everything.
  final String query;

  /// Selected tags, matched case-insensitively.
  final Set<String> tags;

  /// Selected primary-verse translation ids.
  final Set<String> translationIds;
  final Set<NoteTypeFilter> types;

  /// The timestamp [dateRange] filters on and the list is sorted by.
  final NoteDateField dateField;
  final NoteDateRange dateRange;

  /// Whether anything differs from the defaults (shows "Clear filters").
  bool get isActive =>
      query.isNotEmpty ||
      tags.isNotEmpty ||
      translationIds.isNotEmpty ||
      types.isNotEmpty ||
      dateRange != NoteDateRange.any ||
      dateField != NoteDateField.modified;

  NotesFilter copyWith({
    String? query,
    Set<String>? tags,
    Set<String>? translationIds,
    Set<NoteTypeFilter>? types,
    NoteDateField? dateField,
    NoteDateRange? dateRange,
  }) {
    return NotesFilter(
      query: query ?? this.query,
      tags: tags ?? this.tags,
      translationIds: translationIds ?? this.translationIds,
      types: types ?? this.types,
      dateField: dateField ?? this.dateField,
      dateRange: dateRange ?? this.dateRange,
    );
  }

  NotesFilter withTag(String tag, {required bool selected}) =>
      copyWith(tags: _toggled(tags, tag, selected));

  NotesFilter withTranslation(String id, {required bool selected}) =>
      copyWith(translationIds: _toggled(translationIds, id, selected));

  NotesFilter withType(NoteTypeFilter type, {required bool selected}) =>
      copyWith(types: _toggled(types, type, selected));

  /// The annotations that pass every filter, newest first by [dateField].
  List<UserAnnotation> apply(
    Iterable<UserAnnotation> annotations, {
    required List<BibleBook> books,
    required DateTime now,
  }) {
    final tagKeys = {for (final tag in tags) tag.toLowerCase()};
    return sortNotesByDate(
      annotations.where((annotation) {
        return (query.isEmpty ||
                annotationMatchesNoteQuery(annotation, books, query)) &&
            (tagKeys.isEmpty ||
                annotation.labels.any(
                  (label) =>
                      tagKeys.contains(normalizeTag(label).toLowerCase()),
                )) &&
            (translationIds.isEmpty ||
                translationIds.contains(
                  annotation.primaryVerse.translationId,
                )) &&
            matchesNoteTypes(annotation, types) &&
            matchesNoteDateRange(
              annotation,
              field: dateField,
              range: dateRange,
              now: now,
            );
      }).toList(),
      dateField,
    );
  }

  static Set<T> _toggled<T>(Set<T> values, T value, bool selected) =>
      selected ? {...values, value} : ({...values}..remove(value));
}
