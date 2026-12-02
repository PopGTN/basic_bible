import 'package:basic_bible/src/features/sync/models/sync_choices.dart';
import 'package:basic_bible/src/services/shared_preferences_provider.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Saves and exposes [SyncChoices]. Read synchronously from the already
/// loaded SharedPreferences, so the first sync pass already honours them.
class SyncChoicesController extends StateNotifier<SyncChoices> {
  SyncChoicesController(this._prefs) : super(_read(_prefs));

  static const syncEverythingKey = 'sync_everything';
  static const selectedTypesKey = 'sync_selected_types';

  final SharedPreferences _prefs;

  static SyncChoices _read(SharedPreferences prefs) {
    final names = prefs.getStringList(selectedTypesKey);
    return SyncChoices(
      syncEverything: prefs.getBool(syncEverythingKey) ?? true,
      selected: names == null
          ? null
          : {
              // Names this version does not know are ignored.
              for (final type in SyncDataType.values)
                if (names.contains(type.name)) type,
            },
    );
  }

  Future<void> setSyncEverything(bool value) async {
    state = state.copyWith(syncEverything: value);
    await _prefs.setBool(syncEverythingKey, value);
  }

  Future<void> setTypeEnabled(SyncDataType type, bool enabled) async {
    final selected = {...state.selected};
    enabled ? selected.add(type) : selected.remove(type);
    await _save(state.copyWith(selected: selected));
  }

  /// Stops syncing [types] on this device and keeps everything else as it
  /// is (used after deleting data, so a sync does not bring it straight
  /// back). Turns "Sync everything" off if it covered any of them.
  Future<void> turnOff(Set<SyncDataType> types) async {
    final remaining = state.enabled.difference(types);
    final coversAny =
        state.syncEverything &&
        types.any((t) => !SyncChoices.optInTypes.contains(t));
    await _save(
      SyncChoices(
        syncEverything: coversAny ? false : state.syncEverything,
        selected: {...state.selected.difference(types), ...remaining},
      ),
    );
  }

  Future<void> _save(SyncChoices choices) async {
    state = choices;
    await _prefs.setBool(syncEverythingKey, choices.syncEverything);
    await _prefs.setStringList(selectedTypesKey, [
      for (final type in choices.selected) type.name,
    ]);
  }
}

final syncChoicesProvider =
    StateNotifierProvider<SyncChoicesController, SyncChoices>(
      (ref) => SyncChoicesController(ref.read(sharedPreferencesProvider)),
    );
