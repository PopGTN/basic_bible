// "Highlight Strong's Words" is on by default again: tagged words show which
// words can be looked up. Someone who turned it off keeps it off.

import 'package:basic_bible/src/features/settings/application/view_models/reader_display_preferences_view_models.dart';
import 'package:basic_bible/src/services/shared_preferences_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> _container(Map<String, Object> values) async {
  SharedPreferences.setMockInitialValues(values);
  final prefs = await SharedPreferences.getInstance();
  return ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
  );
}

void main() {
  test('on by default', () async {
    final c = await _container({});
    addTearDown(c.dispose);
    expect(c.read(underlineWordMetadataProvider), isTrue);
  });

  test('a saved "off" is kept', () async {
    final c = await _container({'reader_underline_word_metadata': false});
    addTearDown(c.dispose);
    expect(c.read(underlineWordMetadataProvider), isFalse);
  });

  test('turning it off persists across launches', () async {
    final c = await _container({});
    addTearDown(c.dispose);
    await c.read(underlineWordMetadataProvider.notifier).setEnabled(false);
    expect(
      c
          .read(sharedPreferencesProvider)
          .getBool('reader_underline_word_metadata'),
      isFalse,
    );
  });
}
