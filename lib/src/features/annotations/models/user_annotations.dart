import 'package:basic_bible/src/models/bible_models.dart';
import 'package:equatable/equatable.dart';

enum UserAnnotationType { note, highlight }

class AnnotationVerseLink extends Equatable {
  const AnnotationVerseLink({
    this.id,
    required this.bookId,
    required this.chapter,
    required this.verse,
    required this.translationId,
    required this.translationName,
    this.sortOrder = 0,
  });

  final int? id;
  final String bookId;
  final int chapter;
  final int verse;
  final String translationId;
  final String translationName;
  final int sortOrder;

  BibleReference get reference =>
      BibleReference(bookId: bookId, chapter: chapter, verse: verse);

  AnnotationVerseLink copyWith({
    int? id,
    String? bookId,
    int? chapter,
    int? verse,
    String? translationId,
    String? translationName,
    int? sortOrder,
  }) {
    return AnnotationVerseLink(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      chapter: chapter ?? this.chapter,
      verse: verse ?? this.verse,
      translationId: translationId ?? this.translationId,
      translationName: translationName ?? this.translationName,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  List<Object?> get props => [
    id,
    bookId,
    chapter,
    verse,
    translationId,
    translationName,
    sortOrder,
  ];
}

class UserAnnotation extends Equatable {
  const UserAnnotation({
    this.id,
    this.uuid,
    required this.type,
    required this.primaryVerse,
    this.noteText,
    this.highlightColorValue,
    this.labels = const [],
    this.linkedVerses = const [],
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  final int? id;

  /// Globally stable identity for sync/export merging. Assigned by the
  /// database layer on first save; null only on unsaved drafts.
  final String? uuid;
  final UserAnnotationType type;
  final AnnotationVerseLink primaryVerse;
  final String? noteText;
  final int? highlightColorValue;
  final List<String> labels;
  final List<AnnotationVerseLink> linkedVerses;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Soft-delete tombstone timestamp; non-null means this annotation is
  /// deleted and only kept for sync/export propagation.
  final DateTime? deletedAt;

  bool get isDeleted => deletedAt != null;

  bool get hasHighlight => highlightColorValue != null;

  bool get hasNoteText => noteText != null && noteText!.trim().isNotEmpty;

  bool get isHighlightOnly =>
      type == UserAnnotationType.highlight && !hasNoteText;

  List<AnnotationVerseLink> get allVerses => [primaryVerse, ...linkedVerses];

  bool touchesReference(BibleReference reference, {String? translationId}) {
    // Hot path: the reader calls this per annotation per verse per frame,
    // so check primary + linked directly instead of allocating [allVerses].
    if (annotationVerseLinkMatchesReference(
      primaryVerse,
      reference,
      translationId: translationId,
    )) {
      return true;
    }
    return linkedVerses.any(
      (link) => annotationVerseLinkMatchesReference(
        link,
        reference,
        translationId: translationId,
      ),
    );
  }

  UserAnnotation copyWith({
    int? id,
    String? uuid,
    UserAnnotationType? type,
    AnnotationVerseLink? primaryVerse,
    String? noteText,
    bool clearNoteText = false,
    int? highlightColorValue,
    bool clearHighlightColor = false,
    List<String>? labels,
    List<AnnotationVerseLink>? linkedVerses,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
  }) {
    return UserAnnotation(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      type: type ?? this.type,
      primaryVerse: primaryVerse ?? this.primaryVerse,
      noteText: clearNoteText ? null : (noteText ?? this.noteText),
      highlightColorValue: clearHighlightColor
          ? null
          : (highlightColorValue ?? this.highlightColorValue),
      labels: labels ?? this.labels,
      linkedVerses: linkedVerses ?? this.linkedVerses,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    uuid,
    type,
    primaryVerse,
    noteText,
    highlightColorValue,
    labels,
    linkedVerses,
    createdAt,
    updatedAt,
    deletedAt,
  ];
}

bool annotationVerseLinkMatchesReference(
  AnnotationVerseLink link,
  BibleReference reference, {
  String? translationId,
}) {
  return link.bookId == reference.bookId &&
      link.chapter == reference.chapter &&
      link.verse == reference.verse &&
      (translationId == null || link.translationId == translationId);
}

/// Whether [a] and [b] point at the same verse of the same translation.
/// [AnnotationVerseLink.id] and [AnnotationVerseLink.sortOrder] are storage
/// details and are ignored.
bool isSameAnnotationVerse(AnnotationVerseLink a, AnnotationVerseLink b) =>
    a.bookId == b.bookId &&
    a.chapter == b.chapter &&
    a.verse == b.verse &&
    a.translationId == b.translationId;

/// Whether [annotation] already holds every verse in [verses].
bool annotationHoldsAllVerses(
  UserAnnotation annotation,
  Iterable<AnnotationVerseLink> verses,
) {
  final held = annotation.allVerses;
  return verses.every(
    (verse) => held.any((link) => isSameAnnotationVerse(link, verse)),
  );
}

/// [annotation] with each of [verses] it does not already hold appended to
/// its linked verses, in the given order, and how many were added.
///
/// Verses already on the note (as its primary verse or a linked one) and
/// repeats within [verses] are skipped, so adding the same passage twice
/// never duplicates it. With nothing new, [annotation] comes back unchanged.
({UserAnnotation annotation, int addedCount}) mergeVersesIntoAnnotation(
  UserAnnotation annotation,
  Iterable<AnnotationVerseLink> verses,
) {
  final held = [...annotation.allVerses];
  final added = <AnnotationVerseLink>[];
  for (final verse in verses) {
    if (held.any((link) => isSameAnnotationVerse(link, verse))) continue;
    held.add(verse);
    added.add(verse);
  }
  if (added.isEmpty) return (annotation: annotation, addedCount: 0);

  final linked = [...annotation.linkedVerses, ...added];
  return (
    annotation: annotation.copyWith(
      linkedVerses: [
        for (var i = 0; i < linked.length; i++)
          linked[i].copyWith(sortOrder: i),
      ],
    ),
    addedCount: added.length,
  );
}

UserAnnotation? removeReferencesFromStandaloneHighlight(
  UserAnnotation annotation,
  Iterable<BibleReference> references, {
  required String translationId,
}) {
  if (!annotation.isHighlightOnly) return annotation;

  final remainingVerses = annotation.allVerses.where((link) {
    return !references.any(
      (reference) => annotationVerseLinkMatchesReference(
        link,
        reference,
        translationId: translationId,
      ),
    );
  }).toList();

  if (remainingVerses.isEmpty) return null;

  return annotation.copyWith(
    primaryVerse: remainingVerses.first.copyWith(sortOrder: 0),
    linkedVerses: [
      for (var i = 1; i < remainingVerses.length; i++)
        remainingVerses[i].copyWith(sortOrder: i - 1),
    ],
  );
}

class AnnotationEditorDraft extends Equatable {
  const AnnotationEditorDraft({
    required this.type,
    required this.primaryVerse,
    this.noteText = '',
    this.highlightColorValue,
    this.labels = const [],
    this.linkedVerses = const [],
    this.editingAnnotationId,
    this.createdAt,
  });

  final UserAnnotationType type;
  final AnnotationVerseLink primaryVerse;
  final String noteText;
  final int? highlightColorValue;
  final List<String> labels;
  final List<AnnotationVerseLink> linkedVerses;
  final int? editingAnnotationId;
  final DateTime? createdAt;

  List<AnnotationVerseLink> get allVerses => [primaryVerse, ...linkedVerses];

  bool get hasHighlight => highlightColorValue != null;

  bool get hasNoteText => noteText.trim().isNotEmpty;

  AnnotationEditorDraft copyWith({
    UserAnnotationType? type,
    AnnotationVerseLink? primaryVerse,
    String? noteText,
    int? highlightColorValue,
    bool clearHighlightColor = false,
    List<String>? labels,
    List<AnnotationVerseLink>? linkedVerses,
    int? editingAnnotationId,
    DateTime? createdAt,
  }) {
    return AnnotationEditorDraft(
      type: type ?? this.type,
      primaryVerse: primaryVerse ?? this.primaryVerse,
      noteText: noteText ?? this.noteText,
      highlightColorValue: clearHighlightColor
          ? null
          : (highlightColorValue ?? this.highlightColorValue),
      labels: labels ?? this.labels,
      linkedVerses: linkedVerses ?? this.linkedVerses,
      editingAnnotationId: editingAnnotationId ?? this.editingAnnotationId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory AnnotationEditorDraft.fromAnnotation(UserAnnotation annotation) {
    return AnnotationEditorDraft(
      type: annotation.type,
      primaryVerse: annotation.primaryVerse,
      noteText: annotation.noteText ?? '',
      highlightColorValue: annotation.highlightColorValue,
      labels: annotation.labels,
      linkedVerses: annotation.linkedVerses,
      editingAnnotationId: annotation.id,
      createdAt: annotation.createdAt,
    );
  }

  @override
  List<Object?> get props => [
    type,
    primaryVerse,
    noteText,
    highlightColorValue,
    labels,
    linkedVerses,
    editingAnnotationId,
    createdAt,
  ];
}
