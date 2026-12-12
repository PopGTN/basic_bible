import 'package:basic_bible/src/features/annotations/models/tag_catalog.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Tag entry for a note: the tags already on the note show as removable chips
/// inside the field, and typing suggests tags used on other notes.
///
/// - Tap a suggestion, press Enter, or type a comma to add a tag. Pasting
///   `"faith, hope, love"` adds all three.
/// - A tag that matches an existing one apart from letter case reuses the
///   existing spelling ([TagCatalog.canonicalize]), so the Tags filter on the
///   Notes screen does not end up with two entries for the same tag.
/// - Backspace in an empty field (hardware keyboard) removes the last tag.
/// - Text left in the field when it loses focus is added as a tag, so a tag
///   typed but not confirmed is not silently lost when the user taps Save.
///
/// Controlled: [tags] is the source of truth and every change is reported
/// through [onChanged].
class TagInputField extends StatefulWidget {
  const TagInputField({
    super.key,
    required this.tags,
    required this.catalog,
    required this.onChanged,
    this.labelText,
    this.hintText,
    this.maxSuggestions = 8,
  });

  final List<String> tags;
  final TagCatalog catalog;
  final ValueChanged<List<String>> onChanged;
  final String? labelText;
  final String? hintText;
  final int maxSuggestions;

  @override
  State<TagInputField> createState() => _TagInputFieldState();
}

class _TagInputFieldState extends State<TagInputField> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode(debugLabel: 'TagInputField');

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_handleFocusChange);
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_handleFocusChange)
      ..dispose();
    _controller.dispose();
    super.dispose();
  }

  void _handleFocusChange() {
    // Rebuild for the decorator's focused state, and keep a half-typed tag.
    if (!_focusNode.hasFocus) _commitPendingText();
    setState(() {});
  }

  /// Adds the [candidates] that are not on the note yet (case-insensitive).
  void _addTags(Iterable<String> candidates) {
    final next = [...widget.tags];
    final present = {for (final tag in next) tag.toLowerCase()};
    for (final candidate in candidates) {
      final tag = widget.catalog.canonicalize(candidate);
      if (tag.isEmpty || !present.add(tag.toLowerCase())) continue;
      next.add(tag);
    }
    if (next.length != widget.tags.length) widget.onChanged(next);
  }

  void _removeTag(String tag) {
    widget.onChanged([
      for (final existing in widget.tags)
        if (existing != tag) existing,
    ]);
  }

  void _commitPendingText() {
    final text = _controller.text;
    if (normalizeTag(text).isEmpty) return;
    _addTags(text.split(','));
    _controller.clear();
  }

  void _handleTextChanged(String text) {
    if (!text.contains(',')) return;
    // Everything before the last comma is complete; the rest stays editable.
    final parts = text.split(',');
    _addTags(parts.take(parts.length - 1));
    final remainder = parts.last.trimLeft();
    _controller.value = TextEditingValue(
      text: remainder,
      selection: TextSelection.collapsed(offset: remainder.length),
    );
  }

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    final isBackspace =
        event.logicalKey == LogicalKeyboardKey.backspace &&
        (event is KeyDownEvent || event is KeyRepeatEvent);
    if (isBackspace && _controller.text.isEmpty && widget.tags.isNotEmpty) {
      _removeTag(widget.tags.last);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    return RawAutocomplete<_TagOption>(
      textEditingController: _controller,
      focusNode: _focusNode,
      displayStringForOption: (option) => option.tag,
      optionsBuilder: (value) => normalizeTag(value.text).isEmpty
          // Suggest while typing only; this also closes the list after a
          // suggestion is picked and the field is cleared.
          ? const <_TagOption>[]
          : [
              for (final tag in widget.catalog.suggestionsFor(
                value.text,
                exclude: widget.tags,
                limit: widget.maxSuggestions,
              ))
                _TagOption(tag),
            ],
      onSelected: (option) {
        _addTags([option.tag]);
        _controller.clear();
      },
      fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) =>
          _buildField(context),
      optionsViewBuilder: (context, onSelected, options) =>
          _TagSuggestions(options: options.toList(), onSelected: onSelected),
    );
  }

  Widget _buildField(BuildContext context) {
    final hasTags = widget.tags.isNotEmpty;
    return GestureDetector(
      // Tapping the space around the chips focuses the text field, as it
      // would for a plain TextField.
      behavior: HitTestBehavior.translucent,
      onTap: _focusNode.requestFocus,
      child: InputDecorator(
        isFocused: _focusNode.hasFocus,
        isEmpty: !hasTags && _controller.text.isEmpty,
        decoration: InputDecoration(labelText: widget.labelText),
        child: Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final tag in widget.tags)
              InputChip(
                key: ValueKey('tag-chip-$tag'),
                label: Text(tag),
                onDeleted: () => _removeTag(tag),
                visualDensity: VisualDensity.compact,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            // Grows to fill the rest of the line, and wraps onto its own
            // line once less than this is left.
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 120),
              child: IntrinsicWidth(
                child: Focus(
                  canRequestFocus: false,
                  skipTraversal: true,
                  onKeyEvent: _handleKey,
                  child: TextField(
                    controller: _controller,
                    focusNode: _focusNode,
                    textInputAction: TextInputAction.done,
                    textCapitalization: TextCapitalization.none,
                    decoration: InputDecoration.collapsed(
                      // The label doubles as the hint while there are no
                      // tags; afterwards the hint invites adding more.
                      hintText: hasTags || _focusNode.hasFocus
                          ? widget.hintText
                          : null,
                    ).copyWith(
                      // `collapsed` only clears `border`; the app theme's
                      // enabled/focused borders and fill would otherwise
                      // draw a second pill inside the outer decorator.
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      filled: false,
                    ),
                    onChanged: _handleTextChanged,
                    onSubmitted: (_) => _commitPendingText(),
                    // Keep focus (and the keyboard) after Enter so several
                    // tags can be added in a row.
                    onEditingComplete: () {},
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Wraps a suggested tag so each [RawAutocomplete] option is a distinct
/// object. RawAutocomplete ignores a selection equal to the previous one, so
/// with plain strings a tag that was picked, removed, and picked again would
/// do nothing the second time.
class _TagOption {
  _TagOption(this.tag);

  final String tag;
}

class _TagSuggestions extends StatelessWidget {
  const _TagSuggestions({required this.options, required this.onSelected});

  final List<_TagOption> options;
  final AutocompleteOnSelected<_TagOption> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final highlighted = AutocompleteHighlightedOption.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Material(
        elevation: 3,
        color: theme.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 240),
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 4),
            shrinkWrap: true,
            itemCount: options.length,
            itemBuilder: (context, index) {
              final option = options[index];
              return ListTile(
                dense: true,
                leading: const Icon(Icons.sell_outlined, size: 20),
                title: Text(option.tag),
                selected: index == highlighted,
                onTap: () => onSelected(option),
              );
            },
          ),
        ),
      ),
    );
  }
}
