import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/memory/models/memory_exercises.dart';
import 'package:basic_bible/src/features/memory/models/memory_text.dart';
import 'package:basic_bible/src/features/memory/presentation/exercises/memory_passage_text.dart';
import 'package:basic_bible/src/features/memory/presentation/memory_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// "Type it": the passage with every word not yet typed hidden, and a field
/// that takes one letter at a time: the first letter of each word, or with
/// whole words every letter, shown in the word's blank as it is typed.
///
/// The field is emptied after each letter (a wrong letter is never kept,
/// so there is nothing to delete). Its keyboard has no suggestions
/// or autocorrect (`visiblePassword`): a keyboard that holds letters back
/// while it guesses the word would break letter-by-letter checking.
class MemoryTypeItView extends StatefulWidget {
  const MemoryTypeItView({
    super.key,
    required this.exercise,
    required this.answered,
    this.typed = '',
    required this.playing,
    required this.wrongCount,
    required this.onLetter,
  });

  final MemoryExercise exercise;
  final int answered;

  /// The current word's letters typed so far (whole words), folded.
  final String typed;
  final bool playing;
  final int wrongCount;
  final ValueChanged<String> onLetter;

  @override
  State<MemoryTypeItView> createState() => _MemoryTypeItViewState();
}

class _MemoryTypeItViewState extends State<MemoryTypeItView> {
  final _controller = TextEditingController();
  final _focus = FocusNode(debugLabel: 'MemoryTypeIt');

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _handleChanged(String value) {
    if (value.isEmpty) return;
    _controller.clear();
    for (final rune in value.runes) {
      if (!widget.playing) break;
      widget.onLetter(String.fromCharCode(rune));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final exercise = widget.exercise;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GestureDetector(
          onTap: _focus.requestFocus,
          child: MemoryPassageText(
            tokens: exercise.tokens,
            hidden: (i) => exercise.isHidden(i, widget.answered),
            current: widget.playing ? widget.answered : null,
            currentTyped: widget.answered < exercise.tokens.length
                ? memoryWordPrefix(
                    exercise.tokens[widget.answered].word,
                    widget.typed.length,
                  )
                : '',
            hideWordLength: exercise.difficulty.hideWordLength,
          ),
        ),
        const SizedBox(height: 32),
        MemoryShake(
          trigger: widget.wrongCount,
          child: TextField(
            controller: _controller,
            focusNode: _focus,
            autofocus: true,
            enabled: widget.playing,
            autocorrect: false,
            enableSuggestions: false,
            keyboardType: TextInputType.visiblePassword,
            textCapitalization: TextCapitalization.none,
            textAlign: TextAlign.center,
            inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'\s'))],
            style: Theme.of(context).textTheme.headlineSmall,
            decoration: InputDecoration(
              labelText: exercise.wholeWords
                  ? t.memoryTypeWordFieldLabel
                  : t.memoryTypeFieldLabel,
              border: const OutlineInputBorder(),
            ),
            onChanged: _handleChanged,
          ),
        ),
      ],
    );
  }
}
