import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/annotations/application/view_models/annotation_data_view_models.dart';
import 'package:basic_bible/src/features/annotations/models/note_filters.dart';
import 'package:basic_bible/src/features/annotations/models/user_annotations.dart';
import 'package:basic_bible/src/features/annotations/presentation/notes_filter_bar.dart';
import 'package:basic_bible/src/features/reader/application/view_models/bible_library_view_models.dart';
import 'package:basic_bible/src/models/bible_models.dart';
import 'package:basic_bible/src/widgets/system_inset_padding.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef NoteCardBuilder =
    Widget Function(
      BuildContext context,
      UserAnnotation annotation,
      List<BibleBook> books,
    );

/// A searchable, filterable list of the user's notes, as a whole page.
///
/// The shared body of the Notes screen and the "Add to Note" picker, so the
/// two look and search alike. It owns the search and filter state and the
/// app bar, which turns into the search field (like the Versions screen)
/// rather than showing a search row under a static bar. Callers choose which
/// annotations are listed ([include]) and build each card ([cardBuilder]).
class NotesBrowser extends ConsumerStatefulWidget {
  const NotesBrowser({
    super.key,
    required this.title,
    required this.emptyMessage,
    required this.cardBuilder,
    this.include,
    this.showTypeFilter = true,
  });

  /// The app bar title while not searching.
  final Widget title;

  /// Shown when there is nothing to list at all (before any filtering).
  final String emptyMessage;
  final NoteCardBuilder cardBuilder;

  /// Which annotations are listed; all of them when null.
  final bool Function(UserAnnotation annotation)? include;

  /// See [NotesFilterBar.showTypeFilter].
  final bool showTypeFilter;

  @override
  ConsumerState<NotesBrowser> createState() => _NotesBrowserState();
}

class _NotesBrowserState extends ConsumerState<NotesBrowser> {
  final _searchController = TextEditingController();
  bool _isSearching = false;
  NotesFilter _filter = const NotesFilter();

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

  void _setQuery(String query) =>
      setState(() => _filter = _filter.copyWith(query: query));

  void _startSearch() {
    _searchController.clear();
    setState(() {
      _isSearching = true;
      _filter = _filter.copyWith(query: '');
    });
  }

  void _stopSearch() {
    _searchController.clear();
    setState(() {
      _isSearching = false;
      _filter = _filter.copyWith(query: '');
    });
  }

  void _clearAllFilters() {
    _searchController.clear();
    setState(() => _filter = const NotesFilter());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final annotationsAsync = ref.watch(userAnnotationsProvider);
    final books = ref.watch(readableBibleBooksProvider).value ?? const [];

    return Scaffold(
      appBar: _isSearching ? _buildSearchAppBar(l10n) : _buildAppBar(l10n),
      body: annotationsAsync.when(
        data: (all) {
          final include = widget.include;
          final annotations = include == null
              ? all
              : all.where(include).toList(growable: false);
          if (annotations.isEmpty) {
            return _Message(text: widget.emptyMessage);
          }

          final filtered = _filter.apply(
            annotations,
            books: books,
            now: DateTime.now(),
          );
          return Column(
            children: [
              NotesFilterBar(
                filter: _filter,
                onChanged: (filter) => setState(() => _filter = filter),
                onClearAll: _clearAllFilters,
                translationOptions: noteTranslationOptions(annotations),
                tagOptions: ref.watch(tagCatalogProvider).tags,
                showTypeFilter: widget.showTypeFilter,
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
                child: filtered.isEmpty
                    ? _Message(
                        text: l10n.notesNoMatchMessage,
                        action: TextButton(
                          onPressed: _clearAllFilters,
                          child: Text(l10n.clearFiltersAction),
                        ),
                      )
                    : NotificationListener<ScrollNotification>(
                        onNotification: _handleListScroll,
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(
                            16,
                            8,
                            16,
                            16,
                          ).withSystemBottom(context),
                          itemCount: filtered.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) => widget.cardBuilder(
                            context,
                            filtered[index],
                            books,
                          ),
                        ),
                      ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) =>
            Center(child: Text(l10n.failedToLoadNotes('$error'))),
      ),
    );
  }

  AppBar _buildAppBar(AppLocalizations l10n) {
    return AppBar(
      title: widget.title,
      actions: [
        IconButton(
          onPressed: _startSearch,
          icon: const Icon(Icons.search),
          tooltip: l10n.searchNotesTooltip,
        ),
      ],
    );
  }

  AppBar _buildSearchAppBar(AppLocalizations l10n) {
    return AppBar(
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: _stopSearch,
      ),
      title: TextField(
        controller: _searchController,
        autofocus: true,
        decoration: InputDecoration(
          hintText: l10n.searchNotesHint,
          border: InputBorder.none,
        ),
        onChanged: (value) => _setQuery(value.trim()),
      ),
      actions: [
        if (_filter.query.isNotEmpty)
          IconButton(
            icon: const Icon(Icons.clear),
            onPressed: () {
              _searchController.clear();
              _setQuery('');
            },
          ),
      ],
    );
  }
}

/// Centered message for an empty or fully filtered-out list.
class _Message extends StatelessWidget {
  const _Message({required this.text, this.action});

  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final action = this.action;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(text, textAlign: TextAlign.center),
            if (action != null) ...[const SizedBox(height: 12), action],
          ],
        ),
      ),
    );
  }
}
