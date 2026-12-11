import 'package:basic_bible/src/features/annotations/models/user_annotations.dart';
import 'package:basic_bible/src/features/sync/application/auto_sync_scheduler.dart';
import 'package:basic_bible/src/services/app_database.dart';

class UserAnnotationRepository {
  UserAnnotationRepository(
    this._db, [
    this._syncTrigger = const NoOpNoteSyncTrigger(),
  ]);

  final AppDatabase _db;
  final NoteSyncTrigger _syncTrigger;

  Stream<List<UserAnnotation>> watchAnnotations() {
    return _db.watchAllUserAnnotations();
  }

  Future<List<UserAnnotation>> getAnnotations() {
    return _db.getAllUserAnnotations();
  }

  Future<UserAnnotation?> getAnnotationById(int id) {
    return _db.getUserAnnotationById(id);
  }

  Future<int> saveAnnotation(UserAnnotation annotation) async {
    final id = await _db.saveUserAnnotation(annotation);
    _syncTrigger.schedule();
    return id;
  }

  /// Adds [verses] to the saved annotation [id] ("Add to Note" in the
  /// reader) and returns it as saved, with how many verses were new.
  ///
  /// Merges into the stored copy rather than one a screen is holding, so a
  /// change that arrived meanwhile (an edit on another device, synced) is
  /// kept. Nothing is written, and no sync scheduled, when the note already
  /// holds every verse. Returns null when the annotation no longer exists.
  Future<({UserAnnotation annotation, int addedCount})?> addVersesToAnnotation(
    int id,
    List<AnnotationVerseLink> verses,
  ) async {
    final stored = await _db.getUserAnnotationById(id);
    if (stored == null) return null;

    final merged = mergeVersesIntoAnnotation(stored, verses);
    if (merged.addedCount == 0) return merged;

    await saveAnnotation(merged.annotation);
    final saved = await _db.getUserAnnotationById(id);
    return (
      annotation: saved ?? merged.annotation,
      addedCount: merged.addedCount,
    );
  }

  Future<void> deleteAnnotation(int id) async {
    await _db.deleteUserAnnotation(id);
    _syncTrigger.schedule();
  }
}
