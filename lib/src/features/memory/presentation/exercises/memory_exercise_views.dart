import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/memory/application/memory_session.dart';
import 'package:basic_bible/src/features/memory/models/memory_exercises.dart';
import 'package:basic_bible/src/features/memory/models/memory_text.dart';
import 'package:basic_bible/src/features/memory/presentation/exercises/memory_passage_text.dart';
import 'package:basic_bible/src/features/memory/presentation/exercises/memory_type_it_view.dart';
import 'package:basic_bible/src/features/memory/presentation/exercises/memory_word_bank.dart';
import 'package:basic_bible/src/features/memory/presentation/memory_widgets.dart';
import 'package:flutter/material.dart';

/// The exercise in progress: its heading, then the exercise itself.
class MemoryExerciseView extends StatelessWidget {
  const MemoryExerciseView({
    super.key,
    required this.state,
    required this.reference,
    required this.onTapTile,
    required this.onPlaceTile,
    required this.onLetter,
  });

  final MemorySessionState state;

  /// "John 3:16", in the app's book-name style.
  final String reference;
  final ValueChanged<int> onTapTile;

  /// A tile put into a given spot (placing every word).
  final void Function(int tile, int slot) onPlaceTile;
  final ValueChanged<String> onLetter;

  @override
  Widget build(BuildContext context) {
    final exercise = state.current!;
    final playing = state.status == MemorySessionStatus.playing;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Heading(exercise: exercise, reference: reference),
        const SizedBox(height: 20),
        switch (exercise.kind) {
          MemoryExerciseKind.learn => _LearnCard(tokens: exercise.tokens),
          MemoryExerciseKind.fillBlanks => _FillBlanks(
            state: state,
            playing: playing,
            onTapTile: onTapTile,
          ),
          MemoryExerciseKind.wordOrder when exercise.placeInSlots =>
            _PlaceWords(
              state: state,
              playing: playing,
              onTapTile: onTapTile,
              onPlaceTile: onPlaceTile,
            ),
          MemoryExerciseKind.wordOrder => _WordOrder(
            state: state,
            playing: playing,
            onTapTile: onTapTile,
          ),
          MemoryExerciseKind.typeIt => MemoryTypeItView(
            exercise: exercise,
            answered: state.answered,
            typed: state.typed,
            playing: playing,
            wrongCount: state.wrongCount,
            onLetter: onLetter,
          ),
        },
      ],
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading({required this.exercise, required this.reference});

  final MemoryExercise exercise;
  final String reference;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final title = switch (exercise.kind) {
      MemoryExerciseKind.learn => t.memoryLearnTitle,
      MemoryExerciseKind.fillBlanks => t.memoryFillTitle,
      MemoryExerciseKind.wordOrder when exercise.placeInSlots =>
        t.memoryPlaceTitle,
      MemoryExerciseKind.wordOrder => t.memoryOrderTitle,
      MemoryExerciseKind.typeIt when exercise.wholeWords =>
        t.memoryTypeWordsTitle,
      MemoryExerciseKind.typeIt => t.memoryTypeTitle,
    };
    final part =
        exercise.kind != MemoryExerciseKind.learn && exercise.chunkCount > 1
        ? ' · ${t.memoryPartOf(exercise.chunkIndex + 1, exercise.chunkCount)}'
        : '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '$reference$part',
          style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
      ],
    );
  }
}

class _LearnCard extends StatelessWidget {
  const _LearnCard({required this.tokens});

  final List<MemoryToken> tokens;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          elevation: 0,
          color: theme.colorScheme.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: MemoryPassageText(tokens: tokens),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          t.memoryLearnHint,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _FillBlanks extends StatelessWidget {
  const _FillBlanks({
    required this.state,
    required this.playing,
    required this.onTapTile,
  });

  final MemorySessionState state;
  final bool playing;
  final ValueChanged<int> onTapTile;

  @override
  Widget build(BuildContext context) {
    final exercise = state.current!;
    final answered = state.answered;
    final blanks = exercise.blanks;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MemoryPassageText(
          tokens: exercise.tokens,
          hidden: (i) => exercise.isHidden(i, answered),
          hideWordLength: exercise.difficulty.hideWordLength,
          current: playing && answered < blanks.length
              ? blanks[answered]
              : null,
          answered: (i) {
            final at = blanks.indexOf(i);
            return at >= 0 && at < answered;
          },
        ),
        const SizedBox(height: 32),
        MemoryWordBank(
          tiles: exercise.tiles,
          usedTiles: state.usedTiles,
          wrongTile: state.wrongTile,
          wrongCount: state.wrongCount,
          enabled: playing,
          onTap: onTapTile,
        ),
      ],
    );
  }
}

class _WordOrder extends StatelessWidget {
  const _WordOrder({
    required this.state,
    required this.playing,
    required this.onTapTile,
  });

  final MemorySessionState state;
  final bool playing;
  final ValueChanged<int> onTapTile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final exercise = state.current!;
    final placedEnd = state.answered == 0
        ? 0
        : exercise.pieces[state.answered - 1].$2;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The line being built.
        Container(
          constraints: const BoxConstraints(minHeight: 120),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: theme.colorScheme.outlineVariant),
          ),
          child: MemoryPassageText(
            tokens: exercise.tokens.sublist(0, placedEnd),
          ),
        ),
        const SizedBox(height: 32),
        MemoryWordBank(
          tiles: exercise.tiles,
          usedTiles: state.usedTiles,
          wrongTile: state.wrongTile,
          wrongCount: state.wrongCount,
          enabled: playing,
          onTap: onTapTile,
        ),
      ],
    );
  }
}

/// Word order with a spot for every word: drag a word onto any spot, or
/// tap a spot and then a word. A word tapped with no spot chosen goes to
/// the first empty one, so it also plays without dragging (screen readers,
/// switch access).
class _PlaceWords extends StatefulWidget {
  const _PlaceWords({
    required this.state,
    required this.playing,
    required this.onTapTile,
    required this.onPlaceTile,
  });

  final MemorySessionState state;
  final bool playing;
  final ValueChanged<int> onTapTile;
  final void Function(int tile, int slot) onPlaceTile;

  @override
  State<_PlaceWords> createState() => _PlaceWordsState();
}

class _PlaceWordsState extends State<_PlaceWords> {
  /// The spot chosen by tapping it, until it is filled.
  int? _chosen;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final state = widget.state;
    final exercise = state.current!;
    final filled = state.filled;
    // One word per piece: the spot for each word.
    final slotOf = {
      for (var i = 0; i < exercise.pieces.length; i++) exercise.pieces[i].$1: i,
    };
    final chosen = _chosen != null && !filled.contains(_chosen)
        ? _chosen
        : null;
    final next = state.nextAnswer < exercise.answerCount
        ? state.nextAnswer
        : null;
    final focus = widget.playing ? chosen ?? next : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MemoryPassageText(
          tokens: exercise.tokens,
          hidden: (i) => !filled.contains(slotOf[i]),
          answered: (i) => filled.contains(slotOf[i]),
          blankBuilder: (i) {
            final slot = slotOf[i]!;
            return _Spot(
              word: exercise.tokens[i].word,
              isFocus: slot == focus,
              isChosen: slot == chosen,
              isWrong: slot == state.wrongSlot,
              wrongCount: state.wrongCount,
              hideLength: exercise.difficulty.hideWordLength,
              enabled: widget.playing,
              onChoose: () =>
                  setState(() => _chosen = _chosen == slot ? null : slot),
              onDrop: (tile) => widget.onPlaceTile(tile, slot),
            );
          },
        ),
        const SizedBox(height: 12),
        Text(
          t.memoryPlaceHint,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 24),
        MemoryWordBank(
          tiles: exercise.tiles,
          usedTiles: state.usedTiles,
          wrongTile: state.wrongTile,
          wrongCount: state.wrongCount,
          enabled: widget.playing,
          draggable: true,
          onTap: (tile) => chosen == null
              ? widget.onTapTile(tile)
              : widget.onPlaceTile(tile, chosen),
        ),
      ],
    );
  }
}

/// An empty spot: takes a dragged word, or is chosen by a tap.
class _Spot extends StatelessWidget {
  const _Spot({
    required this.word,
    required this.isFocus,
    required this.isChosen,
    required this.isWrong,
    required this.wrongCount,
    required this.hideLength,
    required this.enabled,
    required this.onChoose,
    required this.onDrop,
  });

  final String word;
  final bool isFocus;
  final bool isChosen;
  final bool isWrong;
  final int wrongCount;
  final bool hideLength;
  final bool enabled;
  final VoidCallback onChoose;
  final ValueChanged<int> onDrop;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return DragTarget<int>(
      onWillAcceptWithDetails: (_) => enabled,
      onAcceptWithDetails: (details) => onDrop(details.data),
      builder: (context, candidates, _) => MemoryShake(
        trigger: isWrong ? wrongCount : 0,
        child: Semantics(
          button: true,
          selected: isChosen,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: enabled ? onChoose : null,
            child: MemoryBlank(
              word: word,
              isCurrent: isFocus,
              isTarget: candidates.isNotEmpty,
              isWrong: isWrong,
              hideLength: hideLength,
              semanticLabel: isChosen ? t.memoryBlankSelected : t.memoryBlank,
            ),
          ),
        ),
      ),
    );
  }
}
