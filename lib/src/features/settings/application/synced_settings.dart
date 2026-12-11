import 'package:basic_bible/src/features/annotations/application/view_models/annotation_preferences_view_models.dart';
import 'package:basic_bible/src/features/memory/application/view_models/memory_preferences_view_models.dart';
import 'package:basic_bible/src/features/reader/application/view_models/reader_preferences_view_models.dart';
import 'package:basic_bible/src/features/settings/application/view_models/app_launch_preferences_view_models.dart';
import 'package:basic_bible/src/features/settings/application/view_models/book_name_view_models.dart';
import 'package:basic_bible/src/features/settings/application/view_models/language_view_model.dart';
import 'package:basic_bible/src/features/settings/application/view_models/reader_display_preferences_view_models.dart';
import 'package:basic_bible/src/features/settings/application/view_models/theme_view_model.dart';
import 'package:basic_bible/src/services/font_size_service.dart';
import 'package:basic_bible/src/services/line_spacing_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderBase;
import 'package:shared_preferences/shared_preferences.dart';

/// A preference that follows the user to their other devices (#103).
///
/// [key] is the SharedPreferences key the app already saves it under; sync
/// works on those values directly, so the setting's own code is unchanged.
/// [watch] tells the change tracker when the user edits it; [reload] makes
/// the running app show a value that a sync wrote.
class SyncedSetting {
  const SyncedSetting({
    required this.key,
    required this.watch,
    required this.reload,
  });

  /// A setting owned by a Riverpod provider that reads its preference when
  /// created; by default invalidating the provider re-reads it. Pass
  /// [reload] for providers that load asynchronously, so the app does not
  /// flash the default value while they reload.
  SyncedSetting.provider(
    String key,
    ProviderBase<Object?> provider, {
    void Function(Ref ref)? reload,
  }) : this(
         key: key,
         watch: (ref, onChange) =>
             ref.listen(provider, (_, _) => onChange()).close,
         reload: reload == null
             ? (ref, _) => ref.invalidate(provider)
             : (ref, _) => reload(ref),
       );

  /// A setting owned by an app-wide service exposing a [ValueListenable].
  SyncedSetting.service(
    String key,
    ValueListenable<Object?> Function() listenable,
    void Function(SharedPreferences prefs) load,
  ) : this(
        key: key,
        watch: (ref, onChange) {
          final target = listenable();
          target.addListener(onChange);
          return () => target.removeListener(onChange);
        },
        reload: (_, prefs) => load(prefs),
      );

  final String key;

  /// Calls `onChange` whenever the in-app value changes; returns a function
  /// that stops watching.
  final VoidCallback Function(Ref ref, VoidCallback onChange) watch;
  final void Function(Ref ref, SharedPreferences prefs) reload;
}

/// Every setting that syncs. Anything not listed stays on the device:
/// sync mode and account state, split-view layout, window/session state,
/// the selected reader font (imported fonts are files on this device), the
/// developer catalog URL, the dummy-login switch, caches and history.
///
/// Adding a setting here is all that is needed to sync it.
final List<SyncedSetting> syncedSettings = [
  // Appearance and language.
  SyncedSetting.provider(
    'themeMode',
    themeProvider,
    reload: (ref) => ref.read(themeProvider.notifier).reload(),
  ),
  SyncedSetting.provider(
    'languageCode',
    languageProvider,
    reload: (ref) => ref.read(languageProvider.notifier).reload(),
  ),
  SyncedSetting.provider('reader_book_name_mode', bookNameModeProvider),
  SyncedSetting.provider(
    'app_open_bible_tab_by_default',
    openBibleTabByDefaultProvider,
  ),

  // Reader text.
  SyncedSetting.service(
    FontSizeService.prefsKey,
    () => FontSizeService.instance.notifier,
    FontSizeService.instance.load,
  ),
  SyncedSetting.service(
    LineSpacingService.prefsKey,
    () => LineSpacingService.instance.notifier,
    LineSpacingService.instance.load,
  ),
  SyncedSetting.provider('reader_layout_mode', readerLayoutModeProvider),
  SyncedSetting.provider(
    'reader_continuous_scrolling',
    continuousScrollingProvider,
  ),
  SyncedSetting.provider(
    'reader_show_book_introductions',
    showBookIntroductionsProvider,
  ),
  SyncedSetting.provider(
    'reader_show_verse_selector',
    showVerseSelectorProvider,
  ),
  SyncedSetting.provider('reader_bold_divine_name', boldDivineNameProvider),
  SyncedSetting.provider(
    'reader_bold_words_of_jesus',
    boldWordsOfJesusProvider,
  ),
  SyncedSetting.provider(
    'reader_underline_proper_names',
    underlineProperNamesProvider,
  ),
  SyncedSetting.provider(
    'reader_underline_word_metadata',
    underlineWordMetadataProvider,
  ),
  SyncedSetting.provider(
    'reader_bracket_translator_additions',
    bracketTranslatorAdditionsProvider,
  ),
  SyncedSetting.provider(
    'reader_use_source_bold_styling',
    useSourceBoldStylingProvider,
  ),
  SyncedSetting.provider(
    'reader_show_source_details',
    showSourceDetailsProvider,
  ),

  // Notes.
  SyncedSetting.provider(
    'notes_confirm_remove_linked_verse',
    confirmRemoveLinkedVerseProvider,
  ),
  SyncedSetting.provider(
    'notes_show_across_translations',
    showNotesAcrossTranslationsProvider,
  ),

  // Memory game. (Its tag filter stays on the device.)
  SyncedSetting.provider(MemoryPrefsKeys.mode, memoryGameModeProvider),
  SyncedSetting.provider(
    MemoryPrefsKeys.difficulty,
    memoryDifficultyProvider,
  ),
  SyncedSetting.provider(MemoryPrefsKeys.dailyGoal, memoryDailyGoalProvider),
  SyncedSetting.provider(MemoryPrefsKeys.hearts, memoryHeartsEnabledProvider),
];

/// The keys of [syncedSettings].
final Set<String> syncedSettingKeys = {
  for (final setting in syncedSettings) setting.key,
};
