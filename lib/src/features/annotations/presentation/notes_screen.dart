import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/utils/localized_labels.dart';
import 'package:basic_bible/src/features/annotations/application/view_models/annotation_data_view_models.dart';
import 'package:basic_bible/src/features/annotations/models/annotation_verse_ranges.dart';
import 'package:basic_bible/src/features/annotations/models/note_filters.dart';
import 'package:basic_bible/src/features/annotations/models/tag_catalog.dart';
import 'package:basic_bible/src/features/annotations/models/user_annotations.dart';
import 'package:basic_bible/src/features/annotations/presentation/linked_verses_section.dart';
import 'package:basic_bible/src/features/annotations/presentation/annotation_theme.dart';
import 'package:basic_bible/src/features/annotations/presentation/annotation_detail_screen.dart';
import 'package:basic_bible/src/features/annotations/presentation/note_editor_screen.dart';
import 'package:basic_bible/src/features/annotations/presentation/notes_date_filter.dart';
import 'package:basic_bible/src/features/home/application/view_models/home_navigation_view_model.dart';
import 'package:basic_bible/src/features/memory/presentation/memory_entry_points.dart';
import 'package:basic_bible/src/features/reader/application/view_models/bible_library_view_models.dart';
import 'package:basic_bible/src/features/reader/application/view_models/reader_session_view_models.dart';
import 'package:basic_bible/src/features/reader/presentation/reference_picker/reference_preview_sheet.dart';
import 'package:basic_bible/src/models/bible_models.dart';
import 'package:basic_bible/src/utils/reference_utils.dart';
import 'package:basic_bible/src/widgets/horizontal_mouse_scroll_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class NotesScreen extends ConsumerStatefulWidget {
  const NotesScreen({super.key});

  @override
  ConsumerState<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends ConsumerState<NotesScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  bool _isSearching = false;
  final Set<String> _selectedTags = {};
  final Set<String> _selectedTranslationIds = {};
  final Set<NoteTypeFilter> _selectedTypes = {};
  NoteDateField _dateField = NoteDateField.modified;
  NoteDateRange _dateRange = NoteDateRange.any;

  /// Whether the notes list is scrolled away from the top; shows a divider
  /// under the filter bar so cards don't look like they run into it.
  final _listScrolledUnder = ValueNotifier<bool>(false);

  @override
  void dispose() {
    _searchController.dispose();
    _listScrolledUnder.dispose();
    super.dispose();
  }

  bool _handleListScroll(ScrollNotification notification) {
    if (notification.depth == 0 && notification.metrics.axis == Axis.vertical) {
      _listScrolledUnder.value =
          notification.metrics.pixels > notification.metrics.minScrollExtent;
    }
    return false;
  }

  // Matches the search pattern in VersionsScreen (the translation selector):
  // the whole app bar swaps to a search bar, with the field itself as the
  // title, rather than a search row appearing below a static app bar.
  void _startSearch() {
    setState(() {
      _isSearching = true;
      _searchQuery = '';
      _searchController.clear();
    });
  }

  void _stopSearch() {
    setState(() {
      _isSearching = false;
      _searchQuery = '';
      _searchController.clear();
    });
  }

  void _clearAllFilters() {
    setState(() {
      _searchController.clear();
      _searchQuery = '';
      _selectedTags.clear();
      _selectedTranslationIds.clear();
      _selectedTypes.clear();
      _dateField = NoteDateField.modified;
      _dateRange = NoteDateRange.any;
    });
  }

  Future<void> _openReferenceInReader(
    BuildContext context, {
    required BibleReference reference,
    VerseFocus? focus,
    required String preferredTranslationId,
    required String preferredTranslationName,
    String? fallbackTranslationId,
    String? fallbackTranslationName,
  }) async {
    try {
      final available = await ref.read(availableTranslationsProvider.future);
      final preferredExists = available.any(
        (translation) => translation.id == preferredTranslationId,
      );
      final fallbackExists =
          fallbackTranslationId != null &&
          available.any(
            (translation) => translation.id == fallbackTranslationId,
          );
      final fallbackId = fallbackTranslationId;

      if (preferredExists) {
        await ref
            .read(currentTranslationProvider.notifier)
            .setTranslation(preferredTranslationId);
      } else if (fallbackExists && fallbackId != null) {
        await ref
            .read(currentTranslationProvider.notifier)
            .setTranslation(fallbackId);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                AppLocalizations.of(context)!.translationNotInstalledOpeningIn(
                  preferredTranslationName,
                  fallbackTranslationName ??
                      AppLocalizations.of(context)!.currentTranslationLabel,
                ),
              ),
            ),
          );
        }
      } else if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(
                context,
              )!.translationNotInstalledOpeningCurrent(
                preferredTranslationName,
              ),
            ),
          ),
        );
      }

      await ref
          .read(currentReferenceProvider.notifier)
          .setReference(reference, focus: focus);
      ref.read(homeTabIndexProvider.notifier).state = HomeTabs.bible;
      if (context.mounted) context.go('/home');
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.couldNotOpenReferenceMessage,
            ),
          ),
        );
      }
    }
  }

  Future<void> _showLinkedVersePreview(
    BuildContext context, {
    required AnnotationVerseRange verses,
    required List<BibleBook> books,
  }) {
    final currentTranslationId = ref.read(currentTranslationProvider);
    final currentTranslationName =
        ref
            .read(availableTranslationsProvider)
            .asData
            ?.value
            .where((translation) => translation.id == currentTranslationId)
            .firstOrNull
            ?.name ??
        AppLocalizations.of(context)!.currentTranslationLabel;

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return ReferencePreviewSheet(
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
          returnLabel: AppLocalizations.of(context)!.backToNoteAction,
          onOpenInBible: (previewContext, preview) async {
            Navigator.of(previewContext).pop();
            await _openReferenceInReader(
              context,
              reference: preview.reference,
              focus: preview.focus,
              preferredTranslationId: preview.translationId,
              preferredTranslationName: preview.translationName,
              fallbackTranslationId: currentTranslationId,
              fallbackTranslationName: currentTranslationName,
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final annotationsAsync = ref.watch(userAnnotationsProvider);
    final booksAsync = ref.watch(readableBibleBooksProvider);

    return Scaffold(
      appBar: _isSearching ? _buildSearchAppBar() : _buildNormalAppBar(),
      body: annotationsAsync.when(
        data: (annotations) {
          if (annotations.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  AppLocalizations.of(context)!.notesEmptyMessage,
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final books = booksAsync.value ?? const <BibleBook>[];
          final tagOptions = ref.watch(tagCatalogProvider).tags;
          final selectedTagKeys = {
            for (final tag in _selectedTags) tag.toLowerCase(),
          };
          final translationOptions = _collectSortedTranslations(annotations);
          final hasActiveFilters =
              _searchQuery.isNotEmpty ||
              _selectedTags.isNotEmpty ||
              _selectedTranslationIds.isNotEmpty ||
              _selectedTypes.isNotEmpty ||
              _dateRange != NoteDateRange.any ||
              _dateField != NoteDateField.modified;
          final now = DateTime.now();

          final filteredAnnotations = sortNotesByDate(
            annotations.where((annotation) {
              final matchesQuery =
                  _searchQuery.isEmpty ||
                  _annotationMatchesQuery(annotation, books, _searchQuery);
              final matchesTags =
                  _selectedTags.isEmpty ||
                  annotation.labels.any(
                    (label) => selectedTagKeys.contains(
                      normalizeTag(label).toLowerCase(),
                    ),
                  );
              final matchesTranslation =
                  _selectedTranslationIds.isEmpty ||
                  _selectedTranslationIds.contains(
                    annotation.primaryVerse.translationId,
                  );
              final matchesType = matchesNoteTypes(annotation, _selectedTypes);
              final matchesDate = matchesNoteDateRange(
                annotation,
                field: _dateField,
                range: _dateRange,
                now: now,
              );
              return matchesQuery &&
                  matchesTags &&
                  matchesTranslation &&
                  matchesType &&
                  matchesDate;
            }).toList(),
            _dateField,
          );

          return Column(
            children: [
              _NotesFilterBar(
                translationOptions: translationOptions,
                selectedTranslationIds: _selectedTranslationIds,
                onTranslationToggled: (id, selected) => setState(() {
                  if (selected) {
                    _selectedTranslationIds.add(id);
                  } else {
                    _selectedTranslationIds.remove(id);
                  }
                }),
                tagOptions: tagOptions,
                selectedTags: _selectedTags,
                onTagToggled: (tag, selected) => setState(() {
                  if (selected) {
                    _selectedTags.add(tag);
                  } else {
                    _selectedTags.remove(tag);
                  }
                }),
                selectedTypes: _selectedTypes,
                onTypeToggled: (type, selected) => setState(() {
                  if (selected) {
                    _selectedTypes.add(type);
                  } else {
                    _selectedTypes.remove(type);
                  }
                }),
                dateFilter: NotesDateFilterDropdown(
                  field: _dateField,
                  range: _dateRange,
                  onFieldChanged: (field) => setState(() => _dateField = field),
                  onRangeChanged: (range) => setState(() => _dateRange = range),
                ),
                onClearAll: hasActiveFilters ? _clearAllFilters : null,
              ),
              ValueListenableBuilder<bool>(
                valueListenable: _listScrolledUnder,
                builder: (context, scrolledUnder, _) => Divider(
                  height: 1,
                  thickness: 1,
                  color: scrolledUnder
                      ? Theme.of(context).colorScheme.outlineVariant
                      : Colors.transparent,
                ),
              ),
              Expanded(
                child: filteredAnnotations.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                AppLocalizations.of(
                                  context,
                                )!.notesNoMatchMessage,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 12),
                              TextButton(
                                onPressed: _clearAllFilters,
                                child: Text(
                                  AppLocalizations.of(
                                    context,
                                  )!.clearFiltersAction,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : NotificationListener<ScrollNotification>(
                        onNotification: _handleListScroll,
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                          itemCount: filteredAnnotations.length,
                          separatorBuilder: (_, index) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final annotation = filteredAnnotations[index];
                            Future<void>
                            openDetails() => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => AnnotationDetailScreen(
                                  annotation: annotation,
                                  books: books,
                                  onAddToMemory: () => openAddMemoryVerse(
                                    context,
                                    memoryDraftFromAnnotation(annotation),
                                  ),
                                  onPreviewVerses: (verses) =>
                                      _showLinkedVersePreview(
                                        context,
                                        verses: verses,
                                        books: books,
                                      ),
                                  onOpenReference: () async {
                                    await _openReferenceInReader(
                                      context,
                                      reference:
                                          annotation.primaryVerse.reference,
                                      focus: annotation.primaryPassageFocus,
                                      preferredTranslationId:
                                          annotation.primaryVerse.translationId,
                                      preferredTranslationName: annotation
                                          .primaryVerse
                                          .translationName,
                                    );
                                  },
                                  onEdit: () async {
                                    Navigator.of(context).pop();
                                    await Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (context) => NoteEditorScreen(
                                          primaryVerse: annotation.primaryVerse,
                                          existingAnnotation: annotation,
                                        ),
                                      ),
                                    );
                                  },
                                  onDelete: () async {
                                    final id = annotation.id;
                                    if (id == null) return;
                                    final confirmed = await showDialog<bool>(
                                      context: context,
                                      builder: (ctx) => AlertDialog(
                                        title: Text(
                                          AppLocalizations.of(
                                            context,
                                          )!.deleteAnnotationTitle,
                                        ),
                                        content: Text(
                                          AppLocalizations.of(
                                            context,
                                          )!.deleteNoteDescription,
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.of(ctx).pop(false),
                                            child: Text(
                                              AppLocalizations.of(
                                                context,
                                              )!.cancelAction,
                                            ),
                                          ),
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.of(ctx).pop(true),
                                            child: Text(
                                              AppLocalizations.of(
                                                context,
                                              )!.deleteAction,
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                    if (confirmed != true) return;
                                    try {
                                      await ref
                                          .read(
                                            userAnnotationRepositoryProvider,
                                          )
                                          .deleteAnnotation(id);
                                      if (context.mounted) {
                                        Navigator.of(context).pop();
                                      }
                                    } catch (_) {
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              AppLocalizations.of(
                                                context,
                                              )!.failedToDeleteNote,
                                            ),
                                          ),
                                        );
                                      }
                                    }
                                  },
                                ),
                              ),
                            );
                            return _AnnotationListCard(
                              annotation: annotation,
                              books: books,
                              onViewDetails: openDetails,
                              onOpenReference: () async {
                                await _openReferenceInReader(
                                  context,
                                  reference: annotation.primaryVerse.reference,
                                  focus: annotation.primaryPassageFocus,
                                  preferredTranslationId:
                                      annotation.primaryVerse.translationId,
                                  preferredTranslationName:
                                      annotation.primaryVerse.translationName,
                                );
                              },
                              onEdit: () async {
                                await Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) => NoteEditorScreen(
                                      primaryVerse: annotation.primaryVerse,
                                      existingAnnotation: annotation,
                                    ),
                                  ),
                                );
                              },
                              onDelete: () async {
                                final id = annotation.id;
                                if (id == null) return;
                                final confirmed = await showDialog<bool>(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    title: Text(
                                      AppLocalizations.of(
                                        context,
                                      )!.deleteAnnotationTitle,
                                    ),
                                    content: Text(
                                      AppLocalizations.of(
                                        context,
                                      )!.deleteNoteDescription,
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.of(ctx).pop(false),
                                        child: Text(
                                          AppLocalizations.of(
                                            context,
                                          )!.cancelAction,
                                        ),
                                      ),
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.of(ctx).pop(true),
                                        child: Text(
                                          AppLocalizations.of(
                                            context,
                                          )!.deleteAction,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                                if (confirmed != true) return;
                                try {
                                  await ref
                                      .read(userAnnotationRepositoryProvider)
                                      .deleteAnnotation(id);
                                } catch (_) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          AppLocalizations.of(
                                            context,
                                          )!.failedToDeleteNote,
                                        ),
                                      ),
                                    );
                                  }
                                }
                              },
                              onPreviewVerses: (verses) =>
                                  _showLinkedVersePreview(
                                    context,
                                    verses: verses,
                                    books: books,
                                  ),
                            );
                          },
                        ),
                      ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Text(
            AppLocalizations.of(context)!.failedToLoadNotes('$error'),
          ),
        ),
      ),
    );
  }

  AppBar _buildNormalAppBar() {
    return AppBar(
      title: Text(AppLocalizations.of(context)!.notesTitle),
      actions: [
        IconButton(
          onPressed: _startSearch,
          icon: const Icon(Icons.search),
          tooltip: AppLocalizations.of(context)!.searchNotesTooltip,
        ),
      ],
    );
  }

  AppBar _buildSearchAppBar() {
    return AppBar(
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: _stopSearch,
      ),
      title: TextField(
        controller: _searchController,
        autofocus: true,
        decoration: InputDecoration(
          hintText: AppLocalizations.of(context)!.searchNotesHint,
          border: InputBorder.none,
        ),
        onChanged: (value) => setState(() => _searchQuery = value.trim()),
      ),
      actions: [
        if (_searchQuery.isNotEmpty)
          IconButton(
            icon: const Icon(Icons.clear),
            onPressed: () {
              _searchController.clear();
              setState(() => _searchQuery = '');
            },
          ),
      ],
    );
  }
}

/// Distinct translations used as a primary verse across all notes, sorted by
/// display name for the translation filter chips.
List<MapEntry<String, String>> _collectSortedTranslations(
  List<UserAnnotation> annotations,
) {
  final translations = <String, String>{};
  for (final annotation in annotations) {
    translations[annotation.primaryVerse.translationId] =
        annotation.primaryVerse.translationName;
  }
  final entries = translations.entries.toList()
    ..sort((a, b) => a.value.toLowerCase().compareTo(b.value.toLowerCase()));
  return entries;
}

/// Matches free text against note content, tags, translation names, and
/// verse references (e.g. "John 3:16", "3:16", or a book name/id) across the
/// primary verse and any linked verses.
bool _annotationMatchesQuery(
  UserAnnotation annotation,
  List<BibleBook> books,
  String query,
) {
  final buffer = StringBuffer()
    ..writeln(annotation.noteText ?? '')
    ..writeln(annotation.labels.join(' '));
  for (final verse in annotation.allVerses) {
    final bookName = displayBookNameForReference(books, verse.bookId);
    buffer
      ..writeln(verse.translationName)
      ..writeln(bookName)
      ..writeln(verse.bookId)
      ..writeln('$bookName ${verse.chapter}:${verse.verse}');
  }
  return buffer.toString().toLowerCase().contains(query.toLowerCase());
}

class _NotesFilterBar extends StatelessWidget {
  const _NotesFilterBar({
    required this.translationOptions,
    required this.selectedTranslationIds,
    required this.onTranslationToggled,
    required this.tagOptions,
    required this.selectedTags,
    required this.onTagToggled,
    required this.selectedTypes,
    required this.onTypeToggled,
    required this.dateFilter,
    this.onClearAll,
  });

  final List<MapEntry<String, String>> translationOptions;
  final Set<String> selectedTranslationIds;
  final void Function(String id, bool selected) onTranslationToggled;
  final List<String> tagOptions;
  final Set<String> selectedTags;
  final void Function(String tag, bool selected) onTagToggled;
  final Set<NoteTypeFilter> selectedTypes;
  final void Function(NoteTypeFilter type, bool selected) onTypeToggled;
  final Widget dateFilter;
  final VoidCallback? onClearAll;

  @override
  Widget build(BuildContext context) {
    final dropdowns = [
      _MultiSelectDropdown(
        label: AppLocalizations.of(context)!.filterTypeLabel,
        options: [
          for (final type in NoteTypeFilter.values)
            MapEntry(
              type.name,
              type.localizedLabel(AppLocalizations.of(context)!),
            ),
        ],
        selectedValues: {for (final type in selectedTypes) type.name},
        onToggled: (name, selected) =>
            onTypeToggled(NoteTypeFilter.values.byName(name), selected),
      ),
      dateFilter,
      if (translationOptions.isNotEmpty)
        _MultiSelectDropdown(
          label: AppLocalizations.of(context)!.filterTranslationLabel,
          options: translationOptions,
          selectedValues: selectedTranslationIds,
          onToggled: onTranslationToggled,
        ),
      if (tagOptions.isNotEmpty)
        _MultiSelectDropdown(
          label: AppLocalizations.of(context)!.filterTagsLabel,
          options: [for (final tag in tagOptions) MapEntry(tag, tag)],
          selectedValues: selectedTags,
          onToggled: onTagToggled,
        ),
    ];

    // Sized by its content (not a fixed height) so the buttons are never
    // clipped at larger text sizes. The row scrolls edge to edge, with the
    // page margin inside the scroll view: at rest it lines up with the cards,
    // and scrolled buttons slide off the screen edge instead of being cut
    // off 16px short of it.
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: HorizontalMouseScrollView(
              child: Padding(
                padding: EdgeInsetsDirectional.only(
                  start: 16,
                  end: onClearAll == null ? 16 : 8,
                ),
                child: Row(
                  children: [
                    for (final (index, dropdown) in dropdowns.indexed) ...[
                      if (index > 0) const SizedBox(width: 8),
                      dropdown,
                    ],
                  ],
                ),
              ),
            ),
          ),
          if (onClearAll != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: TextButton(
                onPressed: onClearAll,
                child: Text(AppLocalizations.of(context)!.clearFiltersAction),
              ),
            ),
        ],
      ),
    );
  }
}

/// Dropdown that stays open across taps ([MenuItemButton.closeOnActivate] set
/// to false) so several options can be checked/unchecked in one interaction,
/// matching the multi-select behavior the filter chips used to offer.
class _MultiSelectDropdown extends StatelessWidget {
  const _MultiSelectDropdown({
    required this.label,
    required this.options,
    required this.selectedValues,
    required this.onToggled,
  });

  final String label;
  final List<MapEntry<String, String>> options;
  final Set<String> selectedValues;
  final void Function(String value, bool selected) onToggled;

  String get _buttonLabel {
    if (selectedValues.isEmpty) return label;
    if (selectedValues.length == 1) {
      final id = selectedValues.first;
      final match = options.where((entry) => entry.key == id).firstOrNull;
      return match?.value ?? label;
    }
    return '$label (${selectedValues.length})';
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final hasSelection = selectedValues.isNotEmpty;
    return MenuAnchor(
      builder: (context, controller, child) {
        return OutlinedButton.icon(
          onPressed: () =>
              controller.isOpen ? controller.close() : controller.open(),
          icon: const Icon(Icons.arrow_drop_down),
          label: Text(_buttonLabel, overflow: TextOverflow.ellipsis),
          style: OutlinedButton.styleFrom(
            foregroundColor: hasSelection
                ? colors.onSurface
                : colors.onSurfaceVariant,
            backgroundColor: hasSelection
                ? colors.surfaceContainerHighest
                : null,
            side: BorderSide(
              color: hasSelection ? colors.onSurface : colors.outlineVariant,
            ),
          ),
        );
      },
      menuChildren: [
        for (final entry in options)
          MenuItemButton(
            closeOnActivate: false,
            leadingIcon: Icon(
              selectedValues.contains(entry.key)
                  ? Icons.check_box
                  : Icons.check_box_outline_blank,
            ),
            onPressed: () =>
                onToggled(entry.key, !selectedValues.contains(entry.key)),
            child: Text(entry.value),
          ),
      ],
    );
  }
}

class _AnnotationListCard extends StatelessWidget {
  const _AnnotationListCard({
    required this.annotation,
    required this.books,
    required this.onViewDetails,
    required this.onOpenReference,
    required this.onEdit,
    required this.onDelete,
    required this.onPreviewVerses,
  });

  final UserAnnotation annotation;
  final List<BibleBook> books;
  final Future<void> Function() onViewDetails;
  final Future<void> Function() onOpenReference;
  final Future<void> Function() onEdit;
  final Future<void> Function() onDelete;
  final Future<void> Function(AnnotationVerseRange verses) onPreviewVerses;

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
        onTap: onViewDetails,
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
                        _TypePill(
                          label: annotation.hasNoteText
                              ? AppLocalizations.of(context)!.noteAction
                              : AppLocalizations.of(context)!.highlightAction,
                        ),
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
                  PopupMenuButton<String>(
                    onSelected: (value) async {
                      switch (value) {
                        case 'edit':
                          await onEdit();
                        case 'delete':
                          await onDelete();
                      }
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'edit',
                        child: Text(AppLocalizations.of(context)!.editAction),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Text(AppLocalizations.of(context)!.deleteAction),
                      ),
                    ],
                  ),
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
                onTap: annotation.hasNoteText
                    ? () async => onViewDetails()
                    : null,
                borderRadius: BorderRadius.circular(12),
                child: Ink(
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
              const SizedBox(height: 14),
              // Wraps rather than overflowing at large text sizes.
              Wrap(
                spacing: 8,
                children: [
                  TextButton.icon(
                    onPressed: onOpenReference,
                    icon: const Icon(Icons.menu_book_outlined),
                    label: Text(
                      AppLocalizations.of(context)!.openInReaderAction,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_outlined),
                    label: Text(AppLocalizations.of(context)!.editAction),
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

class _TypePill extends StatelessWidget {
  const _TypePill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
