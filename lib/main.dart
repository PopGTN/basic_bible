import 'package:drift/drift.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'src/app.dart';
import 'src/features/settings/application/view_models/reader_font_view_models.dart';
import 'src/features/settings/data/reader_font_repository.dart';
import 'src/services/additional_licenses.dart';
import 'src/platform/runtime_support.dart';
import 'src/services/font_size_service.dart';
import 'src/services/line_spacing_service.dart';
import 'src/services/shared_preferences_provider.dart';
import 'package:basic_bible/src/services/trusted_clock.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Each Bible translation intentionally has its own TranslationDatabase
  // instance (one per SQLite file). Drift's duplicate-database check fires on
  // any second instantiation of the same generated class, which is a
  // false-positive for this multi-file architecture.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  // Licenses Flutter can't collect from pub (e.g. sql.js on web), #88.
  registerAdditionalLicenses();
  // Bootstrap prefs before runApp so startup routing and tab selection can
  // read their persisted values synchronously instead of flashing the wrong UI.
  final prefs = await SharedPreferences.getInstance();
  FontSizeService.instance.load(prefs);
  TrustedClock.instance.load(prefs);
  LineSpacingService.instance.load(prefs);
  // Load only the saved reader font (default: bundled Gentium Plus) so the
  // first frame uses it.
  final fontRepository = ReaderFontRepository(prefs);
  await fontRepository.restore();
  registerBundledFontLicenses();
  await configurePlatformServices();
  setupPlatformWindow();
  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        readerFontRepositoryProvider.overrideWithValue(fontRepository),
      ],
      child: const MyApp(),
    ),
  );
}
