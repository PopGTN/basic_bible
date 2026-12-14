// Written by tool/strongs/write_meanings_manifest.py: do not edit.

import 'package:basic_bible/src/features/strongs/data/strongs_meanings.dart';

/// The repository, commit and folder the meanings files are downloaded
/// from (PopGTN/bible-data, public).
const String kStrongsMeaningsRepository = 'PopGTN/bible-data';
const String kStrongsMeaningsCommit =
    '5f2c86cfbfab53ff4627d4440909b5415aec7697';
const String kStrongsMeaningsFolder = 'strongs';

/// Each language's meanings file, by app language.
const Map<String, StrongsMeaningsFile> kStrongsMeaningsFiles = {
  'de': StrongsMeaningsFile(
    language: 'de',
    kind: StrongsMeaningsKind.translatedGlosses,
    size: 82526,
    sha256: '0977898f800f80337e9530ca628b42a0983762dcfb8c309ad7675ea1ecff3edf',
  ),
  'es': StrongsMeaningsFile(
    language: 'es',
    kind: StrongsMeaningsKind.ubs,
    size: 1016584,
    sha256: 'd02e66adcb28e9d2ebc0a5db767b50b60828e70825ec629b1b3cacae9c3b4abf',
  ),
  'fr': StrongsMeaningsFile(
    language: 'fr',
    kind: StrongsMeaningsKind.ubs,
    size: 1054950,
    sha256: 'ad87298cc453f521439d2eb0a9a4e427de667db9e9a8d5b937fbbc82c9a90f89',
  ),
  'zh': StrongsMeaningsFile(
    language: 'zh',
    kind: StrongsMeaningsKind.ubs,
    size: 973947,
    sha256: '5825a8ba5b9243253977f67d16c2b73d17721e7ba70db1ff6bd3bd42241d9cf9',
  ),
};
