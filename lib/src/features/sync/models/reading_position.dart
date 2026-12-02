import 'dart:convert';

/// Where the user was reading, and when they moved there (ms since epoch).
class ReadingPosition {
  const ReadingPosition({
    required this.translationId,
    required this.bookId,
    required this.chapter,
    this.verse,
    required this.changedAt,
  });

  final String translationId;
  final String bookId;
  final int chapter;
  final int? verse;
  final int changedAt;

  bool samePlaceAs(ReadingPosition other) =>
      translationId == other.translationId &&
      bookId == other.bookId &&
      chapter == other.chapter &&
      verse == other.verse;

  String toJsonString() => jsonEncode({
    'schema': 1,
    'translationId': translationId,
    'bookId': bookId,
    'chapter': chapter,
    'verse': verse,
    'changedAt': changedAt,
  });

  static ReadingPosition? tryParse(String raw) {
    try {
      final json = jsonDecode(raw);
      if (json is! Map) return null;
      final verse = json['verse'];
      if (json case {
        'translationId': final String translationId,
        'bookId': final String bookId,
        'chapter': final int chapter,
        'changedAt': final int changedAt,
      } when verse == null || verse is int) {
        return ReadingPosition(
          translationId: translationId,
          bookId: bookId,
          chapter: chapter,
          verse: verse as int?,
          changedAt: changedAt,
        );
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}

enum ReadingPositionAction {
  /// Nothing to do.
  none,

  /// This device has the newer position: send it to the cloud.
  upload,

  /// Another device has a newer position: offer it ("Continue reading").
  offer,
}

/// Decides what to do with the reading position. Pure.
///
/// The reader is never moved behind the user's back: a newer position from
/// another device is only offered, and only once per distinct remote move
/// ([lastOfferedAt] is the `changedAt` of the last one offered).
ReadingPositionAction decideReadingPosition({
  required ReadingPosition? local,
  required ReadingPosition? remote,
  required int? lastOfferedAt,
}) {
  if (local == null && remote == null) return ReadingPositionAction.none;
  if (remote == null) return ReadingPositionAction.upload;
  if (local != null && local.samePlaceAs(remote)) {
    return ReadingPositionAction.none;
  }
  if (local == null || remote.changedAt > local.changedAt) {
    return remote.changedAt == lastOfferedAt
        ? ReadingPositionAction.none
        : ReadingPositionAction.offer;
  }
  return local.changedAt > remote.changedAt
      ? ReadingPositionAction.upload
      : ReadingPositionAction.none;
}
