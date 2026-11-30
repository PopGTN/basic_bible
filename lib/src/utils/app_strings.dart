import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';

/// The app's translated strings for code that has no [BuildContext], such as
/// download and import errors raised in the data layer.
///
/// [languageCode] is kept in step with the language setting by the app root.
/// Prefer `AppLocalizations.of(context)` anywhere a context is available.
class AppStrings {
  AppStrings._();

  static String languageCode = 'en';

  static String? _cachedCode;
  static AppLocalizations? _cached;

  static AppLocalizations get current {
    if (_cachedCode == languageCode) return _cached!;
    final locale = Locale(languageCode);
    _cachedCode = languageCode;
    return _cached = AppLocalizations.delegate.isSupported(locale)
        ? lookupAppLocalizations(locale)
        : lookupAppLocalizations(const Locale('en'));
  }
}
