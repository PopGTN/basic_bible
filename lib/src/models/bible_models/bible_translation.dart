import 'package:equatable/equatable.dart';

enum BibleFormat { usfx, usfm, usfmDirectory, osis, zefania, sqlite, zip, auto }

enum BibleSourceType { asset, download, import, session }

enum BibleTranslationAvailability {
  bundled,
  downloadable,
  downloaded,
  imported,
  session,
}

class BibleTranslationArtifact extends Equatable {
  const BibleTranslationArtifact({
    required this.format,
    required this.downloadUrl,
    required this.fileName,
    this.parserVersion,
    this.schemaVersion,
    this.sizeBytes,
    this.sha256,
    this.isPreferred = false,
  });

  final BibleFormat format;
  final String downloadUrl;
  final String fileName;
  final int? parserVersion;
  final int? schemaVersion;
  final int? sizeBytes;
  final String? sha256;
  final bool isPreferred;

  @override
  List<Object?> get props => [
    format,
    downloadUrl,
    fileName,
    parserVersion,
    schemaVersion,
    sizeBytes,
    sha256,
    isPreferred,
  ];
}

/// Copyright and license facts for a translation, from the remote catalog
/// (`license`, `copyrightNotice`, …) or the built-in fallbacks.
class BibleTranslationRights extends Equatable {
  const BibleTranslationRights({
    this.status = '',
    this.license = '',
    this.licenseUrl,
    this.copyrightNotice = '',
    this.sourceUrl,
    this.notesUrl,
    this.allowDownload = true,
    this.allowBundling = false,
  });

  /// Machine-readable status, e.g. `public_domain`.
  final String status;

  /// Human-readable license name, e.g. "Public Domain".
  final String license;
  final String? licenseUrl;

  /// The rights holder's statement, shown verbatim.
  final String copyrightNotice;

  /// Where the text was obtained from.
  final String? sourceUrl;

  /// Full rights review notes (a web page).
  final String? notesUrl;

  /// False when the rights holder doesn't permit in-app download.
  final bool allowDownload;
  final bool allowBundling;

  bool get isPublicDomain => status == 'public_domain';

  /// True when there is nothing to show (no text, links or restrictions).
  bool get isEmpty =>
      status.trim().isEmpty &&
      license.trim().isEmpty &&
      copyrightNotice.trim().isEmpty &&
      (licenseUrl?.trim().isEmpty ?? true) &&
      (sourceUrl?.trim().isEmpty ?? true) &&
      (notesUrl?.trim().isEmpty ?? true) &&
      allowDownload;

  @override
  List<Object?> get props => [
    status,
    license,
    licenseUrl,
    copyrightNotice,
    sourceUrl,
    notesUrl,
    allowDownload,
    allowBundling,
  ];
}

class BibleTranslation extends Equatable {
  final String id;
  final String name;
  final String language;
  final String languageName;

  /// The language's name in that language ("Deutsch"), from the catalog.
  final String nativeLanguageName;

  /// The language's name in each app language, keyed by locale code
  /// (`{"en": "German", "fr": "allemand", ...}`), from the catalog.
  final Map<String, String> languageNames;
  final String description;
  final bool isLocal;
  final String? filePath;
  final String? githubUrl;
  final BibleFormat format;
  final BibleSourceType sourceType;
  final bool bundledByDefault;
  final int displayOrder;
  final List<BibleTranslationArtifact> artifacts;

  /// Null when unknown, e.g. for a user-imported file.
  final BibleTranslationRights? rights;

  const BibleTranslation({
    required this.id,
    required this.name,
    required this.language,
    this.languageName = '',
    this.nativeLanguageName = '',
    this.languageNames = const {},
    required this.description,
    this.isLocal = false,
    this.filePath,
    this.githubUrl,
    this.format = BibleFormat.auto,
    this.sourceType = BibleSourceType.asset,
    this.bundledByDefault = false,
    this.displayOrder = 0,
    this.artifacts = const [],
    this.rights,
  });

  BibleTranslation copyWith({
    String? id,
    String? name,
    String? language,
    String? languageName,
    String? nativeLanguageName,
    Map<String, String>? languageNames,
    String? description,
    bool? isLocal,
    String? filePath,
    String? githubUrl,
    BibleFormat? format,
    BibleSourceType? sourceType,
    bool? bundledByDefault,
    int? displayOrder,
    List<BibleTranslationArtifact>? artifacts,
    BibleTranslationRights? rights,
  }) {
    return BibleTranslation(
      id: id ?? this.id,
      name: name ?? this.name,
      language: language ?? this.language,
      languageName: languageName ?? this.languageName,
      nativeLanguageName: nativeLanguageName ?? this.nativeLanguageName,
      languageNames: languageNames ?? this.languageNames,
      description: description ?? this.description,
      isLocal: isLocal ?? this.isLocal,
      filePath: filePath ?? this.filePath,
      githubUrl: githubUrl ?? this.githubUrl,
      format: format ?? this.format,
      sourceType: sourceType ?? this.sourceType,
      bundledByDefault: bundledByDefault ?? this.bundledByDefault,
      displayOrder: displayOrder ?? this.displayOrder,
      artifacts: artifacts ?? this.artifacts,
      rights: rights ?? this.rights,
    );
  }

  String get effectiveLanguageName =>
      languageName.trim().isNotEmpty ? languageName.trim() : language;

  /// The language's name in the app's language, falling back to the
  /// catalog's English name. The picker sorts by this, so the list reads
  /// alphabetically in the user's language whatever script the native
  /// names use.
  String localizedLanguageName(String localeCode) {
    final translated = languageNames[localeCode]?.trim() ?? '';
    return translated.isNotEmpty ? translated : effectiveLanguageName;
  }

  /// What the language picker shows: the language's own name, then its name
  /// in the app's language in brackets, e.g. `Deutsch (German)` or, in a
  /// French app, `Deutsch (allemand)`. Just one name when both are the same
  /// (`English` in an English app) or the catalog has no native name.
  String languageLabel(String localeCode) {
    final local = localizedLanguageName(localeCode);
    final native = nativeLanguageName.trim();
    if (native.isEmpty || native.toLowerCase() == local.toLowerCase()) {
      return local;
    }
    return '$native ($local)';
  }

  BibleTranslationAvailability get availability {
    return switch (sourceType) {
      BibleSourceType.asset => BibleTranslationAvailability.bundled,
      BibleSourceType.import => BibleTranslationAvailability.imported,
      BibleSourceType.session => BibleTranslationAvailability.session,
      BibleSourceType.download =>
        isLocal
            ? BibleTranslationAvailability.downloaded
            : BibleTranslationAvailability.downloadable,
    };
  }

  bool get isReadableNow {
    return availability != BibleTranslationAvailability.downloadable;
  }

  @override
  List<Object?> get props => [
    id,
    name,
    language,
    languageName,
    nativeLanguageName,
    languageNames,
    description,
    isLocal,
    filePath,
    githubUrl,
    format,
    sourceType,
    bundledByDefault,
    displayOrder,
    artifacts,
    rights,
  ];
}
