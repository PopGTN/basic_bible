import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/home/application/view_models/reader_link_opener.dart';
import 'package:basic_bible/src/features/reader/models/reader_deep_link.dart';
import 'package:basic_bible/src/features/sync/application/view_models/app_data_sync_view_models.dart';
import 'package:basic_bible/src/features/sync/models/reading_position.dart';
import 'package:basic_bible/src/models/bible_models.dart';
import 'package:basic_bible/src/utils/reference_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Shows "Continue reading John 3:16 from your other device?" when a sync
/// brings a newer reading position. Call from the home shell's `build`.
///
/// Accepting opens it through [ReaderLinkOpener], which only switches to
/// the position's translation when it is readable on this device.
void listenForReadingPositionOffers(BuildContext context, WidgetRef ref) {
  ref.listen<ReadingPosition?>(readingPositionOfferProvider, (_, offer) {
    if (offer == null) return;
    ref.read(readingPositionOfferProvider.notifier).state = null;

    final t = AppLocalizations.of(context)!;
    final bookName = displayBookNameForReference(const [], offer.bookId);
    final place = offer.verse == null
        ? chapterReferenceLabel(bookName, offer.chapter)
        : '$bookName ${offer.chapter}:${offer.verse}';

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(t.syncContinueReading(place)),
          duration: const Duration(seconds: 10),
          action: SnackBarAction(
            label: t.syncContinueReadingAction,
            onPressed: () => ref
                .read(readerLinkOpenerProvider)
                .open(
                  ReaderDeepLink(
                    reference: BibleReference(
                      bookId: offer.bookId,
                      chapter: offer.chapter,
                      verse: offer.verse,
                    ),
                    translationId: offer.translationId,
                  ),
                ),
          ),
        ),
      );
  });
}
