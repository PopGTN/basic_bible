import 'dart:async';

import 'package:basic_bible/src/features/library/data/app_bible_repository.dart';
import 'package:basic_bible/src/features/reader/application/view_models/bible_library_view_models.dart';
import 'package:basic_bible/src/features/reader/application/view_models/reader_session_view_models.dart';
import 'package:basic_bible/src/features/settings/application/view_models/language_view_model.dart';
import 'package:basic_bible/src/features/strongs/data/strongs_lexicon.dart';
import 'package:basic_bible/src/features/strongs/data/strongs_meanings.dart';
import 'package:basic_bible/src/features/strongs/models/strongs_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Most verses "Find all verses" lists for one number. Hebrew `H430` (God) is
/// in about 2,600 verses of the KJV; the cap keeps the list quick, and the
/// screen says when it was reached.
const int kStrongsConcordanceLimit = 1000;

/// The dictionary, opened on first use and kept open for the session. Its
/// entries stay in its database; only the ones looked up are read.
final strongsLexiconProvider = FutureProvider<StrongsLexicon>((ref) async {
  final lexicon = await StrongsLexicon.loadBundled();
  ref.onDispose(lexicon.close);
  return lexicon;
});

/// The language the dictionary's meanings are shown in: the app's.
final strongsLanguageProvider = Provider<String>(
  (ref) => ref.watch(languageProvider),
);

/// Downloads the meanings files (overridden in tests).
final strongsMeaningsDownloaderProvider = Provider<StrongsMeaningsDownloader>(
  (ref) => StrongsMeaningsDownloader(),
);

/// The meanings file for a language, or null when it has none (English, or a
/// language without one). Overridden in tests.
final strongsMeaningsFileProvider =
    Provider.family<StrongsMeaningsFile?, String>(
      (ref, language) => strongsMeaningsFileFor(language),
    );

/// Whether the dictionary holds [language]'s meanings: true once its file
/// is on the device. The first time, the file is downloaded and imported.
/// When that fails (usually offline) it is false, the meanings stay English,
/// and the download is tried again after a while
/// ([StrongsMeaningsDownloader.retryDelayAfterFailure]: a minute, doubling up
/// to an hour), so coming back online brings the language without a restart.
final strongsMeaningsReadyProvider = FutureProvider.family<bool, String>((
  ref,
  language,
) async {
  final file = ref.watch(strongsMeaningsFileProvider(language));
  if (file == null) return false;
  final lexicon = await ref.watch(strongsLexiconProvider.future);
  if (await lexicon.meaningsVersion(language) == file.version) return true;
  final downloader = ref.read(strongsMeaningsDownloaderProvider);
  try {
    final bytes = await downloader.download(file);
    await lexicon.importMeanings(language, file.version, bytes);
    downloader.downloaded(language);
    return true;
  } on Object {
    // Offline, or a file that failed its checks: English for now.
    final retry = Timer(
      downloader.retryDelayAfterFailure(language),
      ref.invalidateSelf,
    );
    ref.onDispose(retry.cancel);
    return false;
  }
});

/// The dictionary entry for a number, or null when there is none, with its
/// meanings in the app's language once they are on the device: until then
/// (while they download) in English, and then again in the language. Kept
/// once read, so reopening a word's sheet is instant; that is only the
/// entries someone has looked at.
final strongsEntryProvider = FutureProvider.family<StrongsEntry?, StrongsId>((
  ref,
  id,
) async {
  final lexicon = await ref.watch(strongsLexiconProvider.future);
  final language = ref.watch(strongsLanguageProvider);
  final ready =
      ref.watch(strongsMeaningsReadyProvider(language)).asData?.value ?? false;
  return lexicon.lookup(id, language: ready ? language : null);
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
