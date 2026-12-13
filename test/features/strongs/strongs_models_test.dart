// Strong's numbers as Bible files write them, and the bundled dictionary.
// Partly ported from Atrion's fork (Atrion/basic_bible, 503abe3).

import 'dart:io';

import 'package:basic_bible/src/features/strongs/data/strongs_lexicon.dart';
import 'package:basic_bible/src/features/strongs/models/strongs_models.dart';
import 'package:basic_bible/src/features/strongs/presentation/strongs_tooltip.dart';
import 'package:basic_bible/src/models/bible_models.dart';
import 'package:flutter_test/flutter_test.dart';

StrongsLexicon _bundled() =>
    StrongsLexicon.fromGzipBytes(File(kStrongsLexiconAsset).readAsBytesSync());

BibleVerseSpan _word(
  String text,
  String? strongs, {
  String key = 'strongs',
  BibleVerseSpanKind? kind,
}) => BibleVerseSpan(
  text: text,
  kind:
      kind ??
      (strongs == null ? BibleVerseSpanKind.normal : BibleVerseSpanKind.word),
  metadata: {if (strongs != null) key: strongs},
);

void main() {
  group('StrongsId.tryParse', () {
    test('reads the forms Bible files and people use', () {
      for (final text in [
        'H430', // BBE
        'h430',
        'H0430', // KJV, ASV
        ' H 430 ',
        'strong:H430', // OSIS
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
        null,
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
  });

  group('StrongsId.fromSpan', () {
    test('reads several numbers, under either metadata key', () {
      expect(StrongsId.fromSpan(_word('God', 'H0430 H1')), const [
        StrongsId(true, 430),
        StrongsId(true, 1),
      ]);
      expect(StrongsId.fromSpan(_word('the', 'H853|H430')), const [
        StrongsId(true, 853),
        StrongsId(true, 430),
      ]);
      expect(StrongsId.fromSpan(_word('love', 'G0025', key: 'strong')), const [
        StrongsId(false, 25),
      ]);
      expect(StrongsId.fromSpan(_word('the', null)), isEmpty);
    });

    test('lists a number written twice once', () {
      expect(StrongsId.fromSpan(_word('God', 'H430 H0430')), const [
        StrongsId(true, 430),
      ]);
    });

    test('reads Greek texts, which tag every word', () {
      expect(StrongsId.fromSpan(_word('Βίβλος', 'G0976')), const [
        StrongsId(false, 976),
      ]);
    });

    test('keeps the number on words of another kind (red letters)', () {
      final span = _word('love', 'G25', kind: BibleVerseSpanKind.wordsOfJesus);
      expect(StrongsId.fromSpan(span), const [StrongsId(false, 25)]);
    });
  });

  group('StrongsWord.fromVerse', () {
    test('lists tagged words in order, each word and number once', () {
      final verse = BibleVerse(
        number: 1,
        text: 'In the beginning God created the heaven and the earth',
        spans: [
          _word('In', null),
          _word('the', 'H853'),
          _word('beginning', 'H7225'),
          _word('God', 'H0430'),
          _word('the', 'H853'),
          _word('God said', 'H430 H559', key: 'strong'),
        ],
      );
      expect(StrongsWord.fromVerse(verse), const [
        StrongsWord(text: 'the', ids: [StrongsId(true, 853)]),
        StrongsWord(text: 'beginning', ids: [StrongsId(true, 7225)]),
        StrongsWord(text: 'God', ids: [StrongsId(true, 430)]),
        StrongsWord(
          text: 'God said',
          ids: [StrongsId(true, 430), StrongsId(true, 559)],
        ),
      ]);
    });
  });

  group('dictionary text', () {
    test('splits {H433} references from plain text', () {
      final parts = strongsTextParts('plural of {H433}; see {G2316}.');
      expect(parts.map((p) => p.text ?? p.reference!.key), [
        'plural of ',
        'H433',
        '; see ',
        'G2316',
        '.',
      ]);
      expect(parts[1].reference, const StrongsId(true, 433));
    });

    test('plain text writes references as numbers', () {
      expect(strongsPlainText('plural of {H433};'), 'plural of H433;');
    });

    test('shortening cuts at a word break with an ellipsis', () {
      expect(shortenStrongsText('to love', 20), 'to love');
      expect(
        shortenStrongsText('the first, in place, time, order or rank', 22),
        'the first, in place…',
      );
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
      expect(lexicon.length, 8674 + 5523);
    });

    test('H430 is Elohim', () {
      final entry = lexicon.lookup(const StrongsId(true, 430))!;
      expect(entry.word, isNotEmpty);
      expect(entry.transliteration, contains('lôhîym'));
      expect(entry.origin, contains('{H433}'));
      expect(entry.kjvUsage, contains('God'));
      expect(entry.partOfSpeech, 'n-m');
    });

    test('G2316 reads as one definition, origin first', () {
      final entry = lexicon.lookup(const StrongsId(false, 2316))!;
      // Strong's Greek starts the meaning in the derivation.
      expect(
        entry.fullDefinition,
        startsWith('of uncertain affinity; a deity'),
      );
      expect(entry.fullDefinition, contains('magistrate'));
    });

    test('there is no entry for a number Strong left unused', () {
      expect(lexicon.lookup(const StrongsId(false, 3250)), isNull);
    });
  });

  group('in-memory concordance', () {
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

    test('finds a number written either way, not a longer one', () {
      final hits = searchStrongsInMemory(books, const StrongsId(true, 430));
      expect(hits.map((h) => '${h.hit.chapter}:${h.hit.verse}'), [
        '1:1',
        '2:4',
      ]);
      expect(hits.first.words, ['God']);
    });

    test('stops at the limit', () {
      expect(
        searchStrongsInMemory(books, const StrongsId(true, 430), limit: 1),
        hasLength(1),
      );
    });
  });
}
