// Guards "Add to Note" (adding the reader's selected verses to an existing
// note): only verses the note doesn't already hold are added, in order, and
// the repository merges into the stored note, never writing (or waking sync)
// when there is nothing new.

import 'package:basic_bible/src/features/annotations/data/user_annotation_repository.dart';
import 'package:basic_bible/src/features/annotations/models/user_annotations.dart';
import 'package:basic_bible/src/features/sync/application/auto_sync_scheduler.dart';
import 'package:basic_bible/src/services/app_database.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

AnnotationVerseLink _verse(
  int verse, {
  int chapter = 3,
  String translationId = 'kjv',
  int sortOrder = 0,
}) => AnnotationVerseLink(
  bookId: 'JHN',
  chapter: chapter,
  verse: verse,
  translationId: translationId,
  translationName: translationId.toUpperCase(),
  sortOrder: sortOrder,
);

UserAnnotation _note({
  int? id,
  required AnnotationVerseLink primary,
  List<AnnotationVerseLink> linked = const [],
}) => UserAnnotation(
  id: id,
  type: UserAnnotationType.note,
  primaryVerse: primary,
  linkedVerses: linked,
  noteText: 'God so loved the world',
  createdAt: DateTime(2026, 1, 1),
  updatedAt: DateTime(2026, 1, 1),
);

String _key(AnnotationVerseLink link) =>
    '${link.translationId} ${link.chapter}:${link.verse} #${link.sortOrder}';

class _CountingSyncTrigger implements NoteSyncTrigger {
  int count = 0;

  @override
  void schedule() => count++;
}

void main() {
  group('mergeVersesIntoAnnotation', () {
    test('appends only new verses, in order, renumbering sortOrder', () {
      final note = _note(primary: _verse(16), linked: [_verse(17)]);

      final result = mergeVersesIntoAnnotation(note, [
        _verse(16), // the primary verse
        _verse(18),
        _verse(17), // already linked
        _verse(19),
        _verse(18), // repeated in the selection
      ]);

      expect(result.addedCount, 2);
      expect(result.annotation.primaryVerse, note.primaryVerse);
      expect(result.annotation.linkedVerses.map(_key), [
        'kjv 3:17 #0',
        'kjv 3:18 #1',
        'kjv 3:19 #2',
      ]);
      expect(result.annotation.noteText, note.noteText);
    });

    test('the same verse in another translation is a new verse', () {
      final note = _note(primary: _verse(16));

      final result = mergeVersesIntoAnnotation(note, [
        _verse(16, translationId: 'web'),
      ]);

      expect(result.addedCount, 1);
      expect(result.annotation.linkedVerses.single.translationId, 'web');
    });

    test('returns the note unchanged when it already holds every verse', () {
      final note = _note(primary: _verse(16), linked: [_verse(17)]);

      final result = mergeVersesIntoAnnotation(note, [_verse(17), _verse(16)]);

      expect(result.addedCount, 0);
      expect(result.annotation, same(note));
    });
  });

  test('annotationHoldsAllVerses checks primary and linked verses', () {
    final note = _note(primary: _verse(16), linked: [_verse(17)]);

    expect(annotationHoldsAllVerses(note, [_verse(16), _verse(17)]), isTrue);
    expect(annotationHoldsAllVerses(note, [_verse(17), _verse(18)]), isFalse);
    expect(
      annotationHoldsAllVerses(note, [_verse(16, translationId: 'web')]),
      isFalse,
    );
  });

  group('UserAnnotationRepository.addVersesToAnnotation', () {
    late AppDatabase database;
    late _CountingSyncTrigger sync;
    late UserAnnotationRepository repository;

    setUp(() {
      database = AppDatabase(NativeDatabase.memory());
      sync = _CountingSyncTrigger();
      repository = UserAnnotationRepository(database, sync);
    });

    tearDown(() => database.close());

    test('saves the new verses into the stored note', () async {
      final id = await repository.saveAnnotation(
        _note(primary: _verse(16), linked: [_verse(17)]),
      );
      sync.count = 0;

      final result = await repository.addVersesToAnnotation(id, [
        _verse(17),
        _verse(1, chapter: 4),
      ]);

      expect(result, isNotNull);
      expect(result!.addedCount, 1);
      expect(result.annotation.id, id);
      final stored = await repository.getAnnotationById(id);
      expect(stored!.allVerses.map((v) => '${v.chapter}:${v.verse}').toSet(), {
        '3:16',
        '3:17',
        '4:1',
      });
      expect(stored.noteText, 'God so loved the world');
      expect(stored.uuid, isNotNull, reason: 'sync identity kept');
      expect(sync.count, 1);
    });

    test('writes nothing when the note already holds the verses', () async {
      final id = await repository.saveAnnotation(_note(primary: _verse(16)));
      final before = await repository.getAnnotationById(id);
      sync.count = 0;

      final result = await repository.addVersesToAnnotation(id, [_verse(16)]);

      expect(result!.addedCount, 0);
      final after = await repository.getAnnotationById(id);
      expect(after!.updatedAt, before!.updatedAt);
      expect(sync.count, 0, reason: 'no sync for an unchanged note');
    });

    test('returns null for a note that no longer exists', () async {
      final id = await repository.saveAnnotation(_note(primary: _verse(16)));
      await repository.deleteAnnotation(id);

      expect(await repository.addVersesToAnnotation(id, [_verse(17)]), isNull);
      expect(
        await repository.addVersesToAnnotation(id + 100, [_verse(17)]),
        isNull,
      );
    });
  });
}
