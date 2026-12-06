import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/prayer/application/prayer_providers.dart';
import 'package:basic_bible/src/features/prayer/application/prayer_verse_text.dart';
import 'package:basic_bible/src/features/prayer/data/prayer_list_repository.dart';
import 'package:basic_bible/src/features/prayer/models/prayer_item.dart';
import 'package:basic_bible/src/features/prayer/presentation/prayer_list_screen.dart';
import 'package:basic_bible/src/features/prayer/presentation/prayer_verse_sheet.dart';
import 'package:basic_bible/src/features/reader/application/view_models/bible_library_view_models.dart';
import 'package:basic_bible/src/features/reader/application/view_models/reader_session_view_models.dart';
import 'package:basic_bible/src/features/reader/presentation/reader_scope.dart';
import 'package:basic_bible/src/features/reader/presentation/reference_picker/reference_picker_screen.dart';
import 'package:basic_bible/src/models/bible_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Add or edit a prayer: title, details, a Bible passage; mark it answered,
/// move it back, or delete it.
class PrayerEditorScreen extends ConsumerStatefulWidget {
  const PrayerEditorScreen({super.key, this.prayerId, this.initialVerse});

  static const newRoutePath = '/home/prayer-list/new';
  static String editRoutePath(String id) => '/home/prayer-list/$id';

  /// Null for a new prayer.
  final String? prayerId;

  /// For a new prayer started from a verse in the reader.
  final PrayerVerse? initialVerse;

  @override
  ConsumerState<PrayerEditorScreen> createState() => _PrayerEditorState();
}

class _PrayerEditorState extends ConsumerState<PrayerEditorScreen> {
  late final TextEditingController _title;
  late final TextEditingController _details;
  PrayerVerse? _verse;
  PrayerItem? _original;
  bool _saving = false;

  /// Set once this screen closes itself (saved or deleted): leaving is then
  /// not "discarding", and the prayer it showed stays on screen during the
  /// exit animation even if it was just removed.
  bool _leaving = false;
  PrayerItem? _shown;

  bool get _isNew => widget.prayerId == null;

  @override
  void initState() {
    super.initState();
    _original = widget.prayerId == null
        ? null
        : ref.read(prayerListProvider.notifier).byId(widget.prayerId!);
    _title = TextEditingController(text: _original?.title ?? '')
      ..addListener(_changed);
    _details = TextEditingController(text: _original?.details ?? '')
      ..addListener(_changed);
    _verse = _original?.verse ?? widget.initialVerse;
  }

  @override
  void dispose() {
    _title.dispose();
    _details.dispose();
    super.dispose();
  }

  /// What the screen shows that depends on the text: Save enabled, and
  /// whether leaving asks to discard. Rebuilt only when one of them flips,
  /// not on every keystroke.
  (bool, bool) _textState = (false, false);

  void _changed() {
    final next = (_canSave, _dirty);
    if (next == _textState) return;
    setState(() => _textState = next);
  }

  bool get _dirty =>
      _title.text.trim() != (_original?.title ?? '') ||
      _details.text.trim() != (_original?.details ?? '') ||
      _verse != (_original?.verse ?? widget.initialVerse) ||
      (_isNew && widget.initialVerse != null);

  bool get _canSave => _title.text.trim().isNotEmpty && !_saving;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    // What this build shows, whatever triggered it (see [_changed]).
    _textState = (_canSave, _dirty);
    // Follows changes from Pray mode or a sync while open.
    final current = _isNew
        ? null
        : _leaving
        ? _shown
        : ref.watch(
            prayerListProvider.select(
              (list) => list.where((i) => i.id == widget.prayerId).firstOrNull,
            ),
          );
    _shown = current;
    if (!_isNew && current == null) {
      // Removed meanwhile (here or by a sync from another device).
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(t.prayerNotFound)),
      );
    }

    // The picker needs the readable books; they are usually loaded already.
    final booksReady =
        ref.watch(readableBibleBooksProvider).value?.isNotEmpty ?? false;

    return PopScope(
      canPop: _leaving || !_dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _confirmDiscard() && context.mounted) context.pop();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_isNew ? t.prayerNewTitle : t.prayerEditTitle),
          actions: [
            TextButton(
              onPressed: _canSave ? _save : null,
              child: Text(t.saveAction),
            ),
            if (current != null) _menu(t, current),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (current?.answeredAt case final answeredAt?)
              _AnsweredBanner(
                date: formatPrayerDate(context, answeredAt),
                note: current!.answerNote,
                onEdit: () => _markAnswered(current),
              ),
            TextField(
              controller: _title,
              autofocus: _isNew,
              textCapitalization: TextCapitalization.sentences,
              inputFormatters: [
                LengthLimitingTextInputFormatter(
                  PrayerListRepository.maxTitleLength,
                ),
              ],
              decoration: InputDecoration(
                labelText: t.prayerTitleLabel,
                hintText: t.prayerTitleHint,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _details,
              minLines: 4,
              maxLines: 12,
              textCapitalization: TextCapitalization.sentences,
              inputFormatters: [
                LengthLimitingTextInputFormatter(
                  PrayerListRepository.maxDetailsLength,
                ),
              ],
              decoration: InputDecoration(
                labelText: t.prayerDetailsLabel,
                hintText: t.prayerDetailsHint,
                alignLabelWithHint: true,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: _verse == null
                  ? OutlinedButton.icon(
                      onPressed: booksReady ? _pickVerse : null,
                      icon: const Icon(Icons.menu_book_outlined),
                      label: Text(t.prayerVerseAdd),
                    )
                  : Wrap(
                      spacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        InputChip(
                          avatar: const Icon(Icons.menu_book_outlined),
                          label: Text(
                            prayerVerseLabel(
                              _verse!,
                              books:
                                  ref.watch(readableBibleBooksProvider).value ??
                                  const [],
                            ),
                          ),
                          tooltip: t.prayerVerseShow,
                          // A sheet over this screen, so nothing unsaved is
                          // lost.
                          onPressed: () =>
                              showPrayerVerseSheet(context, ref, _verse!),
                          onDeleted: () => setState(() => _verse = null),
                          deleteButtonTooltipMessage: t.prayerVerseRemove,
                        ),
                        TextButton(
                          onPressed: booksReady ? _pickVerse : null,
                          child: Text(t.prayerVerseChange),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _menu(AppLocalizations t, PrayerItem current) =>
      PopupMenuButton<_MenuAction>(
        onSelected: (action) => switch (action) {
          _MenuAction.answered => _markAnswered(current),
          _MenuAction.unanswered => _markUnanswered(current),
          _MenuAction.delete => _delete(current),
        },
        itemBuilder: (context) => [
          if (current.isAnswered)
            PopupMenuItem(
              value: _MenuAction.unanswered,
              child: Text(t.prayerMoveBack),
            )
          else
            PopupMenuItem(
              value: _MenuAction.answered,
              child: Text(t.prayerMarkAnswered),
            ),
          PopupMenuItem(value: _MenuAction.delete, child: Text(t.prayerDelete)),
        ],
      );

  Future<void> _save() async {
    setState(() => _saving = true);
    final notifier = ref.read(prayerListProvider.notifier);
    if (_isNew) {
      await notifier.add(
        title: _title.text,
        details: _details.text,
        verse: _verse,
      );
    } else {
      await notifier.edit(
        widget.prayerId!,
        title: _title.text,
        details: _details.text,
        verse: _verse,
      );
    }
    _leave();
  }

  /// Closes this screen (after the next frame, so the back guard sees
  /// [_leaving]), then runs [then] while this context is still mounted.
  void _leave([VoidCallback? then]) {
    if (!mounted) return;
    setState(() => _leaving = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.pop();
      then?.call();
    });
  }

  /// Chooses the passage with the reader's own reference picker: a verse,
  /// or a whole chapter. (A range comes from selecting verses in the reader
  /// and tapping "Pray".)
  Future<void> _pickVerse() async {
    final books = ref.read(readableBibleBooksProvider).value;
    if (books == null || books.isEmpty) return;
    final current = _verse;
    final picked = await Navigator.of(context).push<BibleReference>(
      MaterialPageRoute(
        builder: inReaderScope(
          context,
          (context) => ReferencePickerScreen(
            books: books,
            currentReference: current == null
                ? ref.read(currentReferenceProvider)
                : BibleReference(
                    bookId: current.bookId,
                    chapter: current.chapter,
                    verse: current.verse,
                  ),
            showVerseSelector: true,
          ),
        ),
      ),
    );
    if (picked == null || !mounted) return;
    setState(
      () => _verse = PrayerVerse(
        bookId: picked.bookId,
        chapter: picked.chapter,
        verse: picked.verse,
      ),
    );
  }

  Future<void> _markAnswered(PrayerItem item) async {
    final note = await showPrayerAnswerDialog(
      context,
      initial: item.answerNote,
    );
    if (note == null) return;
    await ref
        .read(prayerListProvider.notifier)
        .markAnswered(item.id, note: note);
  }

  Future<void> _markUnanswered(PrayerItem item) =>
      ref.read(prayerListProvider.notifier).markUnanswered(item.id);

  /// Back to the list first, so its Undo has something to restore into.
  void _delete(PrayerItem item) =>
      _leave(() => removePrayerWithUndo(context, ref, item));

  Future<bool> _confirmDiscard() async {
    final t = AppLocalizations.of(context)!;
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.prayerDiscardTitle),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(t.prayerKeepEditing),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(t.prayerDiscardAction),
          ),
        ],
      ),
    );
    return discard ?? false;
  }
}

enum _MenuAction { answered, unanswered, delete }

class _AnsweredBanner extends StatelessWidget {
  const _AnsweredBanner({
    required this.date,
    required this.note,
    required this.onEdit,
  });

  final String date;
  final String note;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      color: theme.colorScheme.secondaryContainer,
      child: ListTile(
        leading: Icon(
          Icons.check_circle,
          color: theme.colorScheme.onSecondaryContainer,
        ),
        title: Text(t.prayerAnsweredOn(date)),
        subtitle: note.isEmpty ? null : Text(note),
        trailing: IconButton(
          tooltip: t.prayerAnswerEdit,
          icon: const Icon(Icons.edit_outlined),
          onPressed: onEdit,
        ),
      ),
    );
  }
}

/// Asks how a prayer was answered (optional). Null when cancelled.
Future<String?> showPrayerAnswerDialog(
  BuildContext context, {
  String initial = '',
}) => showDialog<String>(
  context: context,
  builder: (context) => _AnswerDialog(initial: initial),
);

class _AnswerDialog extends StatefulWidget {
  const _AnswerDialog({required this.initial});

  final String initial;

  @override
  State<_AnswerDialog> createState() => _AnswerDialogState();
}

class _AnswerDialogState extends State<_AnswerDialog> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(t.prayerAnswerDialogTitle),
      content: TextField(
        controller: _controller,
        autofocus: true,
        minLines: 2,
        maxLines: 6,
        textCapitalization: TextCapitalization.sentences,
        inputFormatters: [
          LengthLimitingTextInputFormatter(
            PrayerListRepository.maxDetailsLength,
          ),
        ],
        decoration: InputDecoration(hintText: t.prayerAnswerDialogHint),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text),
          child: Text(t.prayerMarkAnswered),
        ),
      ],
    );
  }
}
