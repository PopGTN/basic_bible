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
        showStrongsWordSheet(
          appContext,
          word: target.word,
          ids: target.ids,
          referenceLabel: _inlineTargetReferenceLabel(target),
        );
    }
  }

  /// Starts loading what [target]'s tooltip needs while the mouse rests on
  /// it: the Strong's dictionary is only loaded once someone looks a word up.
  void _prepareInlineTarget(ReaderInlineTarget target) {
    switch (target) {
      case StrongsWordTarget():
        ref.read(strongsLexiconProvider);
    }
  }

  Widget _buildInlineTooltip(BuildContext context, ReaderInlineTarget target) {
    return switch (target) {
      StrongsWordTarget() => StrongsTooltipContent(ids: target.ids),
    };
  }

  /// "Genesis 1:1" for the verse [target] is in.
  String _inlineTargetReferenceLabel(ReaderInlineTarget target) {
    final reference = target.reference;
    return '${displayBookNameForReference(widget.books, reference.bookId)} '
        '${reference.chapter}:${reference.verse}';
  }
}
