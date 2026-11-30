import 'package:basic_bible/src/features/settings/application/view_models/language_view_model.dart';
import 'package:basic_bible/src/services/shared_preferences_provider.dart';
import 'package:basic_bible/src/utils/reference_utils.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Which names the reader shows for Bible books (#99). Defaults to the names
/// written in the Bible translation itself.
final bookNameModeProvider =
    StateNotifierProvider<BookNameModeNotifier, BookNameMode>((ref) {
      return BookNameModeNotifier(ref.read(sharedPreferencesProvider));
    });

class BookNameModeNotifier extends StateNotifier<BookNameMode> {
  BookNameModeNotifier(this._prefs) : super(_read(_prefs));

  static const _prefKey = 'reader_book_name_mode';
  final SharedPreferences _prefs;

  static BookNameMode _read(SharedPreferences prefs) {
    final saved = prefs.getString(_prefKey);
    return BookNameMode.values.where((m) => m.name == saved).firstOrNull ??
        BookNameMode.translation;
  }

  Future<void> setMode(BookNameMode mode) async {
    await _prefs.setString(_prefKey, mode.name);
    state = mode;
  }
}

/// The setting combined with the app language. Reading it also publishes it
/// to [BookNameStyle.current], which the reference formatters use, so the app
/// root watches this provider to keep that in sync.
final bookNameStyleProvider = Provider<BookNameStyle>((ref) {
  final style = BookNameStyle(
    mode: ref.watch(bookNameModeProvider),
    languageCode: ref.watch(languageProvider),
  );
  BookNameStyle.current = style;
  return style;
});
