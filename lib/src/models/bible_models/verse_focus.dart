import 'package:equatable/equatable.dart';

import 'bible_reference.dart';

/// The verses the reader emphasises (keeps bright while dimming the rest)
/// after a navigation: one verse, a passage such as `MRK 13:11-12`, or
/// several passages of one book (a shared selection like `MRK 13:3, 5, 7-9`).
///
/// "Open in Bible" from a passage preview, a shared link and a note all
/// open a group of verses; emphasising only the first one hid the rest of
/// what the user was looking at.
class VerseFocus extends Equatable {
  /// [ranges] must be non-empty, in one book, and in reading order.
  const VerseFocus(this.ranges) : assert(ranges.length > 0);

  /// Emphasises the single verse [reference] (which must name a verse).
  VerseFocus.single(BibleReference reference)
    : ranges = [BibleReferenceRange.single(reference)];

  /// Groups [verses] (any order, duplicates allowed) into passages in
  /// reading order. Only verses in the book of the first verse given are
  /// kept: a focus, like a link, covers one book. Returns null when no verse
  /// is given.
  ///
  /// Runs only merge within a chapter (`1:31` and `2:1` stay two passages):
  /// chapter lengths are not known here, and the reader treats them the same.
  static VerseFocus? fromVerses(Iterable<BibleReference> verses) {
    final withVerse = verses.where((v) => v.verse != null).toList();
    if (withVerse.isEmpty) return null;
    final bookId = withVerse.first.bookId;
    final sorted =
        withVerse
            .where((v) => v.bookId == bookId)
            .map((v) => (chapter: v.chapter, verse: v.verse!))
            .toSet()
            .toList()
          ..sort(
            (a, b) => a.chapter != b.chapter
                ? a.chapter.compareTo(b.chapter)
                : a.verse.compareTo(b.verse),
          );

    final ranges = <BibleReferenceRange>[];
    var start = sorted.first;
    var end = sorted.first;
    void close() => ranges.add(
      BibleReferenceRange(
        start: BibleReference(
          bookId: bookId,
          chapter: start.chapter,
          verse: start.verse,
        ),
        endVerse: end.verse == start.verse ? null : end.verse,
      ),
    );
    for (final next in sorted.skip(1)) {
      if (next.chapter == end.chapter && next.verse == end.verse + 1) {
        end = next;
        continue;
      }
      close();
      start = next;
      end = next;
    }
    close();
    return VerseFocus(ranges);
  }

  /// Passages in reading order. Never empty.
  final List<BibleReferenceRange> ranges;

  String get bookId => ranges.first.bookId;

  /// The first emphasised verse: where the reader scrolls to.
  BibleReference get start => ranges.first.start;

  bool get isSingleVerse => ranges.length == 1 && ranges.single.isSingleVerse;

  /// Whether [bookId] [chapter]:[verse] is emphasised.
  bool contains(String bookId, int chapter, int verse) =>
      bookId == this.bookId &&
      ranges.any((range) => range.contains(chapter, verse));

  @override
  List<Object?> get props => [ranges];
}
