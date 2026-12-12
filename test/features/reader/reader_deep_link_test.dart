// Issue #40: links that open the reader at a chapter/verse.

import 'package:basic_bible/src/features/home/application/view_models/home_navigation_view_model.dart';
import 'package:basic_bible/src/features/home/application/view_models/reader_link_opener.dart';
import 'package:basic_bible/src/features/reader/application/view_models/bible_library_view_models.dart';
import 'package:basic_bible/src/features/reader/application/view_models/reader_session_view_models.dart';
import 'package:basic_bible/src/features/reader/models/reader_deep_link.dart';
import 'package:basic_bible/src/models/bible_models.dart';
import 'package:basic_bible/src/services/shared_preferences_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

ReaderDeepLink? _parse(String link) => ReaderDeepLink.tryParse(Uri.parse(link));

void main() {
  group('parsing', () {
    test('full custom-scheme link with verse and translation', () {
      expect(
        _parse('basicbible://bible/JHN/3/16?translation=KJV'),
        const ReaderDeepLink(
          reference: BibleReference(bookId: 'JHN', chapter: 3, verse: 16),
          translationId: 'kjv',
        ),
      );
    });

    test('path-only forms the OS or web hands to the router', () {
      const john3 = BibleReference(bookId: 'JHN', chapter: 3);
      expect(_parse('/bible/John/3')?.reference, john3);
      expect(_parse('/JHN/3')?.reference, john3);
      expect(_parse('/read/John/3')?.reference, john3);
      expect(
        _parse('/bible/JHN.3.16')?.reference,
        const BibleReference(bookId: 'JHN', chapter: 3, verse: 16),
      );
      expect(_parse('/bible/1%20Corinthians/13?t=web')?.translationId, 'web');
    });

    test('app routes and junk are not links', () {
      for (final route in [
        '/',
        '/home',
        '/home/notes',
        '/home/advanced-settings',
        '/login',
        '/coming-soon/audio',
        '/bible/Xyz/1',
        '/bible/John/zero',
        '/bible/John/0',
        '/bible/John/3/x',
        '/bible/John/3/5-2',
        '/bible/John/3/0-4',
        '/bible/John/3/4,',
        '/bible/John/3/2:3-1:9',
        // Too many digits for int: used to throw instead of returning null.
        '/bible/John/3/99999999999999999999',
        '/bible/John/3/1-99999999999999999999',
        '/bible/John/3/99999999999999999999:1',
      ]) {
        expect(_parse(route), isNull, reason: route);
      }
    });

    test('toUri round-trips', () {
      const link = ReaderDeepLink(
        reference: BibleReference(bookId: 'PSA', chapter: 23, verse: 1),
        translationId: 'web',
      );
      expect(
        link.toUri().toString(),
        'basicbible://bible/PSA/23/1?translation=web',
      );
      expect(ReaderDeepLink.tryParse(link.toUri()), link);
    });
  });

  group('verse groups', () {
    BibleReferenceRange range(int chapter, int verse, {int? end, int? endCh}) =>
        BibleReferenceRange(
          start: BibleReference(bookId: 'MRK', chapter: chapter, verse: verse),
          endChapter: endCh,
          endVerse: end,
        );

    test('a passage opens at its first verse and focuses all of it', () {
      final link = _parse(
        'https://bible.joshuamc.ca/bible/MRK/13/11-12?t=kjv',
      )!;
      expect(
        link.reference,
        const BibleReference(bookId: 'MRK', chapter: 13, verse: 11),
      );
      expect(link.translationId, 'kjv');
      expect(link.focus, VerseFocus([range(13, 11, end: 12)]));
    });

    test('separate verses, later chapters and cross-chapter passages', () {
      expect(
        _parse('/bible/MRK/13/7-9,3,5')!.focus,
        VerseFocus([range(13, 3), range(13, 5), range(13, 7, end: 9)]),
      );
      expect(
        _parse('/bible/GEN/1/31-2:3')!.focus?.ranges.single,
        const BibleReferenceRange(
          start: BibleReference(bookId: 'GEN', chapter: 1, verse: 31),
          endChapter: 2,
          endVerse: 3,
        ),
      );
      expect(
        _parse('/bible/MRK.13.37,14:1-2')!.focus,
        VerseFocus([range(13, 37), range(14, 1, end: 2)]),
      );
    });

    test('a single verse carries no separate focus', () {
      expect(_parse('/bible/MRK/13/11')!.focus, isNull);
      expect(_parse('/bible/MRK/13/11-11')!.focus, isNull);
    });

    test('forVerses groups a selection in reading order', () {
      final link = ReaderDeepLink.forVerses(const [
        BibleReference(bookId: 'MRK', chapter: 13, verse: 12),
        BibleReference(bookId: 'MRK', chapter: 13, verse: 11),
        BibleReference(bookId: 'MRK', chapter: 13, verse: 14),
        BibleReference(bookId: 'MRK', chapter: 14, verse: 1),
      ], translationId: 'kjv')!;
      expect(
        link.reference,
        const BibleReference(bookId: 'MRK', chapter: 13, verse: 11),
      );
      expect(
        link.toWebUri().toString(),
        'https://bible.fromgravelhill.ca/bible/MRK/13/11-12,14,14:1?t=kjv',
      );
      expect(
        link.toUri().toString(),
        'basicbible://bible/MRK/13/11-12,14,14:1?translation=kjv',
      );
      expect(ReaderDeepLink.tryParse(link.toWebUri()), link);
      expect(ReaderDeepLink.tryParse(link.toUri()), link);
    });

    test('forVerses keeps one book and handles a single verse', () {
      final link = ReaderDeepLink.forVerses(const [
        BibleReference(bookId: 'JHN', chapter: 3, verse: 16),
        BibleReference(bookId: 'ROM', chapter: 5, verse: 8),
      ])!;
      expect(link.focus, isNull);
      expect(
        link.toWebUri(origin: 'https://example.org/app').toString(),
        'https://example.org/app/bible/JHN/3/16',
      );
      expect(ReaderDeepLink.forVerses(const []), isNull);
    });
  });

  group('opening', () {
    late ProviderContainer container;
    setUp(() async {
      SharedPreferences.setMockInitialValues({'bible_translation': 'kjv'});
      final prefs = await SharedPreferences.getInstance();
      container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          availableTranslationsProvider.overrideWith(
            (ref) async => const [
              BibleTranslation(
                id: 'kjv',
                name: 'KJV',
                language: 'en',
                description: '',
                isLocal: true,
              ),
              BibleTranslation(
                id: 'web',
                name: 'WEB',
                language: 'en',
                description: '',
                sourceType: BibleSourceType.download,
                isLocal: true,
              ),
              BibleTranslation(
                id: 'asv',
                name: 'ASV',
                language: 'en',
                description: '',
                sourceType: BibleSourceType.download,
              ), // not downloaded
            ],
          ),
          // Start on the Menu tab so the test proves the link switches to Bible.
          homeTabIndexProvider.overrideWith((ref) => 1),
        ],
      );
    });
    tearDown(() => container.dispose());

    test('switches translation, reference (with focus) and tab', () async {
      await container
          .read(readerLinkOpenerProvider)
          .open(_parse('basicbible://bible/JHN/3/16?translation=web')!);

      expect(container.read(currentTranslationProvider), 'web');
      const john316 = BibleReference(bookId: 'JHN', chapter: 3, verse: 16);
      expect(container.read(currentReferenceProvider), john316);
      expect(
        container
            .read(currentReferenceProvider.notifier)
            .takeVerseFocus(john316),
        isNotNull,
      );
      expect(container.read(homeTabIndexProvider), bibleTabIndex);
    });

    test('a passage link focuses every verse it names', () async {
      await container
          .read(readerLinkOpenerProvider)
          .open(_parse('/bible/MRK/13/11-12')!);

      const mark1311 = BibleReference(bookId: 'MRK', chapter: 13, verse: 11);
      expect(container.read(currentReferenceProvider), mark1311);
      final focus = container
          .read(currentReferenceProvider.notifier)
          .takeVerseFocus(mark1311);
      expect(focus?.contains('MRK', 13, 11), isTrue);
      expect(focus?.contains('MRK', 13, 12), isTrue);
      expect(focus?.contains('MRK', 13, 13), isFalse);
    });

    test('a translation that is not installed keeps the current one', () async {
      await container
          .read(readerLinkOpenerProvider)
          .open(_parse('/bible/PSA/23?t=asv')!);
      expect(container.read(currentTranslationProvider), 'kjv');
      expect(
        container.read(currentReferenceProvider),
        const BibleReference(bookId: 'PSA', chapter: 23),
      );
    });
  });
}
