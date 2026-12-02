import 'dart:convert';

import 'package:basic_bible/src/features/sync/models/lww.dart';

/// Version of the prayer list file in Drive. App versions that only know an
/// older one leave the file alone instead of rewriting it, so raise it
/// whenever older versions would lose something by rewriting the file.
///
/// - 1: title only.
/// - 2: details, verse, answered. A version that knew only 1 dropped these
///   on every sync and uploaded the stripped list, which on a tie could
///   win and erase answers on every device.
const int prayerSyncSchema = 2;

/// A Bible passage attached to a prayer: one verse, a range within a
/// chapter ([endVerse]), or a whole chapter ([verse] null).
class PrayerVerse {
  const PrayerVerse({
    required this.bookId,
    required this.chapter,
    this.verse,
    this.endVerse,
  });

  final String bookId;
  final int chapter;
  final int? verse;
  final int? endVerse;

  Map<String, Object?> toJson() => {
    'book': bookId,
    'chapter': chapter,
    'verse': verse,
    'endVerse': endVerse,
  };

  static PrayerVerse? tryFromJson(Object? json) {
    if (json case {
      'book': final String bookId,
      'chapter': final int chapter,
    } when bookId.isNotEmpty && chapter > 0) {
      final verse = json['verse'];
      final endVerse = json['endVerse'];
      return PrayerVerse(
        bookId: bookId,
        chapter: chapter,
        verse: verse is int ? verse : null,
        endVerse: verse is int && endVerse is int && endVerse > verse
            ? endVerse
            : null,
      );
    }
    return null;
  }

  @override
  bool operator ==(Object other) =>
      other is PrayerVerse &&
      other.bookId == bookId &&
      other.chapter == chapter &&
      other.verse == verse &&
      other.endVerse == endVerse;

  @override
  int get hashCode => Object.hash(bookId, chapter, verse, endVerse);
}

/// One prayer: a person, event or request to remember, with optional
/// details and a Bible passage. Once answered it moves to the "Answered"
/// list ([answeredAt]).
///
/// A removed prayer is kept as a hidden tombstone ([deleted] == true) for a
/// while so the removal reaches the user's other devices through sync; the
/// UI never shows it.
///
/// When praying for it was last is deliberately *not* here: it changes on
/// every prayer session, and as part of the synced record it would let a
/// prayer session on one device overwrite an edit made on another.
class PrayerItem implements LwwRecord {
  const PrayerItem({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
    this.details = '',
    this.verse,
    this.answeredAt,
    this.answerNote = '',
    this.deleted = false,
    this.unknownFields = const {},
  });

  final String id;
  final String title;
  final String details;
  final PrayerVerse? verse;

  /// Milliseconds since epoch the prayer was marked answered; null while it
  /// is still being prayed for.
  final int? answeredAt;

  /// How it was answered, in the user's words.
  final String answerNote;

  /// Milliseconds since epoch. Orders the list (oldest first).
  final int createdAt;

  /// Milliseconds since epoch of the last change, removal included. The
  /// newest change wins when two devices disagree.
  @override
  final int updatedAt;
  final bool deleted;

  /// Fields written by a newer app version. Kept and written back as they
  /// are, so this version never deletes data it does not understand.
  final Map<String, Object?> unknownFields;

  bool get isAnswered => answeredAt != null;

  @override
  String get key => id;

  @override
  bool get removed => deleted;

  /// Content changes. [verse], [answeredAt] and [answerNote] take explicit
  /// values when given, so they can be cleared; use the `clear*` flags.
  PrayerItem copyWith({
    String? title,
    String? details,
    PrayerVerse? verse,
    bool clearVerse = false,
    int? answeredAt,
    bool clearAnswered = false,
    String? answerNote,
    bool? deleted,
    required int updatedAt,
  }) => PrayerItem(
    id: id,
    title: title ?? this.title,
    details: details ?? this.details,
    verse: clearVerse ? null : verse ?? this.verse,
    answeredAt: clearAnswered ? null : answeredAt ?? this.answeredAt,
    answerNote: clearAnswered ? '' : answerNote ?? this.answerNote,
    createdAt: createdAt,
    updatedAt: updatedAt,
    deleted: deleted ?? this.deleted,
    unknownFields: unknownFields,
  );

  static const _knownKeys = {
    'id',
    'text',
    'details',
    'verse',
    'answeredAt',
    'answerNote',
    'createdAt',
    'updatedAt',
    'deleted',
  };

  /// Key order is fixed so equal prayers always encode to the same text
  /// (the sync compares files by digest). The title stays under `text`, its
  /// name from before prayers had titles.
  @override
  Map<String, Object?> toJson() => {
    'id': id,
    'text': title,
    if (details.isNotEmpty) 'details': details,
    if (verse != null) 'verse': verse!.toJson(),
    if (answeredAt != null) 'answeredAt': answeredAt,
    if (answerNote.isNotEmpty) 'answerNote': answerNote,
    'createdAt': createdAt,
    'updatedAt': updatedAt,
    'deleted': deleted,
    for (final key in unknownFields.keys.toList()..sort())
      key: unknownFields[key],
  };

  String toJsonString() => jsonEncode(toJson());

  /// Returns null for anything that is not a usable prayer, so one damaged
  /// record never costs the user the rest of the list.
  static PrayerItem? tryFromJson(Object? json) {
    if (json is! Map) return null;
    final id = json['id'];
    final title = json['text'];
    if (id is! String || id.isEmpty || title is! String) return null;
    final deleted = json['deleted'] == true;
    if (!deleted && title.trim().isEmpty) return null;
    final createdAt = json['createdAt'];
    final updatedAt = json['updatedAt'];
    if (createdAt is! int) return null;
    final details = json['details'];
    final answeredAt = json['answeredAt'];
    final answerNote = json['answerNote'];
    return PrayerItem(
      id: id,
      title: title,
      details: details is String ? details : '',
      verse: PrayerVerse.tryFromJson(json['verse']),
      answeredAt: answeredAt is int ? answeredAt : null,
      answerNote: answerNote is String ? answerNote : '',
      createdAt: createdAt,
      updatedAt: updatedAt is int ? updatedAt : createdAt,
      deleted: deleted,
      unknownFields: {
        for (final MapEntry(:key, :value) in json.entries)
          if (key is String && !_knownKeys.contains(key)) key: value,
      },
    );
  }

  static PrayerItem? tryParse(String raw) {
    try {
      return tryFromJson(jsonDecode(raw));
    } catch (_) {
      return null;
    }
  }

  @override
  bool operator ==(Object other) =>
      other is PrayerItem &&
      other.id == id &&
      other.title == title &&
      other.details == details &&
      other.verse == verse &&
      other.answeredAt == answeredAt &&
      other.answerNote == answerNote &&
      other.createdAt == createdAt &&
      other.updatedAt == updatedAt &&
      other.deleted == deleted &&
      _sameUnknown(other.unknownFields, unknownFields);

  @override
  int get hashCode => Object.hash(
    id,
    title,
    details,
    verse,
    answeredAt,
    answerNote,
    createdAt,
    updatedAt,
    deleted,
  );
}

/// Unknown fields can hold nested JSON, which `==` compares by identity;
/// their encoded text is what matters.
bool _sameUnknown(Map<String, Object?> a, Map<String, Object?> b) =>
    identical(a, b) ||
    (a.isEmpty && b.isEmpty) ||
    jsonEncode({for (final k in a.keys.toList()..sort()) k: a[k]}) ==
        jsonEncode({for (final k in b.keys.toList()..sort()) k: b[k]});

/// Oldest first; the id breaks ties so every device shows the same order.
int comparePrayerItems(PrayerItem a, PrayerItem b) {
  final byTime = a.createdAt.compareTo(b.createdAt);
  return byTime != 0 ? byTime : a.id.compareTo(b.id);
}
