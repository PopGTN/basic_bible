import 'dart:io';

import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/strongs/application/strongs_providers.dart';
import 'package:basic_bible/src/features/strongs/data/strongs_lexicon.dart';
import 'package:basic_bible/src/features/strongs/models/strongs_models.dart';
import 'package:basic_bible/src/features/strongs/presentation/strongs_sheet.dart';
import 'package:basic_bible/src/models/bible_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

StrongsLexicon _bundled() => StrongsLexicon.fromGzipBytes(
  File('assets/strongs/strongs_lexicon.json.gz').readAsBytesSync(),
);

BibleVerseSpan _word(String text, String? strongs, {String key = 'strongs'}) =>
    BibleVerseSpan(
      text: text,
      kind: strongs == null
          ? BibleVerseSpanKind.normal
          : BibleVerseSpanKind.word,
      metadata: {if (strongs != null) key: strongs},
    );

void main() {
  group('StrongsId.tryParse', () {
    test('reads the forms Bible data and people use', () {
      for (final text in [
        'H430',
        'h430',
        'H0430',
        ' H 430 ',
        'strong:H430',
        "Strong's H430",
      ]) {
        expect(
          StrongsId.tryParse(text),
          const StrongsId(true, 430),
          reason: text,
        );
      }
      expect(StrongsId.tryParse('G25'), const StrongsId(false, 25));
      expect(StrongsId.tryParse('G0025'), const StrongsId(false, 25));
      expect(StrongsId.tryParse('G25a'), const StrongsId(false, 25));
    });

    test('rejects words, zero and numbers past the dictionary', () {
      for (final text in [
        '',
        'love',
        'H',
        'H0',
        'H8675',
        'G5625',
        'X12',
        'H12 G3',
      ]) {
        expect(StrongsId.tryParse(text), isNull, reason: text);
      }
      expect(StrongsId.tryParse('H8674'), isNotNull);
      expect(StrongsId.tryParse('G5624'), isNotNull);
    });

    test('key is unpadded and padded is four digits', () {
      const id = StrongsId(true, 430);
      expect(id.key, 'H430');
      expect(id.padded, 'H0430');
      expect(const StrongsId(false, 25).padded, 'G0025');
    });

    test('a span can carry several numbers, under either metadata key', () {
      expect(StrongsId.fromSpan(_word('God', 'H0430 H1')), const [
        StrongsId(true, 430),
        StrongsId(true, 1),
      ]);
      expect(StrongsId.fromSpan(_word('love', 'G0025', key: 'strong')), const [
        StrongsId(false, 25),
      ]);
      expect(StrongsId.fromSpan(_word('the', null)), isEmpty);
    });
  });

  group('bundled dictionary', () {
    final lexicon = _bundled();

    test('has every Hebrew and Greek entry', () {
      for (var n = 1; n <= 8674; n++) {
        expect(lexicon.lookup(StrongsId(true, n)), isNotNull, reason: 'H$n');
      }
      var greek = 0;
      for (var n = 1; n <= 5624; n++) {
        if (lexicon.lookup(StrongsId(false, n)) != null) greek++;
      }
      // Strong's numbering leaves gaps (2717, 3203-3302).
      expect(greek, 5523);
    });

    test('H430 is Elohim', () {
      final entry = lexicon.lookup(const StrongsId(true, 430))!;
      expect(entry.word, 'אֱלֹהִים');
      expect(entry.transliteration, contains('lôhîym'));
      expect(entry.origin, contains('{H433}'));
      expect(entry.kjvUsage, contains('God'));
    });

    test('G25 is agapao', () {
      final entry = lexicon.lookup(const StrongsId(false, 25))!;
      expect(entry.word, 'ἀγαπάω');
      expect(entry.definition, contains('to love'));
      expect(entry.kjvUsage, contains('love'));
    });

    test('there is no entry for a number Strong left unused', () {
      expect(lexicon.lookup(const StrongsId(false, 3250)), isNull);
    });
  });

  group('concordance helpers', () {
    final verse = BibleVerse(
      number: 1,
      text: 'In the beginning God created',
      spans: [
        _word('In the', null),
        _word('beginning', 'H7225'),
        _word('God', 'H0430'),
        _word('created', 'H1254'),
      ],
    );

    test('StrongsWord lists the tagged words in order', () {
      final words = StrongsWord.fromVerse(verse);
      expect(words.map((w) => w.text), ['beginning', 'God', 'created']);
      expect(words[1].ids, const [StrongsId(true, 430)]);
    });

    test('searchStrongsInMemory finds a number written either way', () {
      final books = [
        BibleBook(
          id: 'GEN',
          name: 'Genesis',
          shortName: 'Gen',
          bookNumber: 1,
          chapters: [
            BibleChapter(number: 1, verses: [verse]),
            BibleChapter(
              number: 2,
              verses: [
                BibleVerse(
                  number: 4,
                  text: 'LORD God',
                  spans: [_word('LORD God', 'H430')],
                ),
                BibleVerse(
                  number: 5,
                  text: 'none',
                  spans: [_word('none', 'H4300')],
                ),
              ],
            ),
          ],
        ),
      ];
      final hits = searchStrongsInMemory(books, const StrongsId(true, 430));
      expect(hits.map((h) => '${h.hit.chapter}:${h.hit.verse}'), [
        '1:1',
        '2:4',
      ]);
      expect(hits.first.words, ['God']);
      expect(
        searchStrongsInMemory(books, const StrongsId(true, 430), limit: 1),
        hasLength(1),
      );
    });
  });

  testWidgets('the sheet shows the entry and links its cross-references', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          strongsLexiconProvider.overrideWith((ref) async => _bundled()),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () =>
                    showStrongsSheet(context, const StrongsId(true, 430)),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('אֱלֹהִים'), findsOneWidget);
    expect(find.text("Strong's H430"), findsOneWidget);
    expect(find.text('Find all verses'), findsOneWidget);
    // The origin, "plural of H433", links to the other entry.
    expect(find.text('H433'), findsOneWidget);
    await tester.tap(find.text('H433'));
    await tester.pumpAndSettle();
    expect(find.text('אֱלוֹהַּ'), findsOneWidget);
  });
}
