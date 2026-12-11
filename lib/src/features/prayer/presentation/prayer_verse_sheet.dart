import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/home/application/view_models/reader_link_opener.dart';
import 'package:basic_bible/src/features/prayer/application/prayer_verse_text.dart';
import 'package:basic_bible/src/features/prayer/models/prayer_item.dart';
import 'package:basic_bible/src/features/reader/application/view_models/bible_library_view_models.dart';
import 'package:basic_bible/src/features/reader/application/view_models/reader_session_view_models.dart';
import 'package:basic_bible/src/features/reader/models/reader_deep_link.dart';
import 'package:basic_bible/src/features/reader/presentation/reference_picker/reference_preview_sheet.dart';
import 'package:basic_bible/src/models/bible_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Shows a prayer's passage in a sheet over the current screen, in the
/// translation being read, with "Back to prayer" and "Open in Bible".
/// The reader's own preview sheet, so it reads the same everywhere.
Future<void> showPrayerVerseSheet(
  BuildContext context,
  WidgetRef ref,
  PrayerVerse verse,
) {
  final t = AppLocalizations.of(context)!;
  final books = ref.read(readableBibleBooksProvider).value ?? const [];
  final translationId = ref.read(currentTranslationProvider);
  final translationName =
      ref
          .read(availableTranslationsProvider)
          .value
          ?.where((translation) => translation.id == translationId)
          .firstOrNull
          ?.name ??
      t.currentTranslationLabel;
  final start = BibleReference(
    bookId: verse.bookId,
    chapter: verse.chapter,
    verse: verse.verse,
  );

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) => ReferencePreviewSheet(
      referenceLabel: prayerVerseLabel(verse, books: books),
      reference: start,
      range: BibleReferenceRange(start: start, endVerse: verse.endVerse),
      preferredTranslationId: translationId,
      preferredTranslationName: translationName,
      books: books,
      returnLabel: t.prayerBackToPrayer,
      onOpenInBible: (previewContext, preview) async {
        Navigator.of(previewContext).pop();
        await ref
            .read(readerLinkOpenerProvider)
            .open(
              ReaderDeepLink(
                reference: preview.reference,
                translationId: preview.translationId,
                focus: preview.focus,
              ),
            );
        if (context.mounted) context.go('/home');
      },
    ),
  );
}
