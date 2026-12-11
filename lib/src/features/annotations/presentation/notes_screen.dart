import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/annotations/models/user_annotations.dart';
import 'package:basic_bible/src/features/annotations/presentation/note_actions.dart';
import 'package:basic_bible/src/features/annotations/presentation/note_list_card.dart';
import 'package:basic_bible/src/features/annotations/presentation/notes_browser.dart';
import 'package:basic_bible/src/models/bible_models.dart';
import 'package:flutter/material.dart';

/// The Notes page (`/home/notes`): every note and highlight, searchable and
/// filterable, each opening its details, the editor or the reader.
///
/// The list itself is [NotesBrowser], shared with the reader's "Add to Note"
/// picker; what a note can do is [NoteActions].
class NotesScreen extends StatelessWidget {
  const NotesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return NotesBrowser(
      title: Text(l10n.notesTitle),
      emptyMessage: l10n.notesEmptyMessage,
      cardBuilder: (context, annotation, books) =>
          _ManagedNoteCard(annotation: annotation, books: books),
    );
  }
}

class _ManagedNoteCard extends StatelessWidget {
  const _ManagedNoteCard({required this.annotation, required this.books});

  final UserAnnotation annotation;
  final List<BibleBook> books;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final actions = NoteActions.notesScreen(books: books);
    Future<void> openInReader() => actions.openInReader(
      context,
      reference: annotation.primaryVerse.reference,
      preferredTranslationId: annotation.primaryVerse.translationId,
      preferredTranslationName: annotation.primaryVerse.translationName,
    );

    return NoteListCard(
      annotation: annotation,
      books: books,
      onTap: () => actions.openDetails(context, annotation),
      onPreviewVerses: (verses) => actions.previewVerses(context, verses),
      menu: PopupMenuButton<_CardMenuAction>(
        onSelected: (action) => switch (action) {
          _CardMenuAction.edit => actions.edit(context, annotation),
          _CardMenuAction.delete => actions.delete(context, annotation),
        },
        itemBuilder: (context) => [
          PopupMenuItem(
            value: _CardMenuAction.edit,
            child: Text(l10n.editAction),
          ),
          PopupMenuItem(
            value: _CardMenuAction.delete,
            child: Text(l10n.deleteAction),
          ),
        ],
      ),
      actions: [
        TextButton.icon(
          onPressed: openInReader,
          icon: const Icon(Icons.menu_book_outlined),
          label: Text(l10n.openInReaderAction),
        ),
        TextButton.icon(
          onPressed: () => actions.edit(context, annotation),
          icon: const Icon(Icons.edit_outlined),
          label: Text(l10n.editAction),
        ),
      ],
    );
  }
}

enum _CardMenuAction { edit, delete }
