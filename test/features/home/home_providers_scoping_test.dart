// The Home tab's providers read the reader's translation and location, which
// are scoped for split view, so Riverpod requires them to declare
// `dependencies:`. Without that the Home tab crashed on start ("depends on
// ... which may be scoped"). The widget tests override these providers, so
// this builds the real ones.

import 'dart:io';

import 'package:basic_bible/src/features/home/application/view_models/continue_reading_view_model.dart';
import 'package:basic_bible/src/features/verse_of_day/application/verse_of_day_view_model.dart';
import 'package:basic_bible/src/features/verse_of_day/application/verse_of_day_widget_sync.dart';
import 'package:basic_bible/src/services/shared_preferences_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProviderContainer container;

  setUp(() async {
    // The real providers start loading the Bible in the background; give that
    // an empty app directory instead of a missing plugin.
    final dir = Directory.systemTemp.createTempSync('home_scoping_');
    addTearDown(() => dir.deleteSync(recursive: true));
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => dir.path,
        );
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
  });

  tearDown(() => container.dispose());

  test('todaysVerseProvider builds', () {
    expect(() => container.read(todaysVerseProvider), returnsNormally);
  });

  test('verseOfDayOnProvider builds for a past day', () {
    expect(
      () =>
          container.read(verseOfDayOnProvider((year: 2026, month: 1, day: 31))),
      returnsNormally,
    );
  });

  test('continueReadingProvider builds', () {
    expect(() => container.read(continueReadingProvider), returnsNormally);
  });

  test('verseOfDayWidgetUpdaterProvider builds on Android', () {
    // Off Android it returns before reading anything.
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    expect(
      () => container.read(verseOfDayWidgetUpdaterProvider),
      returnsNormally,
    );
  });
}
