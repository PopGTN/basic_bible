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

/// STEPBible's brief lexicons (CC BY 4.0, Tyndale House Cambridge): short
/// modern glosses for Hebrew and Greek, and Abbott-Smith's meanings for
/// Greek, keyed by Strong's number. Built by
/// `tool/strongs/build_stepbible_lexicon.py`.
const String kStepBibleLexiconAsset =
    'assets/strongs/stepbible_brief_lexicon.json.gz';

/// The loaded dictionary: Strong's entries, each with STEPBible's senses for
/// the same number. Entries are turned into [StrongsEntry] objects on first
/// lookup, not all at once.
class StrongsLexicon {
  StrongsLexicon(this._raw, {Map<String, dynamic> senses = const {}})
    : _senses = senses;

  final Map<String, dynamic> _raw;
  final Map<String, dynamic> _senses;
  final Map<String, StrongsEntry> _parsed = {};

  /// Decodes gzipped JSON on the calling thread: Strong's dictionary and,
  /// when given, STEPBible's senses. Used by tests; the app uses
  /// [loadBundled], which decodes in the background.
  factory StrongsLexicon.fromGzipBytes(
    List<int> compressed, {
    List<int>? senses,
  }) => StrongsLexicon(
    _decode(compressed),
    senses: senses == null ? const {} : _decode(senses),
  );

  /// Loads both bundled files. Unzipping and parsing about 9 MB of JSON runs
  /// off the UI thread (on the web, where there are no isolates, it runs
  /// inline).
  static Future<StrongsLexicon> loadBundled({AssetBundle? bundle}) async {
    final assets = bundle ?? rootBundle;
    Future<List<int>> bytes(String asset) async {
      final data = await assets.load(asset);
      return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    }

    final decoded = await compute(_decodeBoth, (
      await bytes(kStrongsLexiconAsset),
      await bytes(kStepBibleLexiconAsset),
    ));
    return StrongsLexicon(decoded.$1, senses: decoded.$2);
  }

  int get length => _raw.length;

  /// The entry for [id], or null when the dictionary has none (Strong's
  /// Greek skips some numbers, e.g. G2717).
  StrongsEntry? lookup(StrongsId id) {
    final cached = _parsed[id.key];
    if (cached != null) return cached;
    final json = _raw[id.key];
    if (json is! Map<String, dynamic>) return null;
    return _parsed[id.key] = StrongsEntry.fromJson(
      id,
      json,
      senses: _sensesFor(id),
    );
  }

  List<StrongsSense> _sensesFor(StrongsId id) {
    final json = _senses[id.key];
    if (json is! List) return const [];
    return [...json.map(StrongsSense.fromJson).whereType<StrongsSense>()];
  }
}

Map<String, dynamic> _decode(List<int> compressed) {
  final bytes = const GZipDecoder().decodeBytes(compressed);
  return jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
}

(Map<String, dynamic>, Map<String, dynamic>) _decodeBoth(
  (List<int>, List<int>) compressed,
) => (_decode(compressed.$1), _decode(compressed.$2));
