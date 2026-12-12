import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/annotations/application/view_models/annotation_data_view_models.dart';
import 'package:basic_bible/src/features/annotations/models/annotation_verse_ranges.dart';
import 'package:basic_bible/src/features/annotations/models/user_annotations.dart';
import 'package:basic_bible/src/features/annotations/presentation/annotation_detail_screen.dart';
import 'package:basic_bible/src/features/annotations/presentation/note_editor_screen.dart';
import 'package:basic_bible/src/features/home/application/view_models/home_navigation_view_model.dart';
import 'package:basic_bible/src/features/memory/presentation/memory_entry_points.dart';
import 'package:basic_bible/src/features/reader/application/view_models/bible_library_view_models.dart';
import 'package:basic_bible/src/features/reader/application/view_models/reader_session_view_models.dart';
import 'package:basic_bible/src/features/reader/presentation/reader_scope.dart';
import 'package:basic_bible/src/features/reader/presentation/reference_picker/reference_preview_sheet.dart';
import 'package:basic_bible/src/models/bible_models.dart';
import 'package:basic_bible/src/utils/reference_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Brings the reader to the front once it has been moved to a note's
/// passage. [container] is the provider scope the passage was set in.
typedef ShowReader =
    void Function(BuildContext context, ProviderContainer container);

/// What a user can do with a note from a notes list: open its details,
/// edit it, delete it, preview its passages, and open it in the reader.
///
/// Shared by the Notes screen and the "Add to Note" picker so a note
/// behaves the same wherever it is listed. The two differ only in how they
/// get back to the reader ([showReader]); see [NoteActions.notesScreen] and
/// [NoteActions.fromReader].
///
/// Holds no `WidgetRef`: every method reads providers through the
/// [BuildContext] it is given, so the actions keep working on a route that
/// outlives the screen that created them (the picker is replaced by the
/// note's details).
class NoteActions {
  const NoteActions({required this.books, required this.showReader});

  /// For the Notes screen, a page of its own: the reader is the home
  /// screen's Bible tab.
  factory NoteActions.notesScreen({required List<BibleBook> books}) {
    return NoteActions(
      books: books,
      showReader: (context, container) {
        container.read(homeTabIndexProvider.notifier).state = HomeTabs.bible;
        context.go('/home');
      },
    );
  }

  /// For pages a reader opened directly (the "Add to Note" picker, or the
  /// note details that replace it): the reader is the route underneath, so
  /// this closes the page and anything open above it. In split view that is
  /// the pane the page was opened from.
  factory NoteActions.fromReader({required List<BibleBook> books}) {
    return NoteActions(
      books: books,
      showReader: (context, _) {
        final page = ModalRoute.of(context);
        if (page == null) return;
        final navigator = Navigator.of(context);
        navigator.popUntil((route) => route == page || route.isFirst);
        if (page.isCurrent && !page.isFirst) navigator.pop();
      },
    );
  }

  final List<BibleBook> books;
  final ShowReader showReader;

  /// Opens [annotation]'s details page, from which it can be edited,
  /// deleted, previewed or opened in the reader. With [replace] the page
  /// takes the current route's place (completing it with `true`).
  void openDetails(
    BuildContext context,
    UserAnnotation annotation, {
    bool replace = false,
  }) {
    final navigator = Navigator.of(context);
    final route = MaterialPageRoute<void>(
      builder: inReaderScope(
        context,
        (detailsContext) => AnnotationDetailScreen(
          annotation: annotation,
          books: books,
          onAddToMemory: () => openAddMemoryVerse(
            detailsContext,
            memoryDraftFromAnnotation(annotation),
          ),
          onPreviewVerses: (verses) => previewVerses(detailsContext, verses),
          onOpenReference: () => openInReader(
            detailsContext,
            reference: annotation.primaryVerse.reference,
            preferredTranslationId: annotation.primaryVerse.translationId,
            preferredTranslationName: annotation.primaryVerse.translationName,
          ),
          onEdit: () async {
            // The editor takes the details page's place, so saving returns
            // to wherever the details were opened from.
            final detailsNavigator = Navigator.of(detailsContext);
            final editor = _editorRoute(detailsContext, annotation);
            detailsNavigator.pop();
            await detailsNavigator.push(editor);
          },
          onDelete: () async {
            final deleted = await delete(detailsContext, annotation);
            if (deleted && detailsContext.mounted) {
              Navigator.of(detailsContext).pop();
            }
          },
        ),
      ),
    );
    if (replace) {
      navigator.pushReplacement(route, result: true);
    } else {
      navigator.push(route);
    }
  }

  /// Opens the note editor for [annotation].
  Future<void> edit(BuildContext context, UserAnnotation annotation) {
    return Navigator.of(context).push(_editorRoute(context, annotation));
  }

  /// Asks for confirmation, then deletes [annotation]. Returns whether it
  /// was deleted.
  Future<bool> delete(BuildContext context, UserAnnotation annotation) async {
    final id = annotation.id;
    if (id == null) return false;
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final repository = ProviderScope.containerOf(
      context,
      listen: false,
    ).read(userAnnotationRepositoryProvider);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.deleteAnnotationTitle),
        content: Text(l10n.deleteNoteDescription),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancelAction),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.deleteAction),
          ),
        ],
      ),
    );
    if (confirmed != true) return false;

    try {
      await repository.deleteAnnotation(id);
      return true;
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.failedToDeleteNote)));
      return false;
    }
  }

  /// Shows [verses] in a preview sheet, with "Open in Bible".
  Future<void> previewVerses(
    BuildContext context,
    AnnotationVerseRange verses,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final container = ProviderScope.containerOf(context, listen: false);
    final currentTranslationId = container.read(currentTranslationProvider);
    final currentTranslationName =
        container
            .read(availableTranslationsProvider)
            .asData
            ?.value
            .where((translation) => translation.id == currentTranslationId)
            .firstOrNull
            ?.name ??
        l10n.currentTranslationLabel;

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: inReaderScope(
        context,
        (sheetContext) => ReferencePreviewSheet(
          referenceLabel: verses.label(
            displayBookNameForReference(books, verses.bookId),
          ),
          reference: verses.first.reference,
          range: verses.passage,
          preferredTranslationId: verses.first.translationId,
          preferredTranslationName: verses.first.translationName,
          fallbackTranslationId: currentTranslationId,
          fallbackTranslationName: currentTranslationName,
          books: books,
          returnLabel: l10n.backToNoteAction,
          onOpenInBible: (previewContext, preview) async {
            Navigator.of(previewContext).pop();
            await openInReader(
              context,
              reference: preview.reference,
              preferredTranslationId: preview.translationId,
              preferredTranslationName: preview.translationName,
              fallbackTranslationId: currentTranslationId,
              fallbackTranslationName: currentTranslationName,
            );
          },
        ),
      ),
    );
  }

  /// Moves the reader to [reference] in the note's translation, then shows
  /// it. When that translation is not installed, opens in
  /// [fallbackTranslationId] if given and installed, else in the reader's
  /// current translation, and says so.
  Future<void> openInReader(
    BuildContext context, {
    required BibleReference reference,
    required String preferredTranslationId,
    required String preferredTranslationName,
    String? fallbackTranslationId,
    String? fallbackTranslationName,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final container = ProviderScope.containerOf(context, listen: false);
    try {
      final available = await container.read(
        availableTranslationsProvider.future,
      );
      bool isInstalled(String? id) =>
          id != null && available.any((translation) => translation.id == id);

      final translations = container.read(currentTranslationProvider.notifier);
      if (isInstalled(preferredTranslationId)) {
        await translations.setTranslation(preferredTranslationId);
      } else if (isInstalled(fallbackTranslationId)) {
        await translations.setTranslation(fallbackTranslationId!);
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              l10n.translationNotInstalledOpeningIn(
                preferredTranslationName,
                fallbackTranslationName ?? l10n.currentTranslationLabel,
              ),
            ),
          ),
        );
      } else {
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              l10n.translationNotInstalledOpeningCurrent(
                preferredTranslationName,
              ),
            ),
          ),
        );
      }

      await container
          .read(currentReferenceProvider.notifier)
          .setReference(reference);
      if (context.mounted) showReader(context, container);
    } catch (_) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.couldNotOpenReferenceMessage)),
      );
    }
  }

  MaterialPageRoute<bool> _editorRoute(
    BuildContext context,
    UserAnnotation annotation,
  ) {
    return MaterialPageRoute<bool>(
      builder: inReaderScope(
        context,
        (_) => NoteEditorScreen(
          primaryVerse: annotation.primaryVerse,
          existingAnnotation: annotation,
        ),
      ),
    );
  }
}
