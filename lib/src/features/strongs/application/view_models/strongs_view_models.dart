import 'package:basic_bible/src/features/library/data/app_bible_repository.dart';
import 'package:basic_bible/src/features/reader/application/view_models/bible_library_view_models.dart';
import 'package:basic_bible/src/features/reader/application/view_models/reader_session_view_models.dart';
import 'package:basic_bible/src/features/strongs/data/strongs_lexicon.dart';
import 'package:basic_bible/src/features/strongs/models/strongs_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Most verses "Find all verses" lists for one number. Hebrew `H430` (God) is
/// in about 2,600 verses of the KJV; the cap keeps the list quick, and the
/// screen says when it was reached.
const int kStrongsConcordanceLimit = 1000;

/// The dictionary, loaded once on first use and kept for the session.
final strongsLexiconProvider = FutureProvider<StrongsLexicon>(
  (ref) => StrongsLexicon.loadBundled(),
);

/// The dictionary entry for a number, or null when there is none.
final strongsEntryProvider = FutureProvider.family<StrongsEntry?, StrongsId>((
  ref,
  id,
) async {
  final lexicon = await ref.watch(strongsLexiconProvider.future);
  return lexicon.lookup(id);
});

/// The verses of the translation being read that use a Strong's number.
/// Empty for a translation without Strong's numbers.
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
