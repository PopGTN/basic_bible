import 'dart:convert';

import 'package:archive/archive.dart' show GZipDecoder;
import 'package:basic_bible/src/features/strongs/models/strongs_models.dart';
import 'package:flutter/foundation.dart' show compute;
import 'package:flutter/services.dart' show AssetBundle, rootBundle;

/// The bundled dictionary: Strong's Concise Dictionary (8,674 Hebrew and
/// 5,523 Greek entries) as gzipped JSON, built by
/// `tool/strongs/build_strongs_lexicon.py` from the public-domain
/// OpenScriptures e-texts. Bundled so lookups work offline and on the web.
const String kStrongsLexiconAsset = 'assets/strongs/strongs_lexicon.json.gz';

/// The loaded dictionary. Entries are turned into [StrongsEntry] objects on
/// first lookup, not all at once.
class StrongsLexicon {
  StrongsLexicon(this._raw);

  final Map<String, dynamic> _raw;
  final Map<String, StrongsEntry> _parsed = {};

  /// Decodes gzipped JSON on the calling thread. Used by tests; the app uses
  /// [loadBundled], which decodes in the background.
  factory StrongsLexicon.fromGzipBytes(List<int> compressed) =>
      StrongsLexicon(_decode(compressed));

  /// Loads the bundled dictionary. Unzipping and parsing about 5 MB of JSON
  /// runs off the UI thread (on the web, where there are no isolates, it
  /// runs inline).
  static Future<StrongsLexicon> loadBundled({AssetBundle? bundle}) async {
    final data = await (bundle ?? rootBundle).load(kStrongsLexiconAsset);
    final bytes = data.buffer.asUint8List(
      data.offsetInBytes,
      data.lengthInBytes,
    );
    return StrongsLexicon(await compute(_decode, bytes));
  }

  int get length => _raw.length;

  /// The entry for [id], or null when the dictionary has none (Strong's
  /// Greek skips some numbers, e.g. G2717).
  StrongsEntry? lookup(StrongsId id) {
    final cached = _parsed[id.key];
    if (cached != null) return cached;
    final json = _raw[id.key];
    if (json is! Map<String, dynamic>) return null;
    return _parsed[id.key] = StrongsEntry.fromJson(id, json);
  }
}

Map<String, dynamic> _decode(List<int> compressed) {
  final bytes = const GZipDecoder().decodeBytes(compressed);
  return jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
}
