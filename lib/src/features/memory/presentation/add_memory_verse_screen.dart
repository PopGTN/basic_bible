import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/annotations/presentation/tag_input_field.dart';
import 'package:basic_bible/src/features/memory/application/view_models/memory_view_models.dart';
import 'package:basic_bible/src/features/memory/models/memory_text.dart';
import 'package:basic_bible/src/features/memory/models/memory_verse.dart';
import 'package:basic_bible/src/features/memory/presentation/exercises/memory_passage_text.dart';
import 'package:basic_bible/src/features/reader/application/view_models/bible_library_view_models.dart';
import 'package:basic_bible/src/features/reader/application/view_models/reader_session_view_models.dart';
import 'package:basic_bible/src/models/bible_models.dart';
import 'package:basic_bible/src/utils/reference_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What to offer on the "Add memory verse" page.
class MemoryVerseDraft {
  const MemoryVerseDraft({
    required this.choices,
    required this.translationId,
    this.translationName = '',
    this.tags = const [],
    this.canExtend = false,
  });

  /// The passages to choose from, each a list of verses of one book in
  /// reading order. A note with several verse ranges offers each.
  final List<List<BibleReference>> choices;
  final String translationId;
  final String translationName;
  final List<String> tags;

  /// One verse picked by reference: offer "Through verse" to make it a
  /// range within its chapter.
  final bool canExtend;
}

/// Saves a passage to the memory game: shows its text in the chosen
/// translation, lets the user tag it, and pops with a [MemoryAddResult].
class AddMemoryVerseScreen extends ConsumerStatefulWidget {
  const AddMemoryVerseScreen({super.key, required this.draft});

  final MemoryVerseDraft draft;

  @override
  ConsumerState<AddMemoryVerseScreen> createState() =>
      _AddMemoryVerseScreenState();
}

typedef _Loaded = ({
  List<MemoryVerseLine> lines,
  String translationId,
  String translationName,
});

class _AddMemoryVerseScreenState extends ConsumerState<AddMemoryVerseScreen> {
  int _choice = 0;
  int? _endVerse;
  List<int> _verseNumbers = const [];
  late List<String> _tags = [...widget.draft.tags];
  _Loaded? _loaded;
  bool _loading = true;
  bool _saving = false;
  int _loadGeneration = 0;

  @override
  void initState() {
    super.initState();
    _load();
    if (widget.draft.canExtend) _loadVerseNumbers();
  }

  List<BibleReference> get _references {
    final chosen = widget.draft.choices[_choice];
    final end = _endVerse;
    if (!widget.draft.canExtend || end == null) return chosen;
    final start = chosen.first;
    return [
      for (var v = start.verse!; v <= end; v++)
        BibleReference(bookId: start.bookId, chapter: start.chapter, verse: v),
    ];
  }

  /// The draft's translation first; if this device lacks the passage in it
  /// (a note synced from another device), the reader's, then KJV.
  Future<void> _load() async {
    final generation = ++_loadGeneration;
    setState(() => _loading = true);
    final loader = ref.read(memoryPassageLoaderProvider);
    final candidates = {
      widget.draft.translationId,
      ref.read(currentTranslationProvider),
      'kjv',
    };
    _Loaded? loaded;
    for (final id in candidates) {
      final lines = await loader.load(id, _references);
      if (lines != null) {
        loaded = (
          lines: lines,
          translationId: id,
          translationName: await _translationName(id),
        );
        break;
      }
    }
    if (!mounted || generation != _loadGeneration) return;
    setState(() {
      _loaded = loaded;
      _loading = false;
    });
  }

  Future<String> _translationName(String id) async {
    if (id == widget.draft.translationId &&
        widget.draft.translationName.isNotEmpty) {
      return widget.draft.translationName;
    }
    try {
      final all = await ref.read(availableTranslationsProvider.future);
      return all.where((t) => t.id == id).firstOrNull?.name ?? id;
    } catch (_) {
      return id;
    }
  }

  Future<void> _loadVerseNumbers() async {
    final start = widget.draft.choices.first.first;
    final numbers = await ref
        .read(memoryPassageLoaderProvider)
        .verseNumbers(widget.draft.translationId, start.bookId, start.chapter);
    if (!mounted) return;
    setState(
      () => _verseNumbers = [
        for (final n in numbers)
          if (n >= start.verse! && n < start.verse! + maxMemoryVerseLines) n,
      ],
    );
  }

  Future<void> _save() async {
    final loaded = _loaded;
    if (loaded == null || _saving) return;
    setState(() => _saving = true);
    final (result, _) = await ref
        .read(memoryVersesProvider.notifier)
        .add(
          bookId: widget.draft.choices[_choice].first.bookId,
          lines: loaded.lines,
          translationId: loaded.translationId,
          translationName: loaded.translationName,
          tags: _tags,
        );
    if (mounted) Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final books = ref.watch(readableBibleBooksProvider).value ?? const [];
    final loaded = _loaded;
    String label(List<BibleReference> refs) => memoryPassageLabel(
      displayBookNameForReference(books, refs.first.bookId),
      [
        for (final r in refs)
          MemoryVerseLine(chapter: r.chapter, verse: r.verse!, text: ''),
      ],
    );
    final canSave = loaded != null && !_loading && !_saving;

    return Scaffold(
      appBar: AppBar(
        title: Text(t.memoryAddTitle),
        actions: [
          TextButton(
            onPressed: canSave ? _save : null,
            child: Text(t.saveAction),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            if (widget.draft.choices.length > 1) ...[
              Text(t.memoryWhichVerses, style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var i = 0; i < widget.draft.choices.length; i++)
                    ChoiceChip(
                      label: Text(label(widget.draft.choices[i])),
                      selected: i == _choice,
                      onSelected: (_) {
                        setState(() => _choice = i);
                        _load();
                      },
                    ),
                ],
              ),
              const SizedBox(height: 16),
            ],
            Text(
              label(_references),
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            if (loaded != null)
              Text(
                loaded.translationName,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            if (widget.draft.canExtend && _verseNumbers.length > 1) ...[
              const SizedBox(height: 12),
              _ThroughVerse(
                numbers: _verseNumbers,
                value: _endVerse ?? _verseNumbers.first,
                onChanged: (verse) {
                  setState(() => _endVerse = verse);
                  _load();
                },
              ),
            ],
            const SizedBox(height: 16),
            Card(
              elevation: 0,
              color: theme.colorScheme.surfaceContainerLow,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : loaded == null
                    ? Text(t.memoryTextUnavailable)
                    : MemoryPassageText(
                        tokens: tokenizeMemoryLines([
                          for (final line in loaded.lines) line.text,
                        ]),
                      ),
              ),
            ),
            const SizedBox(height: 24),
            TagInputField(
              tags: _tags,
              catalog: ref.watch(memoryTagCatalogProvider),
              labelText: t.memoryTagsLabel,
              hintText: t.memoryTagsHint,
              onChanged: (tags) => setState(() => _tags = tags),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: canSave ? _save : null,
              icon: const Icon(Icons.psychology_outlined),
              label: Text(t.memorizeAction),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ThroughVerse extends StatelessWidget {
  const _ThroughVerse({
    required this.numbers,
    required this.value,
    required this.onChanged,
  });

  final List<int> numbers;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: AppLocalizations.of(context)!.memoryThroughVerse,
        border: const OutlineInputBorder(),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          value: numbers.contains(value) ? value : numbers.first,
          isDense: true,
          isExpanded: true,
          items: [
            for (final n in numbers)
              DropdownMenuItem(value: n, child: Text('$n')),
          ],
          onChanged: (n) {
            if (n != null) onChanged(n);
          },
        ),
      ),
    );
  }
}
