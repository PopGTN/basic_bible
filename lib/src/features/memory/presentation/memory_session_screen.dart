import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/memory/application/memory_session.dart';
import 'package:basic_bible/src/features/memory/application/view_models/memory_session_view_model.dart';
import 'package:basic_bible/src/features/memory/models/memory_exercises.dart';
import 'package:basic_bible/src/features/memory/models/memory_verse.dart';
import 'package:basic_bible/src/features/memory/presentation/exercises/memory_exercise_views.dart';
import 'package:basic_bible/src/features/memory/presentation/memory_session_summary.dart';
import 'package:basic_bible/src/features/memory/presentation/memory_widgets.dart';
import 'package:basic_bible/src/features/reader/application/view_models/bible_library_view_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Playing the memory game: one exercise at a time, a progress bar and
/// hearts at the top, and a feedback panel after each exercise.
class MemorySessionScreen extends ConsumerWidget {
  const MemorySessionScreen({super.key, required this.config});

  final MemorySessionConfig config;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = memorySessionProvider(config);
    final state = ref.watch(provider);
    final game = ref.read(provider.notifier);
    final books = ref.watch(readableBibleBooksProvider).value ?? const [];

    ref.listen(provider, (previous, next) {
      if (previous == null) return;
      if (next.wrongCount > previous.wrongCount) {
        HapticFeedback.heavyImpact();
      } else if (next.status == MemorySessionStatus.exerciseDone &&
          previous.status == MemorySessionStatus.playing) {
        HapticFeedback.mediumImpact();
      } else if (next.answered > previous.answered) {
        HapticFeedback.selectionClick();
      }
    });

    final inProgress =
        (state.status == MemorySessionStatus.playing ||
            state.status == MemorySessionStatus.exerciseDone) &&
        (state.index > 0 || state.answered > 0);

    return PopScope(
      canPop: !inProgress,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _confirmQuit(context) && context.mounted) _leave(context);
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.close),
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            onPressed: () async {
              if (!inProgress || await _confirmQuit(context)) {
                if (context.mounted) _leave(context);
              }
            },
          ),
          title: _ProgressBar(value: state.progress),
          actions: [
            if (state.hearts case final hearts?)
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: MemoryHeartsBadge(hearts: hearts),
              ),
          ],
        ),
        body: SafeArea(
          top: false,
          child: switch (state.status) {
            _ when state.exercises.isEmpty => MemoryNothingToPlay(
              onDone: () => _leave(context),
            ),
            MemorySessionStatus.finished => MemorySessionSummary(
              state: state,
              onDone: () => _leave(context),
              onPlayAgain: game.restart,
            ),
            MemorySessionStatus.outOfHearts => MemoryOutOfHearts(
              exercise: state.current!,
              reference: memoryVerseLabel(state.current!.verse, books: books),
              onTryAgain: game.restart,
              onDone: () => _leave(context),
            ),
            _ => _Playing(
              state: state,
              reference: memoryVerseLabel(state.current!.verse, books: books),
              onTapTile: game.tapTile,
              onPlaceTile: game.placeTile,
              onLetter: game.typeLetter,
              onContinue: state.current!.kind == MemoryExerciseKind.learn
                  ? game.finishLearning
                  : game.continueToNext,
            ),
          },
        ),
      ),
    );
  }

  static void _leave(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/home/memory');
    }
  }

  static Future<bool> _confirmQuit(BuildContext context) async {
    final t = AppLocalizations.of(context)!;
    final quit = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.memoryQuitTitle),
        content: Text(t.memoryQuitMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(t.memoryKeepPlaying),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(t.memoryQuitAction),
          ),
        ],
      ),
    );
    return quit ?? false;
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    final animate = !MediaQuery.disableAnimationsOf(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(end: value),
      duration: animate ? const Duration(milliseconds: 400) : Duration.zero,
      curve: Curves.easeOutCubic,
      builder: (context, value, _) => ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: LinearProgressIndicator(value: value, minHeight: 14),
      ),
    );
  }
}

class _Playing extends StatelessWidget {
  const _Playing({
    required this.state,
    required this.reference,
    required this.onTapTile,
    required this.onPlaceTile,
    required this.onLetter,
    required this.onContinue,
  });

  final MemorySessionState state;
  final String reference;
  final ValueChanged<int> onTapTile;
  final void Function(int tile, int slot) onPlaceTile;
  final ValueChanged<String> onLetter;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final exercise = state.current!;
    final isLearn = exercise.kind == MemoryExerciseKind.learn;
    final done = state.status == MemorySessionStatus.exerciseDone;
    final animate = !MediaQuery.disableAnimationsOf(context);
    return Column(
      children: [
        Expanded(
          child: AnimatedSwitcher(
            duration: animate
                ? const Duration(milliseconds: 250)
                : Duration.zero,
            child: SingleChildScrollView(
              key: ValueKey(state.index),
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: MemoryExerciseView(
                    state: state,
                    reference: reference,
                    onTapTile: onTapTile,
                    onPlaceTile: onPlaceTile,
                    onLetter: onLetter,
                  ),
                ),
              ),
            ),
          ),
        ),
        if (done)
          _FeedbackPanel(state: state, onContinue: onContinue)
        else if (isLearn)
          _BottomButton(onPressed: onContinue),
      ],
    );
  }
}

class _BottomButton extends StatelessWidget {
  const _BottomButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          child: Text(AppLocalizations.of(context)!.memoryContinue),
        ),
      ),
    );
  }
}

/// "Perfect!" or "Well done · 2 mistakes", and Continue.
class _FeedbackPanel extends StatelessWidget {
  const _FeedbackPanel({required this.state, required this.onContinue});

  final MemorySessionState state;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final perfect = state.exerciseMistakes == 0;
    final background = perfect
        ? theme.colorScheme.primaryContainer
        : theme.colorScheme.tertiaryContainer;
    final foreground = perfect
        ? theme.colorScheme.onPrimaryContainer
        : theme.colorScheme.onTertiaryContainer;
    return Material(
      color: background,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              liveRegion: true,
              child: Row(
                children: [
                  Icon(
                    perfect ? Icons.check_circle : Icons.thumb_up_alt,
                    color: foreground,
                    size: 32,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          perfect ? t.memoryPerfect : t.memoryWellDone,
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: foreground,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (!perfect)
                          Text(
                            t.memoryMistakes(state.exerciseMistakes),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: foreground,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: onContinue,
              autofocus: true,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              child: Text(t.memoryContinue),
            ),
          ],
        ),
      ),
    );
  }
}
