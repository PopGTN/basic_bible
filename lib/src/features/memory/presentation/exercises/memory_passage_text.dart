import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/memory/models/memory_text.dart';
import 'package:flutter/material.dart';

/// A passage laid out as running text in which some words are blanks.
///
/// [hidden] says which words show as a blank; [current] is the blank to
/// fill next (highlighted). Words in [answered] (blanks already filled) are
/// tinted so the player sees what they placed.
class MemoryPassageText extends StatelessWidget {
  const MemoryPassageText({
    super.key,
    required this.tokens,
    this.hidden = _none,
    this.current,
    this.answered = _none,
  });

  final List<MemoryToken> tokens;
  final bool Function(int index) hidden;
  final int? current;
  final bool Function(int index) answered;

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
              child: _Blank(word: token.word, isCurrent: i == current),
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

class _Blank extends StatelessWidget {
  const _Blank({required this.word, required this.isCurrent});

  final String word;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    // About as wide as the missing word, so the line does not jump much
    // when it is filled.
    final width = (18.0 + 9.0 * word.runes.length).clamp(28.0, 140.0) * scale;
    return Semantics(
      label: AppLocalizations.of(context)!.memoryBlank,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: width,
        height: 28 * scale,
        margin: const EdgeInsets.symmetric(vertical: 2),
        decoration: BoxDecoration(
          color: isCurrent
              ? colors.primaryContainer
              : colors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(6),
          border: Border(
            bottom: BorderSide(
              color: isCurrent ? colors.primary : colors.outline,
              width: isCurrent ? 3 : 2,
            ),
          ),
        ),
      ),
    );
  }
}
