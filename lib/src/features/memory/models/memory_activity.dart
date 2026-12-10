import 'dart:convert';

import 'package:basic_bible/src/features/memory/models/memory_days.dart';
import 'package:basic_bible/src/features/sync/models/lww.dart';

/// What one device practised on one day: the XP earned and exercises done.
///
/// Keyed by day *and* device, so each device only ever writes its own
/// records and two devices practising on the same day never overwrite each
/// other: the day's XP is the sum over devices. Feeds the daily goal and the
/// streak.
class MemoryActivityDay implements LwwRecord {
  const MemoryActivityDay({
    required this.day,
    required this.deviceId,
    required this.updatedAt,
    this.xp = 0,
    this.exercises = 0,
    this.unknownFields = const {},
  });

  /// Local date, `yyyy-MM-dd` ([memoryDayKey]).
  final String day;
  final String deviceId;
  final int xp;
  final int exercises;
  @override
  final int updatedAt;
  final Map<String, Object?> unknownFields;

  static String keyFor(String day, String deviceId) => '$day#$deviceId';

  @override
  String get key => keyFor(day, deviceId);

  /// Practice is never "un-done", so there are no tombstones.
  @override
  bool get removed => false;

  MemoryActivityDay add({
    required int xp,
    required int exercises,
    required int updatedAt,
  }) => MemoryActivityDay(
    day: day,
    deviceId: deviceId,
    xp: this.xp + xp,
    exercises: this.exercises + exercises,
    updatedAt: updatedAt,
    unknownFields: unknownFields,
  );

  static const _knownKeys = {'day', 'device', 'xp', 'exercises', 'updatedAt'};

  @override
  Map<String, Object?> toJson() => {
    'day': day,
    'device': deviceId,
    'xp': xp,
    'exercises': exercises,
    'updatedAt': updatedAt,
    for (final key in unknownFields.keys.toList()..sort())
      key: unknownFields[key],
  };

  String toJsonString() => jsonEncode(toJson());

  static MemoryActivityDay? tryFromJson(Object? json) {
    if (json is! Map) return null;
    final day = json['day'];
    final deviceId = json['device'];
    final updatedAt = json['updatedAt'];
    if (day is! String || parseMemoryDay(day) == null) return null;
    if (deviceId is! String || deviceId.isEmpty || updatedAt is! int) {
      return null;
    }
    final xp = json['xp'];
    final exercises = json['exercises'];
    return MemoryActivityDay(
      day: day,
      deviceId: deviceId,
      xp: xp is int && xp >= 0 ? xp : 0,
      exercises: exercises is int && exercises >= 0 ? exercises : 0,
      updatedAt: updatedAt,
      unknownFields: {
        for (final MapEntry(:key, :value) in json.entries)
          if (key is String && !_knownKeys.contains(key)) key: value,
      },
    );
  }

  static MemoryActivityDay? tryParse(String raw) {
    try {
      return tryFromJson(jsonDecode(raw));
    } catch (_) {
      return null;
    }
  }

  @override
  bool operator ==(Object other) =>
      other is MemoryActivityDay &&
      jsonEncode(other.toJson()) == jsonEncode(toJson());

  @override
  int get hashCode => Object.hash(day, deviceId, xp, exercises, updatedAt);
}

/// XP earned on [day] across all devices.
int memoryXpOn(Iterable<MemoryActivityDay> activity, MemoryDay day) {
  final key = memoryDayKey(day);
  var total = 0;
  for (final record in activity) {
    if (record.day == key) total += record.xp;
  }
  return total;
}

/// Days practised in a row.
class MemoryStreak {
  const MemoryStreak({
    required this.current,
    required this.best,
    required this.practisedToday,
  });

  static const none = MemoryStreak(current: 0, best: 0, practisedToday: false);

  /// Consecutive days up to today, or up to yesterday while today has not
  /// been practised yet (the streak is still alive until midnight).
  final int current;
  final int best;
  final bool practisedToday;
}

/// The streak from the days with any practice (XP > 0) on any device.
MemoryStreak computeMemoryStreak(
  Iterable<MemoryActivityDay> activity,
  MemoryDay today,
) {
  final days = <MemoryDay>{
    for (final record in activity)
      if (record.xp > 0)
        if (parseMemoryDay(record.day) case final day?) day,
  }.toList()..sort((a, b) => memoryDaysBetween(b, a));
  if (days.isEmpty) return MemoryStreak.none;

  var best = 1;
  var run = 1;
  for (var i = 1; i < days.length; i++) {
    run = memoryDaysBetween(days[i - 1], days[i]) == 1 ? run + 1 : 1;
    if (run > best) best = run;
  }

  final practisedToday = days.contains(today);
  final anchor = practisedToday ? today : addMemoryDays(today, -1);
  var current = 0;
  final set = days.toSet();
  for (var day = anchor; set.contains(day); day = addMemoryDays(day, -1)) {
    current++;
  }
  return MemoryStreak(
    current: current,
    best: best,
    practisedToday: practisedToday,
  );
}
