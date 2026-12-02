import 'package:basic_bible/src/features/sync/data/drive_app_data_file_api.dart';
import 'package:basic_bible/src/features/sync/data/google_auth_service.dart';
import 'package:basic_bible/src/features/sync/models/sync_choices.dart';

/// A document kept in sync as one file in the Drive app-data folder.
abstract interface class AppDataDocumentSync {
  /// The file's name in the app-data folder (see [AppDataFiles]).
  String get fileName;

  /// Which "Choose what to sync" switch controls this document.
  SyncDataType get dataType;

  /// One pass for this document. [file] is null when it is not in Drive yet.
  Future<void> sync(String accessToken, DriveAppDataFile? file);
}

/// Runs every [AppDataDocumentSync] after notes in each sync pass.
///
/// Mobile battery is the main design constraint: a pass costs one access
/// token and one Drive lookup for *all* documents together, made right
/// after the notes listing while the radio is still awake. A document only
/// downloads or uploads when its digest says it changed, so an idle pass is
/// that single lookup.
class AppDataSyncRunner {
  AppDataSyncRunner({
    required Future<String> Function() accessToken,
    required DriveAppDataFileApi api,
    required List<AppDataDocumentSync> documents,
  }) : _accessToken = accessToken,
       _api = api,
       _documents = documents;

  final Future<String> Function() _accessToken;
  final DriveAppDataFileApi _api;
  final List<AppDataDocumentSync> _documents;

  /// Every document gets its turn even if another fails, so one problem
  /// cannot hold the rest back. The first failure is then rethrown so the
  /// pass is reported and retried with backoff; a lost sign-in is rethrown
  /// straight away because only the user can fix it.
  ///
  /// Only documents whose type is in [only] run (all when null). With none
  /// to run, the pass makes no network call at all.
  Future<void> syncAll({Set<SyncDataType>? only}) async {
    final documents = [
      for (final document in _documents)
        if (only == null || only.contains(document.dataType)) document,
    ];
    if (documents.isEmpty) return;
    final token = await _accessToken();
    final files = await _api.findAll(token, [
      for (final document in documents) document.fileName,
    ]);

    Object? failure;
    StackTrace? failureStack;
    for (final document in documents) {
      try {
        await document.sync(token, files[document.fileName]);
      } on GoogleSignInRequiredException {
        rethrow;
      } catch (error, stack) {
        failure ??= error;
        failureStack ??= stack;
      }
    }
    if (failure != null) Error.throwWithStackTrace(failure, failureStack!);
  }
}
