import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/annotations/models/annotation_verse_ranges.dart';
import 'package:basic_bible/src/features/annotations/models/user_annotations.dart';
import 'package:basic_bible/src/features/annotations/presentation/annotation_theme.dart';
import 'package:basic_bible/src/features/annotations/presentation/linked_verses_section.dart';
import 'package:basic_bible/src/models/bible_models.dart';
import 'package:basic_bible/src/utils/reference_utils.dart';
import 'package:flutter/material.dart';

/// One note or highlight in a notes list: type, colour and translation, the
/// passage as a heading, the note text, its other passages and its tags.
///
/// The same card is used by the Notes screen and the "Add to Note" picker;
/// they differ only in what a tap does ([onTap]) and in the [menu] and
/// [actions] they pass in.
class NoteListCard extends StatelessWidget {
  const NoteListCard({
    super.key,
    required this.annotation,
    required this.books,
    required this.onTap,
    required this.onPreviewVerses,
    this.menu,
    this.actions = const [],
  });

  final UserAnnotation annotation;
  final List<BibleBook> books;

  /// Tapping the card or its note text; null disables both.
  final VoidCallback? onTap;
  final Future<void> Function(AnnotationVerseRange verses) onPreviewVerses;

  /// Top-right corner, beside the type and translation (an overflow menu).
  final Widget? menu;

  /// Buttons along the bottom of the card. They wrap instead of overflowing
  /// at large text sizes.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final highlightColor = annotation.highlightColorValue == null
        ? null
        : annotationColorFromValue(
            annotation.highlightColorValue,
            theme.colorScheme.primary,
          );
    // Consecutive verses collapse into one range; the first range is the
    // heading and only the remaining ranges become chips (#50 / #82).
    final verseRanges = annotation.verseRanges;
    final referenceLabel = verseRanges.first.label(
      displayBookNameForReference(books, verseRanges.first.bookId),
    );
    final linkedRanges = verseRanges.skip(1).toList(growable: false);
    final menu = this.menu;

    // The card is its own Material so hover/press ink is painted on it and
    // clipped with it. With a plain decorated Container the ink landed on the
    // Scaffold's Material, which the list doesn't clip, so a card scrolled
    // under the filter bar still drew its hover highlight over the bar.
    return Material(
      color: theme.colorScheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        NoteTypePill(annotation: annotation),
                        if (highlightColor != null)
                          Container(
                            width: 18,
                            height: 18,
                            decoration: BoxDecoration(
                              color: highlightColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                        Text(
                          annotation.primaryVerse.translationName,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ?menu,
                ],
              ),
              const SizedBox(height: 8),
              Text(
                referenceLabel,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              InkWell(
                onTap: annotation.hasNoteText ? onTap : null,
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
                    annotation.hasNoteText
                        ? annotation.noteText!.trim()
                        : AppLocalizations.of(context)!.savedHighlightLabel,
                    style: theme.textTheme.bodyLarge,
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
              if (annotation.labels.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final label in annotation.labels)
                      Chip(label: Text(label)),
                  ],
                ),
              ],
              if (actions.isNotEmpty) ...[
                const SizedBox(height: 14),
                Wrap(spacing: 8, runSpacing: 4, children: actions),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// "Note" or "Highlight" pill at the top of a note card.
class NoteTypePill extends StatelessWidget {
  const NoteTypePill({super.key, required this.annotation});

  final UserAnnotation annotation;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        annotation.hasNoteText ? l10n.noteAction : l10n.highlightAction,
        style: theme.textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
