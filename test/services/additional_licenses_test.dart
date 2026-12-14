// #88: code shipped outside pub must appear on the open-source licenses page.

import 'package:basic_bible/src/services/additional_licenses.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every listed license file exists and is not empty', () async {
    for (final license in kAdditionalLicenses) {
      final text = await rootBundle.loadString(license.assetPath);
      expect(text.trim(), isNotEmpty, reason: license.assetPath);
    }
  });

  test(
    'sql.js is registered on web with its MIT text, and not on native',
    () async {
      const sqlJs = ['sql.js'];
      LicenseRegistry.reset();
      registerAdditionalLicenses(isWeb: false);
      expect(
        (await LicenseRegistry.licenses.toList()).map((e) => e.packages),
        isNot(contains(sqlJs)),
      );

      LicenseRegistry.reset();
      registerAdditionalLicenses(isWeb: true);
      final entries = await LicenseRegistry.licenses.toList();
      final entry = entries.singleWhere(
        (e) => listEquals(e.packages.toList(), sqlJs),
      );
      final text = entry.paragraphs.map((p) => p.text).join('\n');
      expect(text, contains('MIT license'));
      expect(text, contains('Copyright (c) 2017 sql.js authors'));
      LicenseRegistry.reset();
    },
  );

  test(
    "the Strong's dictionary notice is registered on every platform",
    () async {
      for (final isWeb in [false, true]) {
        LicenseRegistry.reset();
        registerAdditionalLicenses(isWeb: isWeb);
        final entries = await LicenseRegistry.licenses.toList();
        final entry = entries.singleWhere(
          (e) => e.packages.single.startsWith("Strong's Concise Dictionary"),
        );
        final text = entry.paragraphs.map((p) => p.text).join('\n');
        expect(text, contains('public domain'));
        expect(text, contains('OpenScriptures'));
      }
      LicenseRegistry.reset();
    },
  );

  test('the STEPBible lexicon credit, link and changes are registered on every '
      'platform', () async {
    for (final isWeb in [false, true]) {
      LicenseRegistry.reset();
      registerAdditionalLicenses(isWeb: isWeb);
      final entries = await LicenseRegistry.licenses.toList();
      final entry = entries.singleWhere(
        (e) => e.packages.single.startsWith('STEPBible Data'),
      );
      final text = entry.paragraphs.map((p) => p.text).join('\n');
      // What CC BY 4.0 and STEPBible's terms ask for.
      expect(text, contains('Tyndale House Cambridge'));
      expect(text, contains('CC BY 4.0'));
      expect(text, contains('STEPBible.github.io/STEPBible-Data'));
      expect(text, contains('Changes made for this app'));
      expect(text, contains('machine-translated into German'));
    }
    LicenseRegistry.reset();
  });

  test('the UBS dictionaries credit, licence, link and changes are registered '
      'on every platform', () async {
    for (final isWeb in [false, true]) {
      LicenseRegistry.reset();
      registerAdditionalLicenses(isWeb: isWeb);
      final entries = await LicenseRegistry.licenses.toList();
      final entry = entries.singleWhere(
        (e) => e.packages.single.startsWith('UBS Dictionaries'),
      );
      final text = entry.paragraphs.map((p) => p.text).join('\n');
      // What CC BY-SA 4.0 and the UBS attribution lines ask for.
      expect(text, contains('© United Bible Societies, 2023'));
      expect(text, contains('Semantic Dictionary of Biblical Hebrew'));
      expect(text, contains('Louw, Eugene Albert Nida'));
      expect(text, contains('CC BY-SA 4.0'));
      expect(text, contains('github.com/ubsicap/ubs-open-license'));
      expect(text, contains('Changes made for this app'));
    }
    LicenseRegistry.reset();
  });
}
