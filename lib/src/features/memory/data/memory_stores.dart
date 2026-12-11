import 'dart:async';

import 'package:basic_bible/src/features/memory/models/memory_activity.dart';
import 'package:basic_bible/src/features/memory/models/memory_days.dart';
import 'package:basic_bible/src/features/memory/models/memory_progress.dart';
import 'package:basic_bible/src/features/memory/models/memory_verse.dart';
import 'package:basic_bible/src/features/sync/data/prefs_lww_store.dart';
import 'package:uuid/uuid.dart';

/// The user's memory passages (synced as `memory_verses.sync`).
class MemoryVerseStore extends PrefsLwwStore<MemoryVerse> {
  MemoryVerseStore(super.prefs, {super.clock})
    : super(prefsKey: storageKey, fromJson: MemoryVerse.tryFromJson);

  static const storageKey = 'memory_verses';

  /// The passages to show, newest first.
  List<MemoryVerse> live() => [
    for (final verse in readAll())
      if (!verse.deleted) verse,
  ]..sort(compareMemoryVerses);
}

/// How well each passage is known (synced as `memory_progress.sync`).
class MemoryProgressStore extends PrefsLwwStore<MemoryProgress> {
  MemoryProgressStore(super.prefs, {super.clock})
    : super(prefsKey: storageKey, fromJson: MemoryProgress.tryFromJson);

  static const storageKey = 'memory_progress';

  /// Live progress by passage id.
  Map<String, MemoryProgress> byVerse() => {
    for (final progress in readAll())
      if (!progress.deleted) progress.verseId: progress,
  };
}

/// What was practised per day and device (synced as
/// `memory_activity.sync`), plus this device's id.
class MemoryActivityStore extends PrefsLwwStore<MemoryActivityDay> {
  MemoryActivityStore(super.prefs, {super.clock, String Function()? newId})
    : _newId = newId ?? const Uuid().v4,
      super(prefsKey: storageKey, fromJson: MemoryActivityDay.tryFromJson);

  static const storageKey = 'memory_activity';

  /// Identifies this device's practice records. Device-only: never synced
  /// as a setting, and kept when the data is deleted.
  static const deviceIdKey = 'memory_device_id';

  final String Function() _newId;

  String get deviceId {
    final existing = preferences.getString(deviceIdKey);
    if (existing != null && existing.isNotEmpty) return existing;
    final created = _newId();
    unawaited(preferences.setString(deviceIdKey, created));
    return created;
  }

  /// Adds [xp] and [exercises] to this device's record for [day].
  Future<void> record(MemoryDay day, {required int xp, int exercises = 0}) {
    if (xp <= 0 && exercises <= 0) return Future.value();
    final key = memoryDayKey(day);
    final id = deviceId;
    final now = this.now();
    final existing = byKey(MemoryActivityDay.keyFor(key, id));
    return put(
      existing?.add(xp: xp, exercises: exercises, updatedAt: now) ??
          MemoryActivityDay(
            day: key,
            deviceId: id,
            xp: xp,
            exercises: exercises,
            updatedAt: now,
          ),
    );
  }
}
