import 'dart:convert';

import 'package:basic_bible/src/features/sync/models/lww.dart';

/// Highest mastery level. A passage at this level is reviewed once a month.
const int memoryMaxLevel = 6;

/// Mastery levels from which a passage counts as memorized.
const int memoryMasteredLevel = 5;

/// How well one memory passage is known, and when it is due for review
/// (spaced repetition). Keyed by the passage's id.
///
/// Kept in its own synced file, apart from the passage: playing changes it
/// all the time, and two devices that both played offline simply keep the
/// most recent review.
class MemoryProgress implements LwwRecord {
  const MemoryProgress({
    required this.verseId,
    required this.updatedAt,
    this.level = 0,
    this.dueDay,
    this.lastReviewedAt,
    this.reviews = 0,
    this.lapses = 0,
    this.deleted = false,
    this.unknownFields = const {},
  });

  final String verseId;

  /// 0 = new (never learned) … [memoryMaxLevel].
  final int level;

  /// Local date (`yyyy-MM-dd`) the next review is due; null while new.
  final String? dueDay;

  /// Milliseconds since epoch of the last time it was played.
  final int? lastReviewedAt;

  /// How many times it was played, and how many times it was forgotten
  /// (a failed review that cost a level).
  final int reviews;
  final int lapses;

  @override
  final int updatedAt;
  final bool deleted;
  final Map<String, Object?> unknownFields;

  @override
  String get key => verseId;

  @override
  bool get removed => deleted;

  bool get isNew => level == 0 && lastReviewedAt == null;

  bool get isMastered => level >= memoryMasteredLevel;

  MemoryProgress copyWith({
    int? level,
    String? dueDay,
    int? lastReviewedAt,
    int? reviews,
    int? lapses,
    bool? deleted,
    required int updatedAt,
  }) => MemoryProgress(
    verseId: verseId,
    level: level ?? this.level,
    dueDay: dueDay ?? this.dueDay,
    lastReviewedAt: lastReviewedAt ?? this.lastReviewedAt,
    reviews: reviews ?? this.reviews,
    lapses: lapses ?? this.lapses,
    deleted: deleted ?? this.deleted,
    updatedAt: updatedAt,
    unknownFields: unknownFields,
  );

  static const _knownKeys = {
    'verse',
    'level',
    'due',
    'reviewedAt',
    'reviews',
    'lapses',
    'updatedAt',
    'deleted',
  };

  @override
  Map<String, Object?> toJson() => {
    'verse': verseId,
    'level': level,
    if (dueDay != null) 'due': dueDay,
    if (lastReviewedAt != null) 'reviewedAt': lastReviewedAt,
    'reviews': reviews,
    'lapses': lapses,
    'updatedAt': updatedAt,
    'deleted': deleted,
    for (final key in unknownFields.keys.toList()..sort())
      key: unknownFields[key],
  };

  String toJsonString() => jsonEncode(toJson());

  static MemoryProgress? tryFromJson(Object? json) {
    if (json is! Map) return null;
    final verseId = json['verse'];
    final updatedAt = json['updatedAt'];
    if (verseId is! String || verseId.isEmpty || updatedAt is! int) {
      return null;
    }
    final level = json['level'];
    final due = json['due'];
    final reviewedAt = json['reviewedAt'];
    final reviews = json['reviews'];
    final lapses = json['lapses'];
    return MemoryProgress(
      verseId: verseId,
      level: level is int ? level.clamp(0, memoryMaxLevel) : 0,
      dueDay: due is String ? due : null,
      lastReviewedAt: reviewedAt is int ? reviewedAt : null,
      reviews: reviews is int && reviews >= 0 ? reviews : 0,
      lapses: lapses is int && lapses >= 0 ? lapses : 0,
      updatedAt: updatedAt,
      deleted: json['deleted'] == true,
      unknownFields: {
        for (final MapEntry(:key, :value) in json.entries)
          if (key is String && !_knownKeys.contains(key)) key: value,
      },
    );
  }

  static MemoryProgress? tryParse(String raw) {
    try {
      return tryFromJson(jsonDecode(raw));
    } catch (_) {
      return null;
    }
  }

  @override
  bool operator ==(Object other) =>
      other is MemoryProgress &&
      jsonEncode(other.toJson()) == jsonEncode(toJson());

  @override
  int get hashCode => Object.hash(verseId, updatedAt, level);
}
