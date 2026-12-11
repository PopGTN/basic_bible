import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/memory/models/memory_text.dart';
import 'package:flutter/material.dart';

/// A passage laid out as running text in which some words are blanks.
///
/// [hidden] says which words show as a blank; [current] is the blank to
/// fill next (highlighted), showing [currentTyped] while a word is being
/// typed. Words in [answered] (blanks already filled) are tinted so the
/// player sees what they placed. [blankBuilder] replaces the plain blank
/// (spots that take dragged words); [hideWordLength] makes every blank
/// one width.
class MemoryPassageText extends StatelessWidget {
  const MemoryPassageText({
    super.key,
    required this.tokens,
    this.hidden = _none,
    this.current,
    this.answered = _none,
    this.currentTyped = '',
    this.hideWordLength = false,
    this.blankBuilder,
  });

  final List<MemoryToken> tokens;
  final bool Function(int index) hidden;
  final int? current;
  final bool Function(int index) answered;
  final String currentTyped;
  final bool hideWordLength;
  final Widget Function(int index)? blankBuilder;

  static bool _none(int index) => false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.titleLarge?.copyWith(
      height: 1.7,
      fontWeight: FontWeight.w400,
    );
    final spans = <InlineSpan>[];
    for (var i = 0; i < tokens.length; i++) {
      final token = tokens[i];
      if (i > 0 && !tokens[i - 1].joinsNext) {
        spans.add(const TextSpan(text: ' '));
      }
      if (hidden(i)) {
        spans
          ..add(TextSpan(text: token.leading))
          ..add(
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child:
                  blankBuilder?.call(i) ??
                  MemoryBlank(
                    word: token.word,
                    isCurrent: i == current,
                    typed: i == current ? currentTyped : '',
                    hideLength: hideWordLength,
                  ),
            ),
          )
          ..add(TextSpan(text: token.trailing));
      } else if (answered(i)) {
        spans
          ..add(TextSpan(text: token.leading))
          ..add(
            TextSpan(
              text: token.word,
              style: TextStyle(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          )
          ..add(TextSpan(text: token.trailing));
      } else {
        spans.add(TextSpan(text: token.text));
      }
    }
    return Text.rich(TextSpan(style: style, children: spans));
  }
}

/// One blank in a passage: about as wide as the missing word (unless
/// [hideLength]), highlighted when it is the one to fill ([isCurrent]) or a
/// word is dragged over it ([isTarget]), red after a wrong word ([isWrong]).
/// Shows [typed], the start of the word typed so far.
class MemoryBlank extends StatelessWidget {
  const MemoryBlank({
    super.key,
    required this.word,
    this.isCurrent = false,
    this.isTarget = false,
    this.isWrong = false,
    this.hideLength = false,
    this.typed = '',
    this.semanticLabel,
  });

  final String word;
  final bool isCurrent;
  final bool isTarget;
  final bool isWrong;
  final bool hideLength;
  final String typed;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    // About as wide as the missing word, so the line does not jump much
    // when it is filled; one width for all when the length is a secret.
    final width = hideLength
        ? 64.0 * scale
        : (18.0 + 9.0 * word.runes.length).clamp(28.0, 140.0) * scale;
    final active = isCurrent || isTarget;
    final Color fill;
    final Color edge;
    if (isWrong) {
      fill = colors.errorContainer;
      edge = colors.error;
    } else if (isTarget) {
      fill = colors.tertiaryContainer;
      edge = colors.tertiary;
    } else if (isCurrent) {
      fill = colors.primaryContainer;
      edge = colors.primary;
    } else {
      fill = colors.surfaceContainerHighest;
      edge = colors.outline;
    }
    return Semantics(
      label: semanticLabel ?? AppLocalizations.of(context)!.memoryBlank,
      value: typed.isEmpty ? null : typed,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        constraints: BoxConstraints(minWidth: width, minHeight: 28 * scale),
        padding: const EdgeInsets.symmetric(horizontal: 4),
        margin: const EdgeInsets.symmetric(vertical: 2),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(6),
          border: Border(
            bottom: BorderSide(color: edge, width: active || isWrong ? 3 : 2),
          ),
        ),
        // Always a child: a Container without one would grow to the whole
        // line inside the paragraph.
        child: typed.isEmpty
            ? const SizedBox.shrink()
            : ExcludeSemantics(
                child: Text(
                  typed,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: colors.onPrimaryContainer,
                    fontWeight: FontWeight.w600,
                    height: 1.2,
                  ),
                ),
              ),
      ),
    );
  }
}
