part of 'bible_viewer_tab.dart';

/// Personal notes sheet and note row rendering for the reader.
///
/// Notes are conceptually separate from parser annotations, so keeping them in
/// their own part file makes the reader easier to scan and safer to evolve.
class _PersonalNotesSheet extends StatelessWidget {
  const _PersonalNotesSheet({
    required this.referenceLabel,
    required this.verseText,
    required this.books,
    required this.annotations,
    required this.onCreate,
    required this.onPreviewVerses,
    required this.onOpenReference,
    required this.onViewDetails,
    required this.onEdit,
    required this.onDelete,
  });

  final String referenceLabel;
  final String verseText;
  final List<BibleBook> books;
  final List<UserAnnotation> annotations;
  final Future<void> Function() onCreate;
  final Future<void> Function(AnnotationVerseRange verses) onPreviewVerses;
  final ValueChanged<UserAnnotation> onOpenReference;
  final ValueChanged<UserAnnotation> onViewDetails;
  final ValueChanged<UserAnnotation> onEdit;
  final ValueChanged<UserAnnotation> onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      top: false,
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.5,
        minChildSize: 0.18,
        maxChildSize: 0.96,
        snap: true,
        snapSizes: const [0.5, 0.96],
        shouldCloseOnMinExtent: true,
        builder: (context, controller) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            child: ListView(
              controller: controller,
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              children: [
                Text(
                  referenceLabel,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest.withValues(
                      alpha: 0.55,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  // Only the verse uses the reader font; the rest is app UI.
                  child: Consumer(
                    builder: (context, ref, _) => Text(
                      verseText,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        height: 1.5,
                        fontFamily: ref.watch(
                          readerFontProvider.select(
                            (state) => state.selected.family,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  AppLocalizations.of(
                    context,
                  )!.savedAnnotationsTitle(annotations.length),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    onPressed: () => onCreate(),
                    icon: const Icon(Icons.note_add_outlined),
                    label: Text(AppLocalizations.of(context)!.addNoteAction),
                  ),
                ),
                const SizedBox(height: 12),
                for (final annotation in annotations) ...[
                  _PersonalNoteCard(
                    annotation: annotation,
                    books: books,
                    onPreviewVerses: onPreviewVerses,
                    onOpenReference: () => onOpenReference(annotation),
                    onViewDetails: () => onViewDetails(annotation),
                    onEdit: () => onEdit(annotation),
                    onDelete: () => onDelete(annotation),
                  ),
                  const SizedBox(height: 12),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _PersonalNoteCard extends StatelessWidget {
  const _PersonalNoteCard({
    required this.annotation,
    required this.books,
    required this.onPreviewVerses,
    required this.onOpenReference,
    required this.onViewDetails,
    required this.onEdit,
    required this.onDelete,
  });

  final UserAnnotation annotation;
  final List<BibleBook> books;
  final Future<void> Function(AnnotationVerseRange verses) onPreviewVerses;
  final VoidCallback onOpenReference;
  final VoidCallback onViewDetails;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    // Same heading + grouped-chip layout as the Notes list card (#50 / #82).
    final verseRanges = annotation.verseRanges;
    final primaryReferenceLabel = verseRanges.first.label(
      displayBookNameForReference(books, verseRanges.first.bookId),
    );
    final linkedRanges = verseRanges.skip(1).toList(growable: false);
    final highlightColor = annotation.highlightColorValue == null
        ? null
        : annotationColorFromValue(
            annotation.highlightColorValue,
            colors.secondary,
          );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onViewDetails,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 4, 4, 14),
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(
                color: (highlightColor ?? colors.secondary).withValues(
                  alpha: 0.7,
                ),
                width: 3,
              ),
              bottom: BorderSide(
                color: colors.outlineVariant.withValues(alpha: 0.45),
              ),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      primaryReferenceLabel,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: colors.secondary,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                  if (highlightColor != null)
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: highlightColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              InkWell(
                onTap: annotation.hasNoteText ? () => onViewDetails() : null,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: annotation.hasNoteText
                        ? theme.colorScheme.surfaceContainerHighest
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    annotation.noteText?.trim().isNotEmpty == true
                        ? annotation.noteText!.trim()
                        : AppLocalizations.of(context)!.savedHighlightLabel,
                    style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              if (linkedRanges.isNotEmpty) ...[
                const SizedBox(height: 12),
                LinkedVersesSection.grouped(
                  books: books,
                  ranges: linkedRanges,
                  onPreviewVerses: onPreviewVerses,
                  maxVisible: kLinkedReferencesPreviewLimit,
                ),
              ],
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  TextButton.icon(
                    onPressed: onOpenReference,
                    icon: const Icon(Icons.menu_book_outlined),
                    label: Text(l10n.openAction),
                  ),
                  TextButton.icon(
                    onPressed: onViewDetails,
                    icon: const Icon(Icons.visibility_outlined),
                    label: Text(AppLocalizations.of(context)!.viewAction),
                  ),
                  TextButton.icon(
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_outlined),
                    label: Text(l10n.editAction),
                  ),
                  TextButton.icon(
                    onPressed: onDelete,
                    icon: const Icon(Icons.delete_outline),
                    label: Text(AppLocalizations.of(context)!.deleteAction),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
