import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/sync/application/view_models/sync_choices_view_models.dart';
import 'package:basic_bible/src/features/sync/application/view_models/sync_view_models.dart';
import 'package:basic_bible/src/features/sync/models/sync_choices.dart';
import 'package:basic_bible/src/features/sync/presentation/delete_data_screen.dart';
import 'package:basic_bible/src/widgets/app_back_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// "Choose what to sync", like Chrome's: one "Sync everything" switch and,
/// when that is off, a switch per kind of data. Opt-in types (imported hymn
/// book files) have their own switch either way. The choice is per device.
class SyncChoicesScreen extends ConsumerWidget {
  const SyncChoicesScreen({super.key});

  static const routePath = '/home/settings/sync';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final choices = ref.watch(syncChoicesProvider);
    final controller = ref.read(syncChoicesProvider.notifier);

    // Something newly turned on syncs soon (debounced, so flipping several
    // switches costs one pass); turning something off needs no network.
    void syncSoonIfOn(SyncDataType type) =>
        ref.read(localChangeSyncTriggerProvider(type)).schedule();

    Widget typeSwitch(SyncDataType type, {bool indent = false}) {
      final optIn = SyncChoices.optInTypes.contains(type);
      final required = SyncChoices.requires[type];
      final available = required == null || choices.isOn(required);
      // Regular types are locked on while "Sync everything" is on, as in
      // Chrome; opt-in types only follow their own switch.
      final editable = available && (optIn || !choices.syncEverything);
      return SwitchListTile(
        contentPadding: EdgeInsets.only(left: indent ? 56 : 16, right: 16),
        secondary: indent ? null : Icon(_icon(type)),
        title: Text(syncDataTypeTitle(t, type)),
        subtitle: Text(_subtitle(t, type)),
        value: choices.isOn(type),
        onChanged: editable
            ? (value) async {
                await controller.setTypeEnabled(type, value);
                if (value) syncSoonIfOn(type);
              }
            : null,
      );
    }

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(fallbackRoute: '/home/settings'),
        title: Text(t.syncChooseTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          SwitchListTile(
            title: Text(t.syncEverythingTitle),
            subtitle: Text(t.syncEverythingSubtitle),
            value: choices.syncEverything,
            onChanged: (value) async {
              await controller.setSyncEverything(value);
              if (value) syncSoonIfOn(SyncDataType.notes);
            },
          ),
          const Divider(),
          for (final type in SyncDataType.values)
            typeSwitch(type, indent: SyncChoices.requires.containsKey(type)),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              t.syncChooseFooter,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.delete_outline),
            title: Text(t.deleteDataTitle),
            subtitle: Text(t.deleteDataEntrySubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(DeleteDataScreen.routePath),
          ),
        ],
      ),
    );
  }

  static IconData _icon(SyncDataType type) => switch (type) {
    SyncDataType.notes => Icons.edit_note,
    SyncDataType.prayerList => Icons.favorite_border,
    SyncDataType.memoryVerses => Icons.psychology_outlined,
    SyncDataType.settings => Icons.settings_outlined,
    SyncDataType.readingPosition => Icons.bookmark_border,
    SyncDataType.hymnFavorites => Icons.star_border,
    SyncDataType.hymnBooks => Icons.library_music_outlined,
    SyncDataType.importedHymnBooks => Icons.upload_file,
  };

  static String _subtitle(AppLocalizations t, SyncDataType type) =>
      switch (type) {
        SyncDataType.notes => t.syncTypeNotesSubtitle,
        SyncDataType.prayerList => t.syncTypePrayerListSubtitle,
        SyncDataType.memoryVerses => t.syncTypeMemoryVersesSubtitle,
        SyncDataType.settings => t.syncTypeSettingsSubtitle,
        SyncDataType.readingPosition => t.syncTypeReadingPositionSubtitle,
        SyncDataType.hymnFavorites => t.syncTypeHymnFavoritesSubtitle,
        SyncDataType.hymnBooks => t.syncTypeHymnBooksSubtitle,
        SyncDataType.importedHymnBooks => t.syncTypeImportedHymnBooksSubtitle,
      };
}

/// The user-facing name of a kind of synced data.
String syncDataTypeTitle(AppLocalizations t, SyncDataType type) =>
    switch (type) {
      SyncDataType.notes => t.syncTypeNotes,
      SyncDataType.prayerList => t.syncTypePrayerList,
      SyncDataType.memoryVerses => t.syncTypeMemoryVerses,
      SyncDataType.settings => t.syncTypeSettings,
      SyncDataType.readingPosition => t.syncTypeReadingPosition,
      SyncDataType.hymnFavorites => t.syncTypeHymnFavorites,
      SyncDataType.hymnBooks => t.syncTypeHymnBooks,
      SyncDataType.importedHymnBooks => t.syncTypeImportedHymnBooks,
    };

/// One-line summary for the settings tile: "Everything", "2 of 6", "Nothing".
String syncChoicesSummary(AppLocalizations t, SyncChoices choices) {
  if (choices.syncEverything) return t.syncChooseEverything;
  final count = SyncChoices.regularTypes.where(choices.isOn).length;
  if (count == 0) return t.syncChooseNothing;
  return t.syncChooseSome(count, SyncChoices.regularTypes.length);
}
