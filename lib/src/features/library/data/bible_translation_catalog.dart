import 'package:flutter/foundation.dart' show kIsWeb;

import 'package:basic_bible/src/features/library/data/remote_translation_catalog_service.dart'
    show kLicenseNotesBaseUrl;
import 'package:basic_bible/src/models/bible_models.dart';

// =============================================================================
// Built-in translation definitions
// =============================================================================

// Offline fallbacks; the remote catalog's rights fields take precedence.
const _ebiblePublicDomain = 'https://ebible.org/publicdomain.htm';

const _kjvRights = BibleTranslationRights(
  status: 'public_domain',
  license: 'Public Domain',
  licenseUrl: _ebiblePublicDomain,
  copyrightNotice:
      'Public domain outside the United Kingdom. In the UK, printing rights '
      "are held under the historic Crown/Queen's Printer patent.",
  sourceUrl: 'https://ebible.org/Scriptures/',
  notesUrl: '${kLicenseNotesBaseUrl}licenses/bibles/kjv.md',
  allowBundling: true,
);

const _asvRights = BibleTranslationRights(
  status: 'public_domain',
  license: 'Public Domain',
  licenseUrl: _ebiblePublicDomain,
  copyrightNotice:
      "The OSIS header states: 'We believe that this Bible is found in the "
      "Public Domain.'",
  sourceUrl: 'https://ebible.org/Scriptures/',
  notesUrl: '${kLicenseNotesBaseUrl}licenses/bibles/asv.md',
  allowBundling: true,
);

const _webRights = BibleTranslationRights(
  status: 'public_domain',
  license: 'Public Domain',
  licenseUrl: 'https://worldenglishbible.org/',
  copyrightNotice:
      'The World English Bible is in the public domain and may be freely '
      'copied, distributed, and incorporated into software.',
  sourceUrl: 'https://worldenglishbible.org/',
  notesUrl: '${kLicenseNotesBaseUrl}licenses/bibles/web.md',
  allowBundling: true,
);

/// The canonical list of translations shipped with the app.
/// Always appears in the available list even with no network and no DB row.
final List<BibleTranslation> kBuiltInTranslations = [
  // Both bundled KJV assets ship gzipped (62 MB raw → 8 MB shipped); the
  // asset loaders decompress transparently for `.gz` paths.
  //
  // IMPORTANT: kjv.sqlite.gz is a pre-parsed snapshot. When
  // kCurrentParserVersion is bumped, regenerate it (export the re-parsed
  // kjv.sqlite via Advanced Settings, then `gzip -9`) or shipped KJV will
  // silently lack the new parser features — the restore path stamps it with
  // the current version.
  BibleTranslation(
    id: 'kjv',
    name: 'King James Version',
    language: 'en',
    languageName: 'English',
    description: 'The classic English Bible translation',
    isLocal: true,
    // Every platform, web included, opens the prebuilt database directly
    // (see seedTranslationDatabase) instead of parsing the XML on device.
    filePath: 'assets/bible/kjv.sqlite.gz',
    githubUrl:
        'https://raw.githubusercontent.com/PopGTN/bible-data/main/English/kjv/eng-kjv2006_usfx.xml',
    format: BibleFormat.sqlite,
    sourceType: BibleSourceType.asset,
    bundledByDefault: true,
    displayOrder: 10,
    rights: _kjvRights,
    artifacts: [
      BibleTranslationArtifact(
        format: kIsWeb ? BibleFormat.usfx : BibleFormat.sqlite,
        downloadUrl:
            'https://raw.githubusercontent.com/PopGTN/bible-data/main/English/kjv/eng-kjv2006_usfx.xml',
        fileName: kIsWeb ? 'eng-kjv2006_usfx.xml' : 'kjv.sqlite',
        isPreferred: true,
      ),
    ],
  ),
  BibleTranslation(
    id: 'asv',
    name: 'American Standard Version',
    language: 'en',
    languageName: 'English',
    description: 'American Standard Version (1901)',
    isLocal: false,
    githubUrl:
        'https://raw.githubusercontent.com/PopGTN/bible-data/main/English/asv/asv_osis.xml',
    format: BibleFormat.osis,
    sourceType: BibleSourceType.download,
    displayOrder: 20,
    rights: _asvRights,
    artifacts: [
      BibleTranslationArtifact(
        format: BibleFormat.osis,
        downloadUrl:
            'https://raw.githubusercontent.com/PopGTN/bible-data/main/English/asv/asv_osis.xml',
        fileName: 'asv_osis.xml',
        isPreferred: true,
      ),
    ],
  ),
  BibleTranslation(
    id: 'web',
    name: 'World English Bible',
    language: 'en',
    languageName: 'English',
    description: 'Modern English public domain Bible',
    isLocal: false,
    githubUrl:
        'https://raw.githubusercontent.com/PopGTN/bible-data/main/English/web/eng-web.usfx.xml',
    format: BibleFormat.usfx,
    sourceType: BibleSourceType.download,
    displayOrder: 30,
    rights: _webRights,
    artifacts: [
      BibleTranslationArtifact(
        format: BibleFormat.usfx,
        downloadUrl:
            'https://raw.githubusercontent.com/PopGTN/bible-data/main/English/web/eng-web.usfx.xml',
        fileName: 'eng-web.usfx.xml',
        isPreferred: true,
      ),
    ],
  ),
];

// =============================================================================
// Pure merge helpers — no mutable state; all inputs are parameters
// =============================================================================

/// Overlays enriched catalog data from the remote feed onto a built-in entry.
/// Only the fields the catalog is authoritative for are overwritten.
BibleTranslation mergeCatalogTranslation({
  required BibleTranslation builtIn,
  BibleTranslation? remote,
}) {
  if (remote == null) return builtIn;
  return builtIn.copyWith(
    name: remote.name,
    language: remote.language,
    languageName: remote.languageName,
    description: remote.description,
    githubUrl: remote.githubUrl ?? builtIn.githubUrl,
    // A bundled translation's format describes the file shipped with the
    // app, which the catalog knows nothing about.
    format:
        builtIn.sourceType == BibleSourceType.asset ||
            remote.format == BibleFormat.auto
        ? builtIn.format
        : remote.format,
    bundledByDefault: remote.bundledByDefault || builtIn.bundledByDefault,
    displayOrder: remote.displayOrder,
    artifacts: remote.artifacts.isEmpty ? builtIn.artifacts : remote.artifacts,
    rights: remote.rights ?? builtIn.rights,
  );
}

/// Overlays persisted DB data onto a base translation entry.
///
/// [overrideSourceType] — when true the base code definition's sourceType wins
/// over whatever was previously stored in the DB. Use this for built-in
/// translations so a stale DB row never hides Remove/Download UI actions.
BibleTranslation mergeStoredTranslation({
  required BibleTranslation base,
  required BibleTranslation? stored,
  bool overrideSourceType = false,
}) {
  if (stored == null) return base;
  final effectiveSourceType = overrideSourceType
      ? base.sourceType
      : stored.sourceType;
  // Build directly instead of copyWith so filePath can be explicitly cleared
  // to null for download/session types (copyWith cannot pass null).
  final resolvedFilePath = switch (effectiveSourceType) {
    BibleSourceType.asset => base.filePath,
    BibleSourceType.import => stored.filePath,
    BibleSourceType.download || BibleSourceType.session => null,
  };
  return BibleTranslation(
    id: base.id,
    name: stored.name,
    language: stored.language,
    languageName: stored.languageName.isNotEmpty
        ? stored.languageName
        : base.languageName,
    description: stored.description,
    isLocal: stored.isLocal,
    filePath: resolvedFilePath,
    githubUrl: stored.githubUrl ?? base.githubUrl,
    // The format must match filePath. For a bundled translation both come
    // from the code: a row saved by an older version (KJV used to ship as
    // USFX) would otherwise send kjv.sqlite.gz to the XML parser.
    format:
        effectiveSourceType == BibleSourceType.asset ||
            stored.format == BibleFormat.auto
        ? base.format
        : stored.format,
    sourceType: effectiveSourceType,
    bundledByDefault: base.bundledByDefault,
    displayOrder: base.displayOrder,
    artifacts: base.artifacts,
    // Not stored in the DB; from the catalog or built-in definition.
    rights: base.rights ?? stored.rights,
  );
}

/// Overlays in-memory session state onto a translation.
/// A session translation is one opened from the network without being saved.
BibleTranslation applySessionState(
  BibleTranslation translation,
  Set<String> sessionTranslationIds,
) {
  if (!sessionTranslationIds.contains(translation.id)) return translation;
  return translation.copyWith(
    isLocal: false,
    sourceType: BibleSourceType.session,
  );
}

/// Returns the canonical source location string for a translation to persist
/// in the installed-translations registry.
String? sourceLocationForTranslation(BibleTranslation translation) {
  return switch (translation.sourceType) {
    BibleSourceType.asset || BibleSourceType.import => translation.filePath,
    BibleSourceType.session => translation.githubUrl,
    BibleSourceType.download => translation.githubUrl,
  };
}
