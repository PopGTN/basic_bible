import 'package:basic_bible/src/features/library/data/app_bible_repository.dart';
import 'package:basic_bible/src/features/reader/application/view_models/bible_library_view_models.dart';
import 'package:basic_bible/src/features/reader/application/view_models/reader_session_view_models.dart';
import 'package:basic_bible/src/features/strongs/data/strongs_lexicon.dart';
import 'package:basic_bible/src/features/strongs/models/strongs_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Most verses one Strong's number lists. Hebrew `H430` (God) is in about
/// 2,200 verses; a cap keeps the list responsive and the screen says when it
/// was reached.
const int kStrongsConcordanceLimit = 1000;

/// The dictionary, loaded once on first use.
final strongsLexiconProvider = FutureProvider<StrongsLexicon>(
  (ref) => StrongsLexicon.loadBundled(),
);

/// The dictionary entry for a number, or null when it has none.
final strongsEntryProvider = FutureProvider.family<StrongsEntry?, StrongsId>((
  ref,
  id,
) async {
  final lexicon = await ref.watch(strongsLexiconProvider.future);
  return lexicon.lookup(id);
});

/// Verses of the current translation tagged with a Strong's number. Empty for
/// a translation that carries no Strong's data.
final strongsConcordanceProvider = FutureProvider.autoDispose
    .family<List<StrongsVerseHit>, StrongsId>((ref, id) async {
      final translationId = ref.watch(currentTranslationProvider);
      final repository = ref.watch(bibleRepositoryProvider);
      return repository.searchStrongs(
        translationId,
        id,
        limit: kStrongsConcordanceLimit,
      );
    }, dependencies: [currentTranslationProvider]);
