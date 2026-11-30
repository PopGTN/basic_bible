import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

/// Files in the Drive app-data folder that each hold one whole document, as
/// opposed to notes, which are one file per note.
///
/// The names deliberately do not end in `.json`: notes sync treats every
/// `.json` file in that folder as a note, so it must never see these.
abstract final class AppDataFiles {
  static const prayerList = 'prayer_list.sync';
  static const settings = 'settings.sync';
  static const readingPosition = 'reading_position.sync';
}

/// SHA-256 of [content]. Stamped into a file's appProperties at upload time
/// so an unchanged document is recognised from the lookup alone, without
/// downloading it.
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

/// Interface so the syncs can be unit-tested against a fake Drive.
abstract class DriveAppDataFileApi {
  /// Looks up all of [names] in one request. Names with no file are absent
  /// from the result.
  ///
  /// If two devices created the same file at the same moment there can be
  /// duplicates; the oldest one is returned so every device settles on the
  /// same file (the other device re-merges its own data into it on its next
  /// pass, so nothing is lost).
  Future<Map<String, DriveAppDataFile>> findAll(
    String accessToken,
    Iterable<String> names,
  );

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

  Never _fail(http.Response response, String action) {
    throw Exception(
      'Google Drive $action failed '
      '(HTTP ${response.statusCode}): ${response.body}',
    );
  }

  @override
  Future<Map<String, DriveAppDataFile>> findAll(
    String accessToken,
    Iterable<String> names,
  ) async {
    final wanted = names.toSet();
    if (wanted.isEmpty) return const {};
    final nameClause = [for (final n in wanted) "name = '$n'"].join(' or ');
    final response = await _client.get(
      Uri.https(_host, '/drive/v3/files', {
        'spaces': 'appDataFolder',
        'q': '($nameClause) and trashed = false',
        'fields': 'files(id,name,appProperties)',
        'orderBy': 'createdTime',
        'pageSize': '100',
      }),
      headers: _auth(accessToken),
    );
    if (response.statusCode != 200) _fail(response, 'lookup');
    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final result = <String, DriveAppDataFile>{};
    for (final raw in json['files'] as List<dynamic>? ?? const []) {
      final file = raw as Map<String, dynamic>;
      final name = file['name'] as String?;
      if (name == null || !wanted.contains(name)) continue;
      final props = file['appProperties'] as Map<String, dynamic>?;
      result.putIfAbsent(
        name, // oldest first (orderBy), so the oldest duplicate wins
        () => DriveAppDataFile(
          fileId: file['id'] as String,
          digest: props?['digest'] as String?,
        ),
      );
    }
    return result;
  }

  @override
  Future<String> download(String accessToken, String fileId) async {
    final response = await _client.get(
      Uri.https(_host, '/drive/v3/files/$fileId', {'alt': 'media'}),
      headers: _auth(accessToken),
    );
    if (response.statusCode != 200) _fail(response, 'download');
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
      // Only the status matters; don't make Drive send the file resource.
      {'uploadType': 'multipart', 'fields': 'id'},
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
    if (response.statusCode != 200) _fail(response, 'upload of $name');
  }
}
