import 'package:basic_bible/src/features/prayer/data/prayer_list_repository.dart';
import 'package:basic_bible/src/features/prayer/models/prayer_item.dart';
import 'package:basic_bible/src/features/sync/application/auto_sync_scheduler.dart';
import 'package:flutter_riverpod/legacy.dart';

/// The visible prayer list. Every change is saved on the device first and
/// then asks for a (debounced) Google Drive sync.
///
/// Removed entries stay in storage as hidden tombstones so the removal syncs;
/// [state] only ever holds entries that are not removed.
class PrayerListNotifier extends StateNotifier<List<PrayerItem>> {
  PrayerListNotifier(
    this._repository, {
    NoteSyncTrigger? syncTrigger,
    int Function()? clock,
  }) : _syncTrigger = syncTrigger ?? const NoOpNoteSyncTrigger(),
       _clock = clock ?? (() => DateTime.now().millisecondsSinceEpoch),
       super(_visible(_repository.readAll()));

  final PrayerListRepository _repository;
  final NoteSyncTrigger _syncTrigger;
  final int Function() _clock;
  int _counter = 0;

  static List<PrayerItem> _visible(List<PrayerItem> all) => [
    for (final item in all)
      if (!item.deleted) item,
  ];

  /// Re-reads the list after a sync changed it from another device.
  void reload() => state = _visible(_repository.readAll());

  /// Adds [text] to the end of the list. Returns false if it was blank.
  Future<bool> add(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return false;
    final now = _clock();
    await _commit([
      ..._repository.readAll(),
      PrayerItem(
        // Time plus a counter: unique across devices without a uuid package.
        id: '${DateTime.now().microsecondsSinceEpoch}-${_counter++}',
        text: trimmed,
        createdAt: now,
        updatedAt: now,
      ),
    ]);
    return true;
  }

  Future<void> remove(String id) async {
    final now = _clock();
    await _commit([
      for (final item in _repository.readAll())
        item.id == id && !item.deleted
            ? item.copyWith(deleted: true, updatedAt: now)
            : item,
    ]);
  }

  /// Puts a removed [item] back in its old place (used by "Undo").
  Future<void> restore(PrayerItem item) async {
    final now = _clock();
    final all = _repository.readAll();
    final exists = all.any((existing) => existing.id == item.id);
    await _commit([
      for (final existing in all)
        existing.id == item.id
            ? existing.copyWith(deleted: false, updatedAt: now)
            : existing,
      if (!exists) item.copyWith(deleted: false, updatedAt: now),
    ]);
  }

  Future<void> _commit(List<PrayerItem> all) async {
    await _repository.writeAll(all);
    state = _visible(_repository.readAll());
    _syncTrigger.schedule();
  }
}
