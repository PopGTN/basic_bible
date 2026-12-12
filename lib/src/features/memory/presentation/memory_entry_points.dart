import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/annotations/models/annotation_verse_ranges.dart';
import 'package:basic_bible/src/features/annotations/models/user_annotations.dart';
import 'package:basic_bible/src/features/memory/application/view_models/memory_view_models.dart';
import 'package:basic_bible/src/features/memory/models/memory_verse.dart';
import 'package:basic_bible/src/features/memory/presentation/add_memory_verse_screen.dart';
import 'package:basic_bible/src/features/memory/presentation/memory_home_screen.dart';
import 'package:basic_bible/src/features/reader/presentation/reader_scope.dart';
import 'package:basic_bible/src/models/bible_models.dart';
import 'package:basic_bible/src/utils/reference_utils.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

// How the rest of the app adds a passage to the memory game: the reader's
// selection bar ("Memorize") and a note's details page. Both open
// [AddMemoryVerseScreen] with a [MemoryVerseDraft].

/// Why a reader selection cannot become one memory passage.
enum MemoryDraftProblem { severalBooks, tooManyVerses }

/// A memory passage from the verses selected in the reader (any order).
(MemoryVerseDraft?, MemoryDraftProblem?) memoryDraftFromSelection(
  List<BibleReference> selected, {
  required String translationId,
  String translationName = '',
}) {
  final verses = [
    for (final reference in selected)
      if (reference.verse != null) reference,
  ]..sort(compareReferencesInReadingOrder);
  if (verses.isEmpty) return (null, null);
  if (verses.any((r) => r.bookId != verses.first.bookId)) {
    return (null, MemoryDraftProblem.severalBooks);
  }
  if (verses.length > maxMemoryVerseLines) {
    return (null, MemoryDraftProblem.tooManyVerses);
  }
  return (
    MemoryVerseDraft(
      choices: [verses],
      translationId: translationId,
      translationName: translationName,
    ),
    null,
  );
}

/// A memory passage from a note: each of its verse ranges is a choice
/// (the first is the note's own verse), and the note's tags come along.
MemoryVerseDraft memoryDraftFromAnnotation(UserAnnotation annotation) {
  final primary = annotation.primaryVerse;
  return MemoryVerseDraft(
    choices: [
      for (final range in annotation.verseRanges)
        [
          for (final link in range.verses.take(maxMemoryVerseLines))
            BibleReference(
              bookId: link.bookId,
              chapter: link.chapter,
              verse: link.verse,
            ),
        ],
    ],
    translationId: primary.translationId,
    translationName: primary.translationName,
    tags: annotation.labels,
  );
}

/// The message for a [MemoryDraftProblem].
String memoryDraftProblemMessage(AppLocalizations t, MemoryDraftProblem p) =>
    switch (p) {
      MemoryDraftProblem.severalBooks => t.memoryOneBookOnly,
      MemoryDraftProblem.tooManyVerses => t.memoryVerseLimit(
        maxMemoryVerseLines,
      ),
    };

/// Opens the "Add memory verse" page for [draft] and, once saved, says so,
/// with a way into the game unless [offerOpen] is false (the game's own
/// screen). In the reader's own scope, so split view's second pane reads
/// its own translation.
Future<MemoryAddResult?> openAddMemoryVerse(
  BuildContext context,
  MemoryVerseDraft draft, {
  bool offerOpen = true,
}) async {
  final t = AppLocalizations.of(context)!;
  final messenger = ScaffoldMessenger.maybeOf(context);
  final router = GoRouter.maybeOf(context);
  final result = await Navigator.of(context).push<MemoryAddResult>(
    MaterialPageRoute(
      builder: inReaderScope(
        context,
        (context) => AddMemoryVerseScreen(draft: draft),
      ),
    ),
  );
  if (result == null || result == MemoryAddResult.invalid) return result;
  messenger
    ?..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          result == MemoryAddResult.added
              ? t.memoryAddedMessage
              : t.memoryAlreadySavedMessage,
        ),
        action: router == null || !offerOpen
            ? null
            : SnackBarAction(
                label: t.memoryOpenAction,
                onPressed: () => router.push(MemoryHomeScreen.routePath),
              ),
      ),
    );
  return result;
}
