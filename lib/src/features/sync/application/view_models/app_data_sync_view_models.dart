import 'dart:async';

import 'package:basic_bible/src/features/reader/application/view_models/reader_session_view_models.dart';
import 'package:basic_bible/src/features/settings/application/synced_settings.dart';
import 'package:basic_bible/src/features/sync/application/view_models/sync_choices_view_models.dart';
import 'package:basic_bible/src/features/sync/application/view_models/sync_view_models.dart';
import 'package:basic_bible/src/features/sync/data/reading_position_sync_repository.dart';
import 'package:basic_bible/src/features/sync/data/settings_sync_repository.dart';
import 'package:basic_bible/src/features/sync/data/settings_sync_store.dart';
import 'package:basic_bible/src/features/sync/models/reading_position.dart';
import 'package:basic_bible/src/features/sync/models/sync_choices.dart';
import 'package:basic_bible/src/services/shared_preferences_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:basic_bible/src/services/trusted_clock.dart';

final settingsSyncStoreProvider = Provider<SettingsSyncStore>((ref) {
  return SettingsSyncStore(
    ref.read(sharedPreferencesProvider),
    keys: syncedSettingKeys,
  );
});

final settingsSyncRepositoryProvider = Provider<SettingsSyncRepository>((ref) {
  return SettingsSyncRepository(
    store: ref.watch(settingsSyncStoreProvider),
    api: ref.watch(driveAppDataFileApiProvider),
    onApplied: (keys) => reloadSyncedSettings(ref, keys),
  );
});

final readingPositionStoreProvider = Provider<ReadingPositionStore>((ref) {
  return ReadingPositionStore(ref.read(sharedPreferencesProvider));
});

final readingPositionSyncRepositoryProvider =
    Provider<ReadingPositionSyncRepository>((ref) {
      return ReadingPositionSyncRepository(
        store: ref.watch(readingPositionStoreProvider),
        api: ref.watch(driveAppDataFileApiProvider),
        onOffer: (position) =>
            ref.read(readingPositionOfferProvider.notifier).state = position,
      );
    });

/// A newer reading position from another device, waiting for the user to
/// accept ("Continue reading") or ignore it. Null when there is none.
final readingPositionOfferProvider = StateProvider<ReadingPosition?>(
  (ref) => null,
);

/// Makes the running app show settings a sync just wrote.
void reloadSyncedSettings(Ref ref, Set<String> keys) {
  final prefs = ref.read(sharedPreferencesProvider);
  for (final setting in syncedSettings) {
    if (keys.contains(setting.key)) setting.reload(ref, prefs);
  }
}

/// Records edits to synced settings and reader moves so the next sync knows
/// what changed here and when. Read once at startup (see `MyApp`).
///
/// - A settings edit is stamped with its edit time and schedules a
///   (debounced) sync, like a note edit.
/// - A reader move is stamped too, but only marks sync as pending: turning
///   pages must not wake the radio. It goes out with the next sync, which
///   the app also requests when it goes to the background.
final syncChangeTrackerProvider = Provider<void>((ref) {
  final settingsStore = ref.read(settingsSyncStoreProvider);
  final positionStore = ref.read(readingPositionStoreProvider);
  int now() => TrustedClock.instance.nowMillis();

  for (final setting in syncedSettings) {
    final stop = setting.watch(ref, () {
      // Some settings update their in-app state just before saving, in the
      // same synchronous step; look one microtask later, once it is saved.
      scheduleMicrotask(() {
        // Equal to the baseline means a sync just applied it: not an edit.
        if (!settingsStore.differsFromBaseline(setting.key)) return;
        settingsStore.recordLocalChange(setting.key, now());
        ref
            .read(localChangeSyncTriggerProvider(SyncDataType.settings))
            .schedule();
      });
    });
    ref.onDispose(stop);
  }

  ref.listen(currentReferenceProvider, (previous, next) {
    if (previous == next) return;
    // Always stamped, so the right position goes out if reading-position
    // sync is turned on later; only marks sync pending while it is on.
    positionStore.recordMove(now());
    if (ref.read(syncChoicesProvider).isOn(SyncDataType.readingPosition)) {
      ref.read(syncControllerProvider.notifier).markLocalChange();
    }
  });
  // currentReferenceProvider is declared scoped (split view overrides it), so
  // Riverpod requires every provider that listens to it to say so.
}, dependencies: [currentReferenceProvider]);
