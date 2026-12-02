import 'package:basic_bible/src/features/sync/models/lww.dart';

/// One starred (or unstarred) hymn. An unstar is kept as a tombstone for a
/// while so it reaches the user's other devices instead of being undone by
/// them.
class HymnFavorite implements LwwRecord {
  const HymnFavorite({
    required this.bookId,
    required this.number,
    required this.starred,
    required this.updatedAt,
  });

  final String bookId;
  final int number;
  final bool starred;
  @override
  final int updatedAt;

  @override
  String get key => keyFor(bookId, number);

  static String keyFor(String bookId, int number) => '$bookId#$number';

  @override
  bool get removed => !starred;

  @override
  Map<String, Object?> toJson() => {
    'book': bookId,
    'number': number,
    'starred': starred,
    'updatedAt': updatedAt,
  };

  /// Null for anything that is not a usable entry.
  static HymnFavorite? tryFromJson(Object? json) {
    if (json case {
      'book': final String bookId,
      'number': final int number,
      'starred': final bool starred,
      'updatedAt': final int updatedAt,
    } when bookId.isNotEmpty) {
      return HymnFavorite(
        bookId: bookId,
        number: number,
        starred: starred,
        updatedAt: updatedAt,
      );
    }
    return null;
  }
}
