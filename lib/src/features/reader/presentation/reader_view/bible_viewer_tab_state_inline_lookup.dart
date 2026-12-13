part of 'bible_viewer_tab.dart';

/// What the reader shows for things inside verse text that can be looked up
/// (see `ReaderInlineLookup`): the mouse-hover tooltip and the sheet a long
/// press or right-click opens. Strong's words today; footnote markers are
/// meant to be added here as another [ReaderInlineTarget].
extension _BibleTextViewStateInlineLookup on _BibleTextViewState {
  void _openInlineTarget(ReaderInlineTarget target, {required bool longPress}) {
    if (!mounted) return;
    if (longPress) Feedback.forLongPress(context);
    // Above the reader font, so the sheet's interface keeps the app font.
    final appContext = ReaderFontScope.outside(context);
    switch (target) {
      case StrongsWordTarget():
        final verse = _verseAt(target.reference);
        showStrongsWordSheet(
          appContext,
          word: StrongsWord(text: target.word, ids: target.ids),
          verseWords: verse == null ? const [] : StrongsWord.fromVerse(verse),
          referenceLabel: _inlineTargetReferenceLabel(target),
        );
    }
  }

  /// Starts loading what [target]'s tooltip needs while the mouse rests on
  /// it: the Strong's dictionary is only opened once someone looks a word
  /// up, and then only the word's own entries are read.
  void _prepareInlineTarget(ReaderInlineTarget target) {
    switch (target) {
      case StrongsWordTarget():
        for (final id in target.ids) {
          ref.read(strongsEntryProvider(id));
        }
    }
  }

  Widget _buildInlineTooltip(BuildContext context, ReaderInlineTarget target) {
    return switch (target) {
      StrongsWordTarget() => StrongsTooltipContent(ids: target.ids),
    };
  }

  /// The loaded verse at [reference]: the open chapter's in single-chapter
  /// mode, a loaded chapter's in continuous scrolling.
  BibleVerse? _verseAt(BibleReference reference) {
    final isOpenChapter =
        !widget.continuousScrolling &&
        widget.book.id == reference.bookId &&
        widget.chapter.number == reference.chapter;
    final chapter = isOpenChapter
        ? widget.chapter
        : _chapterForReference(reference.bookId, reference.chapter);
    for (final verse in chapter?.verses ?? const <BibleVerse>[]) {
      if (verse.number == reference.verse) return verse;
    }
    return null;
  }

  /// "Genesis 1:1" for the verse [target] is in.
  String _inlineTargetReferenceLabel(ReaderInlineTarget target) {
    final reference = target.reference;
    return '${displayBookNameForReference(widget.books, reference.bookId)} '
        '${reference.chapter}:${reference.verse}';
  }
}
