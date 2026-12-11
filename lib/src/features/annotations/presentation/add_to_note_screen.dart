import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/annotations/application/view_models/annotation_data_view_models.dart';
import 'package:basic_bible/src/features/annotations/models/annotation_verse_ranges.dart';
import 'package:basic_bible/src/features/annotations/models/user_annotations.dart';
import 'package:basic_bible/src/features/annotations/presentation/note_actions.dart';
import 'package:basic_bible/src/features/annotations/presentation/note_list_card.dart';
import 'package:basic_bible/src/features/annotations/presentation/notes_browser.dart';
import 'package:basic_bible/src/features/reader/application/view_models/bible_library_view_models.dart';
import 'package:basic_bible/src/models/bible_models.dart';
import 'package:basic_bible/src/utils/reference_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// "Add to Note": the reader's verse selection is added to a note the user
/// picks from their notes, listed and searchable as on the Notes screen.
///
/// Picking a note saves the verses into it and opens that note's details in
/// this screen's place, where it can be managed as usual; Back from there
/// returns to the reader. The route completes with `true` once verses were
/// added (or were already there), so the reader can clear its selection.
class AddToNoteScreen extends ConsumerStatefulWidget {
  const AddToNoteScreen({super.key, required this.verses})
    : assert(verses.length > 0);

  /// The verses to add, in reading order, all in one translation.
  final List<AnnotationVerseLink> verses;

  @override
  ConsumerState<AddToNoteScreen> createState() => _AddToNoteScreenState();
}

class _AddToNoteScreenState extends ConsumerState<AddToNoteScreen> {
  /// Set while a note is being saved, so a second tap can't add the verses
  /// to two notes.
  bool _isSaving = false;

  Future<void> _addTo(UserAnnotation annotation, NoteActions actions) async {
    final id = annotation.id;
    if (id == null || _isSaving) return;
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _isSaving = true);

    final ({UserAnnotation annotation, int addedCount})? result;
    try {
      result = await ref
          .read(userAnnotationRepositoryProvider)
          .addVersesToAnnotation(id, widget.verses);
    } catch (_) {
      _showFailure(messenger, l10n);
      return;
    }
    if (!mounted) return;
    if (result == null) {
      // Deleted meanwhile (on another device, synced).
      _showFailure(messenger, l10n);
      return;
    }

    messenger.showSnackBar(
      SnackBar(
        content: Text(
          result.addedCount == 0
              ? l10n.alreadyInNoteMessage
              : l10n.addedToNoteMessage(result.addedCount),
        ),
      ),
    );
    actions.openDetails(context, result.annotation, replace: true);
  }

  void _showFailure(ScaffoldMessengerState messenger, AppLocalizations l10n) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.addToNoteFailed)));
    if (mounted) setState(() => _isSaving = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final books = ref.watch(readableBibleBooksProvider).value ?? const [];

    return NotesBrowser(
      title: _Title(title: l10n.addToNoteAction, subtitle: _versesLabel(books)),
      emptyMessage: l10n.addToNoteEmptyMessage,
      // Notes only: a bare highlight has no note to add verses to.
      include: (annotation) => annotation.hasNoteText,
      showTypeFilter: false,
      cardBuilder: (context, annotation, books) {
        final actions = NoteActions.fromReader(books: books);
        final onTap = _isSaving ? null : () => _addTo(annotation, actions);
        return NoteListCard(
          annotation: annotation,
          books: books,
          onTap: onTap,
          onPreviewVerses: (verses) => actions.previewVerses(context, verses),
          actions: [
            if (annotationHoldsAllVerses(annotation, widget.verses))
              TextButton.icon(
                onPressed: onTap,
                icon: const Icon(Icons.check),
                label: Text(l10n.alreadyInNoteLabel),
              )
            else
              FilledButton.tonalIcon(
                onPressed: onTap,
                icon: const Icon(Icons.add),
                label: Text(l10n.addToNoteCardAction),
              ),
          ],
        );
      },
    );
  }

  /// "John 3:16-18 · KJV": the passages being added, grouped into ranges.
  String _versesLabel(List<BibleBook> books) {
    final passages = groupConsecutiveVerses(widget.verses)
        .map(
          (range) =>
              range.label(displayBookNameForReference(books, range.bookId)),
        )
        .join(', ');
    return '$passages · ${widget.verses.first.translationName}';
  }
}

class _Title extends StatelessWidget {
  const _Title({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
        Text(
          subtitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
