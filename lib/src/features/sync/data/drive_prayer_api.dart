import 'dart:convert';

import 'package:http/http.dart' as http;

/// Name of the prayer list in the Drive app-data folder.
///
/// Deliberately not `.json`: notes sync treats every `.json` file in that
/// folder as one note, so it must never see this file.
const String kPrayerListFileName = 'prayer_list.sync';

/// The prayer list file as seen in a Drive listing.
class DrivePrayerFile {
  const DrivePrayerFile({required this.fileId, this.digest});

  final String fileId;

  /// Digest of the content, stamped into appProperties at upload time, so an
  /// unchanged list is recognised without downloading it. Null for a file
  /// that was not stamped.
  final String? digest;
}

/// Interface so the sync logic can be tested against a fake Drive.
abstract class DrivePrayerApi {
  /// The prayer list file, or null if it has not been uploaded yet.
  Future<DrivePrayerFile?> findPrayerFile(String accessToken);
  Future<String> downloadPrayerFile(String accessToken, String fileId);
  Future<void> uploadPrayerFile({
    required String accessToken,
    required String content,
    required String digest,
    String? existingFileId,
  });
}

/// Drive v3 REST calls against the hidden appDataFolder, in the same
/// hand-rolled style as [GoogleDriveNotesApi].
class GoogleDrivePrayerApi implements DrivePrayerApi {
  GoogleDrivePrayerApi(this._client);

  final http.Client _client;

  static const _host = 'www.googleapis.com';

  Map<String, String> _auth(String token) => {'Authorization': 'Bearer $token'};

  Never _fail(http.Response response, String action) {
    throw Exception(
      'Google Drive prayer list $action failed '
      '(HTTP ${response.statusCode}): ${response.body}',
    );
  }

  @override
  Future<DrivePrayerFile?> findPrayerFile(String accessToken) async {
    final response = await _client.get(
      Uri.https(_host, '/drive/v3/files', {
        'spaces': 'appDataFolder',
        'q': "name = '$kPrayerListFileName' and trashed = false",
        'fields': 'files(id,appProperties)',
        'pageSize': '1',
      }),
      headers: _auth(accessToken),
    );
    if (response.statusCode != 200) _fail(response, 'lookup');
    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final files = json['files'] as List<dynamic>? ?? const [];
    if (files.isEmpty) return null;
    final file = files.first as Map<String, dynamic>;
    final props = file['appProperties'] as Map<String, dynamic>?;
    return DrivePrayerFile(
      fileId: file['id'] as String,
      digest: props?['digest'] as String?,
    );
  }

  @override
  Future<String> downloadPrayerFile(String accessToken, String fileId) async {
    final response = await _client.get(
      Uri.https(_host, '/drive/v3/files/$fileId', {'alt': 'media'}),
      headers: _auth(accessToken),
    );
    if (response.statusCode != 200) _fail(response, 'download');
    return utf8.decode(response.bodyBytes);
  }

  @override
  Future<void> uploadPrayerFile({
    required String accessToken,
    required String content,
    required String digest,
    String? existingFileId,
  }) async {
    final isUpdate = existingFileId != null;
    final metadata = <String, dynamic>{
      if (!isUpdate) 'name': kPrayerListFileName,
      if (!isUpdate) 'parents': ['appDataFolder'],
      'appProperties': {'digest': digest},
    };

    const boundary = 'basic_bible_prayer_sync';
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
    if (response.statusCode != 200) _fail(response, 'upload');
  }
}
