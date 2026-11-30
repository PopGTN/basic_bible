import 'dart:convert';

/// One entry on the prayer list: a person, event or request to remember.
///
/// A removed entry is kept as a hidden "tombstone" ([deleted] == true) for a
/// while so the removal reaches the user's other devices through sync; the UI
/// only ever shows entries that are not deleted.
class PrayerItem {
  const PrayerItem({
    required this.id,
    required this.text,
    required this.createdAt,
    required this.updatedAt,
    this.deleted = false,
  });

  final String id;
  final String text;

  /// Milliseconds since epoch. Orders the list (oldest first).
  final int createdAt;

  /// Milliseconds since epoch of the last change, removal included. The
  /// newest change wins when two devices disagree.
  final int updatedAt;
  final bool deleted;

  PrayerItem copyWith({int? updatedAt, bool? deleted}) => PrayerItem(
    id: id,
    text: text,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deleted: deleted ?? this.deleted,
  );

  /// Key order is fixed so the encoded form doubles as a canonical string
  /// for equality checks and for the sync digest.
  Map<String, Object?> toJson() => {
    'id': id,
    'text': text,
    'createdAt': createdAt,
    'updatedAt': updatedAt,
    'deleted': deleted,
  };

  String toJsonString() => jsonEncode(toJson());

  /// Returns null for anything that is not a usable entry, so one corrupted
  /// record never costs the user the rest of the list.
  static PrayerItem? tryFromJson(Object? json) {
    if (json is! Map) return null;
    final id = json['id'];
    final text = json['text'];
    if (id is! String || id.isEmpty || text is! String) return null;
    final deleted = json['deleted'] == true;
    if (!deleted && text.trim().isEmpty) return null;
    final createdAt = json['createdAt'];
    final updatedAt = json['updatedAt'];
    if (createdAt is! int) return null;
    return PrayerItem(
      id: id,
      text: text,
      createdAt: createdAt,
      updatedAt: updatedAt is int ? updatedAt : createdAt,
      deleted: deleted,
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
      other is PrayerItem && other.toJsonString() == toJsonString();

  @override
  int get hashCode => toJsonString().hashCode;
}

/// Oldest first; the id breaks ties so every device shows the same order.
int comparePrayerItems(PrayerItem a, PrayerItem b) {
  final byTime = a.createdAt.compareTo(b.createdAt);
  return byTime != 0 ? byTime : a.id.compareTo(b.id);
}
