import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

/// Files in the Drive app-data folder that hold one whole document each
/// (prayer list, settings, reading position), as opposed to notes, which
/// are one file per note.
///
/// The names deliberately do not end in `.json`: notes sync treats every
/// `.json` file in that folder as a note, so it must never see these.
abstract final class AppDataFiles {
  static const prayerList = 'prayer_list.sync';
  static const settings = 'settings.sync';
  static const readingPosition = 'reading_position.sync';
}

/// SHA-256 of [content]. Stamped into a file's appProperties at upload time
/// so an unchanged document is recognised from the listing alone.
String contentDigest(String content) =>
    sha256.convert(utf8.encode(content)).toString();

/// One app-data file as seen in a Drive lookup.
class DriveAppDataFile {
  const DriveAppDataFile({required this.fileId, this.digest});

  final String fileId;

  /// [contentDigest] of the content as uploaded. Null for a file that was
  /// not stamped (it then has to be downloaded to compare).
  final String? digest;
}

/// Interface so each sync can be unit-tested against a fake Drive.
abstract class DriveAppDataFileApi {
  /// The file called [name], or null if it has not been uploaded yet.
  Future<DriveAppDataFile?> find(String accessToken, String name);
  Future<String> download(String accessToken, String fileId);

  /// Creates [name] (when [existingFileId] is null) or replaces its content.
  Future<void> upload({
    required String accessToken,
    required String name,
    required String content,
    String? existingFileId,
  });
}

/// Drive v3 REST calls against the hidden appDataFolder, in the same
/// hand-rolled style as [GoogleDriveNotesApi].
class GoogleDriveAppDataFileApi implements DriveAppDataFileApi {
  GoogleDriveAppDataFileApi(this._client);

  final http.Client _client;

  static const _host = 'www.googleapis.com';

  Map<String, String> _auth(String token) => {'Authorization': 'Bearer $token'};

  Never _fail(http.Response response, String action, String name) {
    throw Exception(
      'Google Drive $action of $name failed '
      '(HTTP ${response.statusCode}): ${response.body}',
    );
  }

  @override
  Future<DriveAppDataFile?> find(String accessToken, String name) async {
    final response = await _client.get(
      Uri.https(_host, '/drive/v3/files', {
        'spaces': 'appDataFolder',
        'q': "name = '$name' and trashed = false",
        'fields': 'files(id,appProperties)',
        'pageSize': '1',
      }),
      headers: _auth(accessToken),
    );
    if (response.statusCode != 200) _fail(response, 'lookup', name);
    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final files = json['files'] as List<dynamic>? ?? const [];
    if (files.isEmpty) return null;
    final file = files.first as Map<String, dynamic>;
    final props = file['appProperties'] as Map<String, dynamic>?;
    return DriveAppDataFile(
      fileId: file['id'] as String,
      digest: props?['digest'] as String?,
    );
  }

  @override
  Future<String> download(String accessToken, String fileId) async {
    final response = await _client.get(
      Uri.https(_host, '/drive/v3/files/$fileId', {'alt': 'media'}),
      headers: _auth(accessToken),
    );
    if (response.statusCode != 200) _fail(response, 'download', fileId);
    return utf8.decode(response.bodyBytes);
  }

  @override
  Future<void> upload({
    required String accessToken,
    required String name,
    required String content,
    String? existingFileId,
  }) async {
    final isUpdate = existingFileId != null;
    final metadata = <String, dynamic>{
      if (!isUpdate) 'name': name,
      if (!isUpdate) 'parents': ['appDataFolder'],
      'appProperties': {'digest': contentDigest(content)},
    };

    const boundary = 'basic_bible_app_data_sync';
    final body = utf8.encode(
      '--$boundary\r\n'
      'Content-Type: application/json; charset=UTF-8\r\n\r\n'
      '${jsonEncode(metadata)}\r\n'
      '--$boundary\r\n'
      'Content-Type: application/json\r\n\r\n'
      '$content\r\n'
      '--$boundary--',
    );
    final uri = Uri.https(
      _host,
      isUpdate
          ? '/upload/drive/v3/files/$existingFileId'
          : '/upload/drive/v3/files',
      {'uploadType': 'multipart'},
    );
    final request = http.Request(isUpdate ? 'PATCH' : 'POST', uri)
      ..headers.addAll({
        ..._auth(accessToken),
        'Content-Type': 'multipart/related; boundary=$boundary',
      })
      ..bodyBytes = body;

    final response = await http.Response.fromStream(
      await _client.send(request),
    );
    if (response.statusCode != 200) _fail(response, 'upload', name);
  }
}
