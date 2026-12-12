import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/write_assetlinks.dart';

final _a = List.filled(32, 'AB').join(':');
final _b = List.filled(32, '0f').join(':');

void main() {
  test('writes every fingerprint for the package, upper-cased', () {
    final json = jsonDecode(assetLinksJson('ca.example.app', ' $_a , $_b ')!);
    expect(json, [
      {
        'relation': ['delegate_permission/common.handle_all_urls'],
        'target': {
          'namespace': 'android_app',
          'package_name': 'ca.example.app',
          'sha256_cert_fingerprints': [_a, _b.toUpperCase()],
        },
      },
    ]);
  });

  test('no fingerprint writes nothing', () {
    expect(assetLinksJson('ca.example.app', ''), isNull);
    expect(assetLinksJson('ca.example.app', ' , '), isNull);
  });

  test('a malformed fingerprint is refused', () {
    for (final bad in ['AB:CD', '${_a}:AB', _a.replaceAll(':', ''), 'zz']) {
      expect(
        () => assetLinksJson('ca.example.app', bad),
        throwsFormatException,
        reason: bad,
      );
    }
  });
}
