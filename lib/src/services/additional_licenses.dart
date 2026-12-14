import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Third-party code that ships with the app but that Flutter's license page
/// can't discover by itself (#88).
///
/// Flutter already collects the LICENSE of every pub package (including
/// path dependencies such as bible_parser_flutter) and of the engine. What
/// it can't see is code loaded some other way. Add an entry here — with the
/// license text as a file under assets/licenses/ — whenever the app starts
/// shipping or loading something new outside pub (a bundled font, a vendored
/// native library, a script tag in web/index.html).
class AdditionalLicense {
  const AdditionalLicense({
    required this.packages,
    required this.assetPath,
    this.webOnly = false,
  });

  /// Names shown on the license page.
  final List<String> packages;
  final String assetPath;

  /// Only shipped in the web build.
  final bool webOnly;
}

const List<AdditionalLicense> kAdditionalLicenses = [
  // The bundled Strong's dictionary (assets/strongs/). The text is public
  // domain; the notice credits the people who prepared the e-texts.
  AdditionalLicense(
    packages: ["Strong's Concise Dictionary (James Strong)"],
    assetPath: 'assets/licenses/strongs_dictionary_notice.txt',
  ),
  // The bundled STEPBible lexicon data (assets/strongs/), CC BY 4.0: the
  // licence asks for credit, a link to the source and a note of changes.
  AdditionalLicense(
    packages: ['STEPBible Data (Tyndale House, Cambridge)'],
    assetPath: 'assets/licenses/stepbible_lexicon_notice.txt',
  ),
  // The United Bible Societies' dictionaries, CC BY-SA 4.0: the meanings
  // downloaded for Spanish, French and Chinese (strongs/ in bible-data).
  AdditionalLicense(
    packages: ['UBS Dictionaries (United Bible Societies)'],
    assetPath: 'assets/licenses/ubs_dictionaries_notice.txt',
  ),
  // SQLite compiled to WebAssembly; web/index.html loads it from cdnjs for
  // drift's web database. SQLite itself is public domain.
  AdditionalLicense(
    packages: ['sql.js'],
    assetPath: 'assets/licenses/sql.js.txt',
    webOnly: true,
  ),
];

/// Registers [kAdditionalLicenses] with Flutter's [LicenseRegistry]. Call
/// once at startup. Texts load lazily, only when the license page opens.
void registerAdditionalLicenses({bool isWeb = kIsWeb, AssetBundle? bundle}) {
  final licenses = [
    for (final license in kAdditionalLicenses)
      if (!license.webOnly || isWeb) license,
  ];
  if (licenses.isEmpty) return;
  LicenseRegistry.addLicense(() async* {
    for (final license in licenses) {
      yield LicenseEntryWithLineBreaks(
        license.packages,
        await (bundle ?? rootBundle).loadString(license.assetPath),
      );
    }
  });
}
