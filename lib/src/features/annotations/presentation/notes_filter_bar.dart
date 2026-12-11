import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/annotations/models/note_filters.dart';
import 'package:basic_bible/src/features/annotations/presentation/notes_date_filter.dart';
import 'package:basic_bible/src/utils/localized_labels.dart';
import 'package:basic_bible/src/widgets/horizontal_mouse_scroll_list.dart';
import 'package:flutter/material.dart';

/// The row of filter dropdowns above a notes list (Type, Date, Translation,
/// Tags), with "Clear filters" at the end while any filter is set.
///
/// Stateless: [filter] is the current choice and every change comes back
/// through [onChanged] as a new [NotesFilter].
class NotesFilterBar extends StatelessWidget {
  const NotesFilterBar({
    super.key,
    required this.filter,
    required this.onChanged,
    required this.onClearAll,
    required this.translationOptions,
    required this.tagOptions,
    this.showTypeFilter = true,
  });

  final NotesFilter filter;
  final ValueChanged<NotesFilter> onChanged;
  final VoidCallback onClearAll;

  /// Translation id → display name.
  final List<MapEntry<String, String>> translationOptions;
  final List<String> tagOptions;

  /// Off where only one kind of annotation is listed (the "Add to Note"
  /// picker lists notes only), so the Type filter would do nothing.
  final bool showTypeFilter;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dropdowns = [
      if (showTypeFilter)
        MultiSelectDropdown(
          label: l10n.filterTypeLabel,
          options: [
            for (final type in NoteTypeFilter.values)
              MapEntry(type.name, type.localizedLabel(l10n)),
          ],
          selectedValues: {for (final type in filter.types) type.name},
          onToggled: (name, selected) => onChanged(
            filter.withType(
              NoteTypeFilter.values.byName(name),
              selected: selected,
            ),
          ),
        ),
      NotesDateFilterDropdown(
        field: filter.dateField,
        range: filter.dateRange,
        onFieldChanged: (field) => onChanged(filter.copyWith(dateField: field)),
        onRangeChanged: (range) => onChanged(filter.copyWith(dateRange: range)),
      ),
      if (translationOptions.isNotEmpty)
        MultiSelectDropdown(
          label: l10n.filterTranslationLabel,
          options: translationOptions,
          selectedValues: filter.translationIds,
          onToggled: (id, selected) =>
              onChanged(filter.withTranslation(id, selected: selected)),
        ),
      if (tagOptions.isNotEmpty)
        MultiSelectDropdown(
          label: l10n.filterTagsLabel,
          options: [for (final tag in tagOptions) MapEntry(tag, tag)],
          selectedValues: filter.tags,
          onToggled: (tag, selected) =>
              onChanged(filter.withTag(tag, selected: selected)),
        ),
    ];
    final showClear = filter.isActive;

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
                  end: showClear ? 8 : 16,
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
          if (showClear)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: TextButton(
                onPressed: onClearAll,
                child: Text(l10n.clearFiltersAction),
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
class MultiSelectDropdown extends StatelessWidget {
  const MultiSelectDropdown({
    super.key,
    required this.label,
    required this.options,
    required this.selectedValues,
    required this.onToggled,
  });

  final String label;

  /// Value → display label.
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
