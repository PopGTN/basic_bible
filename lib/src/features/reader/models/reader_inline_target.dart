import 'package:basic_bible/src/features/strongs/models/strongs_models.dart';
import 'package:basic_bible/src/models/bible_models.dart';
import 'package:equatable/equatable.dart';

/// Something inside a verse's text that can be looked up on its own: hovering
/// it with a mouse shows a short tooltip, and a long press or right-click
/// opens a sheet with the details.
///
/// Today these are Strong's-tagged words. Footnote markers are meant to join
/// as another subtype, using the same tooltip and the same gestures (see
/// `ReaderInlineLookup`).
sealed class ReaderInlineTarget extends Equatable {
  const ReaderInlineTarget({required this.reference});

  /// The verse the target is in.
  final BibleReference reference;
}

/// A word the translation links to one or more Strong's numbers.
class StrongsWordTarget extends ReaderInlineTarget {
  const StrongsWordTarget({
    required super.reference,
    required this.word,
    required this.ids,
  });

  /// The word as the translation shows it, e.g. "beginning".
  final String word;

  /// Its Strong's numbers, in the order the source gives them. Never empty.
  final List<StrongsId> ids;

  /// The target for [span] of the verse at [reference], or null when the
  /// span carries no Strong's number.
  static StrongsWordTarget? forSpan(
    BibleReference reference,
    BibleVerseSpan span,
  ) {
    final ids = StrongsId.fromSpan(span);
    final word = span.text.trim();
    if (ids.isEmpty || word.isEmpty) return null;
    return StrongsWordTarget(reference: reference, word: word, ids: ids);
  }

  @override
  List<Object?> get props => [reference, word, ids];
}
