import 'package:basic_bible/src/features/prayer/application/prayer_list_view_model.dart';
import 'package:basic_bible/src/features/prayer/data/prayer_activity_store.dart';
import 'package:basic_bible/src/features/prayer/data/prayer_list_repository.dart';
import 'package:basic_bible/src/features/prayer/models/prayer_item.dart';
import 'package:basic_bible/src/features/sync/application/view_models/sync_view_models.dart'
    show localChangeSyncTriggerProvider;
import 'package:basic_bible/src/features/sync/models/sync_choices.dart';
import 'package:basic_bible/src/services/shared_preferences_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

final prayerListRepositoryProvider = Provider<PrayerListRepository>((ref) {
  return PrayerListRepository(ref.read(sharedPreferencesProvider));
});

final prayerListProvider =
    StateNotifierProvider<PrayerListNotifier, List<PrayerItem>>((ref) {
      return PrayerListNotifier(
        ref.read(prayerListRepositoryProvider),
        syncTrigger: ref.read(
          localChangeSyncTriggerProvider(SyncDataType.prayerList),
        ),
      );
    });

/// When each prayer was last prayed for, on this device only.
final prayerActivityStoreProvider = Provider<PrayerActivityStore>(
  (ref) => PrayerActivityStore(ref.read(sharedPreferencesProvider)),
);
