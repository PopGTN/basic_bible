import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/memory/application/memory_session.dart';
import 'package:basic_bible/src/features/memory/models/memory_exercises.dart';
import 'package:basic_bible/src/features/memory/models/memory_text.dart';
import 'package:basic_bible/src/features/memory/presentation/exercises/memory_passage_text.dart';
import 'package:basic_bible/src/features/memory/presentation/exercises/memory_type_it_view.dart';
import 'package:basic_bible/src/features/memory/presentation/exercises/memory_word_bank.dart';
import 'package:flutter/material.dart';

/// The exercise in progress: its heading, then the exercise itself.
class MemoryExerciseView extends StatelessWidget {
  const MemoryExerciseView({
    super.key,
    required this.state,
    required this.reference,
    required this.onTapTile,
    required this.onLetter,
  });

  final MemorySessionState state;

  /// "John 3:16", in the app's book-name style.
  final String reference;
  final ValueChanged<int> onTapTile;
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
          MemoryExerciseKind.wordOrder => _WordOrder(
            state: state,
            playing: playing,
            onTapTile: onTapTile,
          ),
          MemoryExerciseKind.typeIt => MemoryTypeItView(
            exercise: exercise,
            answered: state.answered,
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
      MemoryExerciseKind.wordOrder => t.memoryOrderTitle,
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
