import 'package:basic_bible/src/features/sync/data/drive_app_data_file_api.dart';

/// In-memory Drive app-data folder for the single-file syncs. Counts calls
/// so tests can assert the "one lookup when nothing changed" optimisation.
class FakeAppDataDrive implements DriveAppDataFileApi {
  final Map<String, String> contents = {};

  /// Digest stamps; a name missing here models an unstamped file.
  final Map<String, String> digests = {};

  int finds = 0, downloads = 0, uploads = 0;

  /// Runs after each download, before it returns (simulates a local edit
  /// made while a sync is in flight).
  Future<void> Function()? afterDownload;

  void resetCounts() => finds = downloads = uploads = 0;

  /// Puts [content] in Drive the way another device would (stamped).
  void put(String name, String content) {
    contents[name] = content;
    digests[name] = contentDigest(content);
  }

  @override
  Future<DriveAppDataFile?> find(String accessToken, String name) async {
    finds++;
    if (!contents.containsKey(name)) return null;
    return DriveAppDataFile(fileId: name, digest: digests[name]);
  }

  @override
  Future<String> download(String accessToken, String fileId) async {
    downloads++;
    final content = contents[fileId]!;
    await afterDownload?.call();
    return content;
  }

  @override
  Future<void> upload({
    required String accessToken,
    required String name,
    required String content,
    String? existingFileId,
  }) async {
    uploads++;
    put(name, content);
  }
}
