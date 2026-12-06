import 'package:basic_bible/src/features/reader/application/view_models/bible_library_view_models.dart';
import 'package:basic_bible/src/features/reader/application/view_models/reader_session_view_models.dart';
import 'package:basic_bible/src/utils/reference_utils.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Where the reader left off, ready to show on the Home tab.
typedef ContinueReading = ({
  String bookName,
  int chapter,
  String translationId,
});

/// The reader's current book, chapter and translation. The book's display name
/// follows the "Book names" setting; until the book list has loaded, the book
/// id is shown rather than nothing.
final continueReadingProvider = Provider.autoDispose<ContinueReading>(
  (ref) {
    final reference = ref.watch(currentReferenceProvider);
    final translationId = ref.watch(currentTranslationProvider);
    final books = ref.watch(bibleBooksShellProvider).asData?.value ?? const [];
    final book = books.where((b) => b.id == reference.bookId).firstOrNull;
    return (
      bookName: book == null ? reference.bookId : preferredBookName(book),
      chapter: reference.chapter,
      translationId: translationId,
    );
  },
  dependencies: [
    currentReferenceProvider,
    currentTranslationProvider,
    bibleBooksShellProvider,
  ],
);
