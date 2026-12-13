import 'dart:convert';

import 'package:archive/archive.dart' show GZipDecoder;
import 'package:basic_bible/src/features/strongs/models/strongs_models.dart';
import 'package:flutter/services.dart' show rootBundle;

/// Where the bundled dictionary lives: Strong's Concise Dictionary (Hebrew
/// 8,674 entries, Greek 5,523), as gzipped JSON, built by
/// `tool/build_strongs_lexicon.py` from the public-domain OpenScriptures
/// e-texts. Bundled so lookups work offline and on the web.
const String kStrongsLexiconAsset = 'assets/strongs/strongs_lexicon.json.gz';

/// The loaded dictionary. Entries are parsed on first use, not up front.
class StrongsLexicon {
  StrongsLexicon(this._raw);

  final Map<String, dynamic> _raw;
  final Map<String, StrongsEntry> _parsed = {};

  /// Decodes the gzipped JSON of [compressed].
  factory StrongsLexicon.fromGzipBytes(List<int> compressed) {
    final bytes = GZipDecoder().decodeBytes(compressed);
    return StrongsLexicon(
      jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>,
    );
  }

  static Future<StrongsLexicon> loadBundled() async {
    final data = await rootBundle.load(kStrongsLexiconAsset);
    return StrongsLexicon.fromGzipBytes(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
    );
  }

  int get length => _raw.length;

  StrongsEntry? lookup(StrongsId id) {
    final cached = _parsed[id.key];
    if (cached != null) return cached;
    final json = _raw[id.key];
    if (json is! Map<String, dynamic>) return null;
    return _parsed[id.key] = StrongsEntry.fromJson(id, json);
  }
}
