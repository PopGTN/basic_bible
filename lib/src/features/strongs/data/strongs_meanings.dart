import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart' show GZipDecoder;
import 'package:basic_bible/src/features/strongs/data/strongs_meanings_manifest.dart';
import 'package:basic_bible/src/features/strongs/models/strongs_models.dart';
import 'package:basic_bible/src/services/verified_download.dart';
import 'package:http/http.dart' as http;

/// What a language's meanings file holds (see [StrongsMeaningsData]).
enum StrongsMeaningsKind {
  /// The UBS dictionaries' meanings, by Strong's number.
  ubs,

  /// STEPBible's glosses, translated (English gloss to translation).
  translatedGlosses,
}

/// One language's meanings file: published in `strongs/` of the public
/// PopGTN/bible-data repository, downloaded the first time a word is looked
/// up in that language, and checked against its size and SHA-256 before it
/// is used. The list is [kStrongsMeaningsFiles], written by
/// `tool/strongs/write_meanings_manifest.py`.
class StrongsMeaningsFile {
  const StrongsMeaningsFile({
    required this.language,
    required this.kind,
    required this.size,
    required this.sha256,
  });

  /// The app language it is for, e.g. `es`.
  final String language;
  final StrongsMeaningsKind kind;

  /// Its size in bytes and SHA-256, as published.
  final int size;
  final String sha256;

  /// Where it is published: a fixed commit of bible-data, so the file behind
  /// the URL never changes.
  Uri get url => Uri.parse(
    'https://raw.githubusercontent.com/$kStrongsMeaningsRepository/'
    '$kStrongsMeaningsCommit/$kStrongsMeaningsFolder/meanings_$language.json.gz',
  );

  /// Identifies this file's contents, to tell whether the copy on the device
  /// is this one.
  String get version => sha256;
}

/// The meanings file for [language], or null when there is none (English,
/// or a language without one).
StrongsMeaningsFile? strongsMeaningsFileFor(String language) =>
    kStrongsMeaningsFiles[language];

/// A downloaded meanings file, decoded.
///
/// The file is gzipped JSON, one of:
/// - `{"source": "ubs", "senses": {"H7225": [["principio", "punto en el
///   tiempo …"]], …}}`: the UBS dictionaries' meanings, each `[glosses]` or
///   `[glosses, definition]` (`tool/strongs/build_ubs_meanings.py`);
/// - `{"source": "stepbible-glosses", "glosses": {"first: beginning":
///   "erster: Anfang", …}}`: STEPBible's glosses translated
///   (`tool/strongs/build_translated_glosses.py`).
///
/// Anything else is refused with a [FormatException], so a file in a newer
/// format is never half-read.
class StrongsMeaningsData {
  StrongsMeaningsData._({required this.ubsSenses, required this.glosses});

  /// UBS meanings by Strong's number, each kept as its JSON (the database
  /// stores it as it is).
  final Map<String, String> ubsSenses;

  /// English gloss to translated gloss.
  final Map<String, String> glosses;

  StrongsMeaningsKind get kind => ubsSenses.isNotEmpty
      ? StrongsMeaningsKind.ubs
      : StrongsMeaningsKind.translatedGlosses;

  static StrongsMeaningsData decode(List<int> gzip) {
    final Object? json;
    try {
      json = jsonDecode(utf8.decode(const GZipDecoder().decodeBytes(gzip)));
    } on Object catch (error) {
      throw FormatException('Not a meanings file: $error');
    }
    if (json is! Map<String, dynamic>) {
      throw const FormatException('Not a meanings file');
    }
    switch (json['source']) {
      case 'ubs':
        final senses = json['senses'];
        if (senses is! Map<String, dynamic> || senses.isEmpty) {
          throw const FormatException('A UBS meanings file without senses');
        }
        return StrongsMeaningsData._(
          ubsSenses: {
            for (final MapEntry(:key, :value) in senses.entries)
              if (StrongsId.tryParse(key)?.key == key &&
                  parseStrongsSenses(value).isNotEmpty)
                key: jsonEncode(value),
          },
          glosses: const {},
        );
      case 'stepbible-glosses':
        final glosses = json['glosses'];
        if (glosses is! Map<String, dynamic> || glosses.isEmpty) {
          throw const FormatException('A glosses file without glosses');
        }
        return StrongsMeaningsData._(
          ubsSenses: const {},
          glosses: {
            for (final MapEntry(:key, :value) in glosses.entries)
              if (value is String && value.trim().isNotEmpty) key: value.trim(),
          },
        );
      default:
        throw FormatException('Unknown meanings file: ${json['source']}');
    }
  }
}

/// Senses as the files hold them: a list of `[gloss]` or `[gloss, meaning]`.
List<StrongsSense> parseStrongsSenses(Object? json) => json is List
    ? [...json.map(StrongsSense.fromJson).whereType<StrongsSense>()]
    : const [];

/// Downloads meanings files, checked against the manifest.
class StrongsMeaningsDownloader {
  StrongsMeaningsDownloader({http.Client? client})
    : _client = client ?? http.Client();

  final http.Client _client;

  /// The largest file accepted. The published ones are about 1 MB.
  static const int maxBytes = 8 * 1024 * 1024;

  /// Failed downloads in a row, by language.
  final Map<String, int> _failures = {};

  /// How long to wait after a failed download of [language] (usually
  /// offline) before trying again: a minute, then twice as long each time,
  /// at most an hour. Each call counts one more failure.
  Duration retryDelayAfterFailure(String language) {
    final failures = _failures.update(
      language,
      (n) => n + 1,
      ifAbsent: () => 1,
    );
    // 1, 2, 4, ... 32 minutes, then an hour.
    return failures > 6
        ? const Duration(hours: 1)
        : Duration(minutes: 1 << (failures - 1));
  }

  /// [language] was downloaded: its failure count starts again.
  void downloaded(String language) => _failures.remove(language);

  /// The bytes of [file], or an error (offline, a wrong size or checksum).
  Future<Uint8List> download(StrongsMeaningsFile file) => fetchVerifiedHttps(
    file.url,
    client: _client,
    maxBytes: maxBytes,
    expectedSize: file.size,
    expectedSha256: file.sha256,
  );
}
