import 'dart:async';

import 'package:basic_bible/src/features/library/data/app_bible_repository.dart';
import 'package:basic_bible/src/features/reader/application/view_models/bible_library_view_models.dart';
import 'package:basic_bible/src/features/reader/application/view_models/reader_session_view_models.dart';
import 'package:basic_bible/src/features/verse_of_day/application/local_date_view_model.dart';
import 'package:basic_bible/src/features/verse_of_day/data/verse_of_day_list_repository.dart';
import 'package:basic_bible/src/features/verse_of_day/data/verse_of_day_schedule.dart';
import 'package:basic_bible/src/services/shared_preferences_provider.dart';
import 'package:basic_bible/src/utils/reference_utils.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Which verse to load: [year]/[month]/[day] is the reader's local date.
typedef VerseOfDayRequest = ({
  String translationId,
  int year,
  int month,
  int day,
});

/// Today's verse with its text, ready to show.
class VerseOfDay {
  const VerseOfDay({
    required this.entry,
    required this.translationId,
    required this.bookName,
    required this.text,
  });

  final VerseOfDayEntry entry;

  /// The translation the text came from (the reader's own, or KJV when the
  /// verse is not available in it).
  final String translationId;
  final String bookName;
  final String text;

  /// What is copied or shared: reference, text, translation.
  String get shareText =>
      '$referenceLabel\n$text\n(${translationId.toUpperCase()})';

  String get referenceLabel =>
      '$bookName ${entry.chapter}:${entry.firstVerse}'
      '${entry.isRange ? '-${entry.lastVerse}' : ''}';
}

const String _fallbackTranslationId = 'kjv';

final verseOfDayListRepositoryProvider = Provider<VerseOfDayListRepository>(
  (ref) =>
      VerseOfDayListRepository(prefs: ref.watch(sharedPreferencesProvider)),
);

/// The list of verses to use: the last good downloaded list if there is one,
/// else the one bundled in the app. Never waits on the network; a newer list
/// is requested in the background and swapped in when it arrives.
final verseOfDayScheduleProvider =
    FutureProvider.autoDispose<VerseOfDaySchedule>((ref) {
      final repository = ref.watch(verseOfDayListRepositoryProvider);
      if (repository.isStale) {
        unawaited(
          repository.refresh().then((changed) {
            if (changed && ref.mounted) ref.invalidateSelf();
          }),
        );
      }
      return repository.loadCached() ?? VerseOfDaySchedule.bundled;
    });

/// Reads the verse text from the Bible already on the device (no network),
/// in the reader's current translation when it has the verse, else KJV.
final verseOfDayProvider = FutureProvider.autoDispose
    .family<VerseOfDay?, VerseOfDayRequest>((ref, request) async {
      final repository = ref.read(bibleRepositoryProvider);
      final schedule = await ref.watch(verseOfDayScheduleProvider.future);
      final entry = schedule.entryFor(request.year, request.month, request.day);

      Future<VerseOfDay?> attempt(String translationId) async {
        try {
          final books = await repository.loadLocalBibleShell(translationId);
          final book = books.where((b) => b.id == entry.bookId).firstOrNull;
          if (book == null) return null;
          final chapter = await repository.loadChapterVerses(
            translationId,
            book.id,
            entry.chapter,
          );
          if (chapter == null) return null;
          final verses = chapter.verses
              .where(
                (v) =>
                    v.number >= entry.firstVerse && v.number <= entry.lastVerse,
              )
              .toList();
          if (verses.isEmpty) return null;
          return VerseOfDay(
            entry: entry,
            translationId: translationId,
            bookName: preferredBookName(book),
            text: verses.map((v) => v.text.trim()).join(' '),
          );
        } catch (_) {
          // A translation that is missing or unreadable is not an error here:
          // the caller falls back to KJV, then to the "not available" state.
          return null;
        }
      }

      final preferred = await attempt(request.translationId);
      if (preferred != null ||
          request.translationId == _fallbackTranslationId) {
        return preferred;
      }
      return attempt(_fallbackTranslationId);
    });

/// Today's verse in the reader's translation. It follows the local date and
/// the translation, so the screen and the Home card just watch this.
final todaysVerseProvider = Provider.autoDispose<AsyncValue<VerseOfDay?>>((
  ref,
) {
  final date = ref.watch(localDateProvider);
  final translationId = ref.watch(currentTranslationProvider);
  return ref.watch(
    verseOfDayProvider((
      translationId: translationId,
      year: date.year,
      month: date.month,
      day: date.day,
    )),
  );
});
