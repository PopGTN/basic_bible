import 'dart:convert';

import 'package:basic_bible/src/models/bible_models.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Signature for a function that extracts a raw translation list from a
/// successfully decoded JSON body. Throws if the body shape is unexpected.
typedef _CatalogParser =
    List<Map<String, dynamic>> Function(Map<String, dynamic> body);

List<Map<String, dynamic>> _parseTranslationsEnvelope(
  Map<String, dynamic> body,
) {
  final raw = body['translations'];
  if (raw is! List) {
    throw FormatException('Catalog JSON is missing a "translations" list.');
  }
  return raw.whereType<Map<String, dynamic>>().toList(growable: false);
}

/// Parses the legacy ebible_list.json format where translations are stored
/// directly as a top-level list under the "bibles" key.
List<Map<String, dynamic>> _parseEbibleList(Map<String, dynamic> body) {
  final raw = body['bibles'] ?? body['translations'];
  if (raw is! List) {
    throw FormatException('ebible_list JSON is missing a "bibles" list.');
  }
  return raw.whereType<Map<String, dynamic>>().toList(growable: false);
}

class RemoteTranslationCatalogService {
  RemoteTranslationCatalogService({
    http.Client? client,
    this.catalogUrlOverride,
    SharedPreferences? prefs,
  }) : _client = client ?? http.Client(),
       _prefs = prefs;

  static const String defaultCatalogUrl = String.fromEnvironment(
    'BIBLE_DATA_CATALOG_URL',
    defaultValue:
        'https://raw.githubusercontent.com/PopGTN/bible-data/main/catalog/production/bibles.json',
  );

  /// Ordered list of (url, parser) pairs tried in sequence on primary failure.
  /// Each entry uses the parser appropriate for that endpoint's schema so a
  /// format mismatch on one fallback does not silently discard data from another.
  static final List<({String url, _CatalogParser parser})>
  _fallbackCatalogEndpoints = [
    (url: defaultCatalogUrl, parser: _parseTranslationsEnvelope),
    (
      url:
          'https://raw.githubusercontent.com/PopGTN/bible-data/main/catalog/translations.json',
      parser: _parseTranslationsEnvelope,
    ),
    (
      url:
          'https://raw.githubusercontent.com/PopGTN/bible-data/main/ebible_list.json',
      parser: _parseEbibleList,
    ),
  ];

  static const Duration _cacheTtl = Duration(minutes: 30);
  static const Duration _requestTimeout = Duration(seconds: 20);

  final http.Client _client;
  final String? catalogUrlOverride;
  final SharedPreferences? _prefs;
  Future<List<BibleTranslation>>? _catalogFuture;
  DateTime? _cachedAt;

  // Last-good catalog persisted across restarts, so the library screen works
  // offline and skips the network round-trip on a fresh launch.
  static const String _cachedBodyPrefKey = 'translation_catalog_cache_body';
  static const String _cachedUrlPrefKey = 'translation_catalog_cache_url';
  static const String _cachedAtPrefKey = 'translation_catalog_cache_at';
  static const String _cachedFormatPrefKey = 'translation_catalog_cache_format';

  /// Bump when the app starts reading new catalog fields, so a copy saved by
  /// an older build (which may predate them in the live catalog) is fetched
  /// again instead of being trusted as fresh. 2: language names.
  static const int _cacheFormat = 2;

  List<({String url, _CatalogParser parser})> get _catalogEndpoints {
    final overrideUrl = catalogUrlOverride?.trim();
    if (overrideUrl == null ||
        overrideUrl.isEmpty ||
        !_isAllowedCatalogUrl(overrideUrl)) {
      return _fallbackCatalogEndpoints;
    }
    return [
      (url: overrideUrl, parser: _parseTranslationsEnvelope),
      ..._fallbackCatalogEndpoints.where(
        (endpoint) => endpoint.url != overrideUrl,
      ),
    ];
  }

  /// The settings screen validates this too, but an override saved before the
  /// https-only rule existed could still be sitting in preferences — so the
  /// service ignores anything that isn't https (or http to localhost).
  static bool _isAllowedCatalogUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasAuthority) return false;
    if (uri.scheme == 'https') return true;
    return uri.scheme == 'http' &&
        (uri.host == 'localhost' ||
            uri.host == '127.0.0.1' ||
            uri.host == '::1');
  }

  Future<List<BibleTranslation>> fetchTranslations({
    bool forceRefresh = false,
  }) {
    final expired =
        _cachedAt == null || DateTime.now().difference(_cachedAt!) > _cacheTtl;
    if (forceRefresh || _catalogFuture == null || expired) {
      _catalogFuture = _fetchTranslations().then((translations) {
        _cachedAt = DateTime.now();
        return translations;
      });
    }
    return _catalogFuture!;
  }

  Future<List<BibleTranslation>> _fetchTranslations() async {
    final errors = <String>[];
    final endpoints = _catalogEndpoints;

    // A recent persisted copy of the primary endpoint saves the network
    // round-trip on a cold start.
    final persisted = _readPersistedCatalog();
    if (persisted != null &&
        persisted.format == _cacheFormat &&
        persisted.url == endpoints.first.url &&
        DateTime.now().difference(persisted.fetchedAt) <= _cacheTtl) {
      final cached = _tryParseCatalogBody(persisted.body, persisted.url);
      if (cached != null) return cached;
    }

    for (final endpoint in endpoints) {
      try {
        final response = await _client
            .get(Uri.parse(endpoint.url))
            .timeout(_requestTimeout);

        if (response.statusCode != 200) {
          errors.add('HTTP ${response.statusCode} at ${endpoint.url}');
          continue;
        }

        final body = utf8.decode(response.bodyBytes);
        final decoded = jsonDecode(body);
        if (decoded is! Map<String, dynamic>) {
          errors.add('Non-object JSON body at ${endpoint.url}');
          continue;
        }

        final translations = _translationsFromRawList(endpoint.parser(decoded));
        _persistCatalog(url: endpoint.url, body: body);
        return translations;
      } catch (e) {
        errors.add('${endpoint.url}: $e');
      }
    }

    // Every endpoint failed (probably offline) — fall back to the last
    // successful catalog regardless of age so the library keeps working.
    if (persisted != null) {
      final stale = _tryParseCatalogBody(persisted.body, persisted.url);
      if (stale != null) return stale;
    }

    throw Exception(
      'Failed to fetch translation catalog after ${errors.length} attempt(s):\n'
      '${errors.join('\n')}',
    );
  }

  List<BibleTranslation> _translationsFromRawList(
    List<Map<String, dynamic>> rawList,
  ) {
    return rawList
        .map(_translationFromJson)
        .where((t) => t != null)
        .cast<BibleTranslation>()
        .toList(growable: false);
  }

  ({String url, String body, DateTime fetchedAt, int format})?
  _readPersistedCatalog() {
    final prefs = _prefs;
    if (prefs == null) return null;
    final body = prefs.getString(_cachedBodyPrefKey);
    final url = prefs.getString(_cachedUrlPrefKey);
    final fetchedAtMs = prefs.getInt(_cachedAtPrefKey);
    if (body == null || url == null || fetchedAtMs == null) return null;
    return (
      url: url,
      body: body,
      fetchedAt: DateTime.fromMillisecondsSinceEpoch(fetchedAtMs),
      format: prefs.getInt(_cachedFormatPrefKey) ?? 1,
    );
  }

  void _persistCatalog({required String url, required String body}) {
    final prefs = _prefs;
    if (prefs == null) return;
    // Fire-and-forget: failing to persist must never fail the fetch itself.
    prefs.setString(_cachedBodyPrefKey, body);
    prefs.setString(_cachedUrlPrefKey, url);
    prefs.setInt(_cachedAtPrefKey, DateTime.now().millisecondsSinceEpoch);
    prefs.setInt(_cachedFormatPrefKey, _cacheFormat);
  }

  List<BibleTranslation>? _tryParseCatalogBody(String body, String url) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is! Map<String, dynamic>) return null;
      final parser =
          _catalogEndpoints
              .where((endpoint) => endpoint.url == url)
              .map((endpoint) => endpoint.parser)
              .firstOrNull ??
          _parseTranslationsEnvelope;
      return _translationsFromRawList(parser(decoded));
    } catch (_) {
      return null;
    }
  }

  BibleTranslation? _translationFromJson(Map<String, dynamic> json) {
    if (json['enabled'] == false) return null;

    final id = _resolveStableTranslationId(json);
    final name = (json['name'] as String? ?? '').trim();
    if (id.isEmpty || name.isEmpty) return null;

    final artifacts = (json['artifacts'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(_artifactFromJson)
        .where((artifact) => artifact != null)
        .cast<BibleTranslationArtifact>()
        .toList(growable: false);

    final preferredArtifact = _firstRemoteArtifactForList(
      artifacts,
      supportedFormats: BibleFormat.values.toSet(),
    );

    return BibleTranslation(
      id: id,
      name: name,
      language: (json['language'] as String? ?? 'unknown').trim(),
      languageName: (json['languageName'] as String? ?? '').trim(),
      nativeLanguageName: (json['nativeLanguageName'] as String? ?? '').trim(),
      languageNames: _stringMap(json['languageNames']),
      description: (json['description'] as String? ?? '').trim(),
      isLocal: false,
      githubUrl: preferredArtifact?.downloadUrl,
      format: preferredArtifact?.format ?? BibleFormat.auto,
      sourceType: BibleSourceType.download,
      bundledByDefault: json['bundledByDefault'] == true,
      displayOrder: (json['displayOrder'] as num?)?.toInt() ?? 0,
      artifacts: artifacts,
      rights: rightsFromCatalogJson(json),
    );
  }

  BibleTranslationArtifact? _artifactFromJson(Map<String, dynamic> json) {
    final format = _parseFormat(json['format'] as String?);
    final downloadUrl = (json['downloadUrl'] as String? ?? '').trim();
    final fileName = (json['fileName'] as String? ?? '').trim();
    if (format == null || downloadUrl.isEmpty || fileName.isEmpty) {
      return null;
    }

    return BibleTranslationArtifact(
      format: format,
      downloadUrl: downloadUrl,
      fileName: fileName,
      parserVersion: (json['parserVersion'] as num?)?.toInt(),
      schemaVersion: (json['schemaVersion'] as num?)?.toInt(),
      sizeBytes: (json['sizeBytes'] as num?)?.toInt(),
      sha256: (json['sha256'] as String?)?.trim(),
      isPreferred: json['isPreferred'] == true,
    );
  }

  /// Lenient: a malformed map is ignored rather than failing the entry.
  static Map<String, String> _stringMap(Object? raw) {
    if (raw is! Map) return const {};
    return {
      for (final e in raw.entries)
        if (e.key is String &&
            e.value is String &&
            (e.value as String).trim().isNotEmpty)
          e.key as String: (e.value as String).trim(),
    };
  }

  BibleFormat? _parseFormat(String? raw) {
    if (raw == null) return null;
    // A gzipped prebuilt database. It has its own format name so app
    // versions that can't unzip it skip the artifact instead of saving gzip
    // bytes as a database; the installer gunzips it.
    if (raw == kGzippedSqliteFormat) return BibleFormat.sqlite;
    return BibleFormat.values.where((format) => format.name == raw).firstOrNull;
  }

  String _resolveStableTranslationId(Map<String, dynamic> json) {
    final rawSourceId = (json['sourceId'] as String? ?? '').trim();
    final rawId = (json['id'] as String? ?? '').trim();
    return _normalizeId(rawSourceId.isNotEmpty ? rawSourceId : rawId);
  }

  String _normalizeId(String raw) {
    final normalized = raw.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_');
    return normalized.replaceAll(RegExp(r'^_+|_+$'), '');
  }
}

/// Catalog `format` for a gzipped SQLite artifact (`<id>.sqlite.gz`).
const kGzippedSqliteFormat = 'sqlite_gz';

/// Where catalog `licenseNotesPath` values (repo-relative) are browsable.
const kLicenseNotesBaseUrl = 'https://github.com/PopGTN/bible-data/blob/main/';

/// Reads a catalog entry's rights fields. Null when it has none at all.
///
/// Lenient on types: these fields are optional metadata, and one malformed
/// value must not throw and take the whole catalog down with it.
BibleTranslationRights? rightsFromCatalogJson(Map<String, dynamic> json) {
  String text(String key) {
    final value = json[key];
    return value is String ? value.trim() : '';
  }

  String? url(String key) {
    final value = text(key);
    return value.isEmpty ? null : value;
  }

  // Repo-relative; a leading '/' would resolve against the GitHub host root.
  final notesPath = text('licenseNotesPath').replaceFirst(RegExp('^/+'), '');
  final rights = BibleTranslationRights(
    status: text('rightsStatus'),
    license: text('license'),
    licenseUrl: url('licenseUrl'),
    copyrightNotice: text('copyrightNotice'),
    sourceUrl: url('officialSourceUrl'),
    notesUrl: notesPath.isEmpty
        ? null
        : Uri.parse(kLicenseNotesBaseUrl).resolve(notesPath).toString(),
    allowDownload: json['allowDownload'] != false,
    allowBundling: json['allowBundling'] == true,
  );
  final hasAny =
      rights.status.isNotEmpty ||
      rights.license.isNotEmpty ||
      rights.copyrightNotice.isNotEmpty ||
      rights.licenseUrl != null ||
      rights.sourceUrl != null ||
      rights.notesUrl != null ||
      !rights.allowDownload;
  return hasAny ? rights : null;
}

BibleTranslationArtifact? firstPreferredRemoteArtifact(
  BibleTranslation translation, {
  required Set<BibleFormat> supportedFormats,
}) {
  if (translation.artifacts.isNotEmpty) {
    return _firstRemoteArtifactForList(
      translation.artifacts,
      supportedFormats: supportedFormats,
    );
  }

  final githubUrl = translation.githubUrl;
  if (githubUrl == null || githubUrl.isEmpty) return null;
  if (!supportedFormats.contains(translation.format)) return null;
  return BibleTranslationArtifact(
    format: translation.format,
    downloadUrl: githubUrl,
    fileName: githubUrl.split('/').last,
    isPreferred: true,
  );
}

BibleTranslationArtifact? _firstRemoteArtifactForList(
  List<BibleTranslationArtifact> artifacts, {
  required Set<BibleFormat> supportedFormats,
}) {
  const preferenceOrder = <BibleFormat>[
    BibleFormat.sqlite,
    BibleFormat.zip,
    BibleFormat.usfx,
    BibleFormat.osis,
    BibleFormat.zefania,
    BibleFormat
        .usfm, // last: requires native Rust parser; prefer XML formats first
  ];

  final filtered = artifacts
      .where((artifact) => supportedFormats.contains(artifact.format))
      .toList(growable: false);
  if (filtered.isEmpty) return null;

  final preferred = filtered.where((artifact) => artifact.isPreferred).toList();
  if (preferred.isNotEmpty) {
    preferred.sort(
      (a, b) => preferenceOrder
          .indexOf(a.format)
          .compareTo(preferenceOrder.indexOf(b.format)),
    );
    return preferred.first;
  }

  filtered.sort(
    (a, b) => preferenceOrder
        .indexOf(a.format)
        .compareTo(preferenceOrder.indexOf(b.format)),
  );
  return filtered.first;
}
