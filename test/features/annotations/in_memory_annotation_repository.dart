import 'dart:async';

import 'package:basic_bible/src/features/annotations/data/user_annotation_repository.dart';
import 'package:basic_bible/src/features/annotations/models/user_annotations.dart';

/// Notes in memory for widget tests, given ids 1, 2, 3... in order. Adding
/// verses uses the real [mergeVersesIntoAnnotation]; the database side is
/// covered by add_verses_to_note_test.dart. (A real in-memory database's
/// stream timers don't run under widget tests' fake clock.)
class InMemoryAnnotationRepository implements UserAnnotationRepository {
  InMemoryAnnotationRepository(List<UserAnnotation> notes)
    : _notes = [
        for (final (index, note) in notes.indexed) note.copyWith(id: index + 1),
      ];

  final List<UserAnnotation> _notes;
  final _changes = StreamController<List<UserAnnotation>>.broadcast();

  @override
  Stream<List<UserAnnotation>> watchAnnotations() async* {
    yield List.of(_notes);
    yield* _changes.stream;
  }

  @override
  Future<List<UserAnnotation>> getAnnotations() async => List.of(_notes);

  @override
  Future<UserAnnotation?> getAnnotationById(int id) async =>
      _notes.where((note) => note.id == id).firstOrNull;

  @override
  Future<int> saveAnnotation(UserAnnotation annotation) async {
    final index = _notes.indexWhere((note) => note.id == annotation.id);
    _notes[index] = annotation;
    _changes.add(List.of(_notes));
    return annotation.id!;
  }

  @override
  Future<({UserAnnotation annotation, int addedCount})?> addVersesToAnnotation(
    int id,
    List<AnnotationVerseLink> verses,
  ) async {
    final stored = await getAnnotationById(id);
    if (stored == null) return null;
    final merged = mergeVersesIntoAnnotation(stored, verses);
    if (merged.addedCount > 0) await saveAnnotation(merged.annotation);
    return merged;
  }

  @override
  Future<void> deleteAnnotation(int id) async =>
      _notes.removeWhere((note) => note.id == id);
}
