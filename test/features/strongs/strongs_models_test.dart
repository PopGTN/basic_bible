// Strong's numbers as Bible files write them, and the bundled dictionary.
// Partly ported from Atrion's fork (Atrion/basic_bible, 503abe3).

import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart' show GZipDecoder;

import 'package:basic_bible/src/features/strongs/data/strongs_lexicon.dart';
import 'package:basic_bible/src/features/strongs/models/strongs_models.dart';
import 'package:basic_bible/src/features/strongs/presentation/strongs_tooltip.dart';
import 'package:basic_bible/src/models/bible_models.dart';
import 'package:flutter_test/flutter_test.dart';

MemoryStrongsLexicon _bundled() => MemoryStrongsLexicon.fromGzipBytes(
  File(kStrongsLexiconAsset).readAsBytesSync(),
  senses: File(kStepBibleLexiconAsset).readAsBytesSync(),
);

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

    test('has every Hebrew and Greek entry', () async {
      for (var n = 1; n <= 8674; n++) {
        expect(
          await lexicon.lookup(StrongsId(true, n)),
          isNotNull,
          reason: 'H$n',
        );
      }
      var greek = 0;
      for (var n = 1; n <= 5624; n++) {
        if (await lexicon.lookup(StrongsId(false, n)) != null) greek++;
      }
      // Strong's numbering leaves gaps (2717, 3203-3302).
      expect(greek, 5523);
      expect(lexicon.length, 8674 + 5523);
    });

    test('H430 is Elohim', () async {
      final entry = (await lexicon.lookup(const StrongsId(true, 430)))!;
      expect(entry.word, isNotEmpty);
      expect(entry.transliteration, contains('lôhîym'));
      expect(entry.origin, contains('{H433}'));
      expect(entry.kjvUsage, contains('God'));
      expect(entry.partOfSpeech, 'n-m');
    });

    test('G2316 reads as one definition, origin first', () async {
      final entry = (await lexicon.lookup(const StrongsId(false, 2316)))!;
      // Strong's Greek starts the meaning in the derivation.
      expect(
        entry.fullDefinition,
        startsWith('of uncertain affinity; a deity'),
      );
      expect(entry.fullDefinition, contains('magistrate'));
    });

    test('there is no entry for a number Strong left unused', () async {
      expect(await lexicon.lookup(const StrongsId(false, 3250)), isNull);
    });
  });

  group('bundled STEPBible senses', () {
    final lexicon = _bundled();

    test('H7225 has a gloss for each sense, and no Hebrew meaning', () async {
      final entry = (await lexicon.lookup(const StrongsId(true, 7225)))!;
      expect(entry.senses.map((s) => s.gloss), [
        'first: beginning',
        'first: best',
      ]);
      expect(entry.glossSummary, 'first: beginning · first: best');
    });

    test('G26 has Abbott-Smith\'s meaning with its bold kept', () async {
      final entry = (await lexicon.lookup(const StrongsId(false, 26)))!;
      expect(entry.senses.single.gloss, 'love');
      final meaning = entry.senses.single.meaning!;
      // The headword in bold, then the meaning.
      expect(meaning, startsWith('<b>'));
      expect(meaning, contains('<b>love, goodwill, esteem</b>'));
      expect(meaning, contains('Jhn 13:35'));
      expect(meaning, isNot(contains('<ref')));
      expect(meaning, isNot(contains('(AS)')));
    });

    test('meanings keep only bold and italic markup, balanced', () async {
      for (var n = 1; n <= 5624; n++) {
        final entry = await lexicon.lookup(StrongsId(false, n));
        for (final sense in entry?.senses ?? const <StrongsSense>[]) {
          final meaning = sense.meaning;
          if (meaning == null) continue;
          expect(
            RegExp(r'<(?!/?[bi]>)[^>]*>').hasMatch(meaning),
            isFalse,
            reason: 'G$n',
          );
          for (final tag in ['b', 'i']) {
            expect(
              '<$tag>'.allMatches(meaning).length,
              '</$tag>'.allMatches(meaning).length,
              reason: 'G$n <$tag>',
            );
          }
        }
      }
    });

    test(
      'no Hebrew meanings are bundled (Online Bible\'s Abridged BDB)',
      () async {
        var withGloss = 0;
        for (var n = 1; n <= 8674; n++) {
          final senses = (await lexicon.lookup(StrongsId(true, n)))!.senses;
          if (senses.isNotEmpty) withGloss++;
          for (final sense in senses) {
            expect(sense.meaning, isNull, reason: 'H$n');
          }
        }
        expect(withGloss, greaterThan(8600));
      },
    );

    test('every key is a Strong\'s number, every value a sense list', () {
      final json =
          jsonDecode(
                utf8.decode(
                  const GZipDecoder().decodeBytes(
                    File(kStepBibleLexiconAsset).readAsBytesSync(),
                  ),
                ),
              )
              as Map<String, dynamic>;
      expect(json.length, greaterThan(14000));
      for (final MapEntry(:key, :value) in json.entries) {
        final id = StrongsId.tryParse(key);
        expect(id?.key, key, reason: key);
        expect(value, isA<List<dynamic>>(), reason: key);
        for (final sense in value as List<dynamic>) {
          expect(StrongsSense.fromJson(sense), isNotNull, reason: key);
        }
      }
    });
  });

  group('StrongsSense', () {
    test('reads [gloss] and [gloss, meaning]', () {
      expect(
        StrongsSense.fromJson(['love']),
        const StrongsSense(gloss: 'love'),
      );
      expect(
        StrongsSense.fromJson(['love', ' <b>ἀγάπη</b> ']),
        const StrongsSense(gloss: 'love', meaning: '<b>ἀγάπη</b>'),
      );
      expect(
        StrongsSense.fromJson(['love', '']),
        const StrongsSense(gloss: 'love'),
      );
    });

    test('ignores anything else', () {
      expect(StrongsSense.fromJson(null), isNull);
      expect(StrongsSense.fromJson('love'), isNull);
      expect(StrongsSense.fromJson(const []), isNull);
      expect(StrongsSense.fromJson(['  ']), isNull);
      expect(StrongsSense.fromJson([1, 'x']), isNull);
    });

    test('the gloss summary lists each gloss once', () {
      const entry = StrongsEntry(
        id: StrongsId(false, 2264),
        word: 'Ἡρώδης',
        transliteration: 'Hērōdēs',
        pronunciation: '',
        senses: [
          StrongsSense(gloss: 'Herod'),
          StrongsSense(gloss: 'Herod'),
        ],
      );
      expect(entry.glossSummary, 'Herod');
      expect(
        const StrongsEntry(
          id: StrongsId(false, 1),
          word: 'Α',
          transliteration: 'A',
          pronunciation: '',
        ).glossSummary,
        isNull,
      );
    });
  });

  group('references', () {
    StrongsEntry entry(String transliteration, List<String> glosses) =>
        StrongsEntry(
          id: const StrongsId(true, 7218),
          word: 'רֹאשׁ',
          transliteration: transliteration,
          pronunciation: '',
          senses: [for (final g in glosses) StrongsSense(gloss: g)],
        );
    const id = StrongsId(true, 7218);

    test('name the word: number, transliteration, gloss', () {
      expect(
        strongsReferenceLabel(id, entry('rôʼsh', ['head', 'head: top'])),
        'H7218 rôʼsh “head”',
      );
    });

    test('use the gloss before its sense', () {
      expect(
        strongsReferenceLabel(
          const StrongsId(false, 4160),
          entry('poiéō', ['to do/make: do', 'to do/make: make']),
        ),
        'G4160 poiéō “to do/make”',
      );
    });

    test('fall back to what is known', () {
      expect(strongsReferenceLabel(id, entry('rôʼsh', [])), 'H7218 rôʼsh');
      expect(strongsReferenceLabel(id, null), 'H7218');
    });

    test('the bundled data names H7218 as in the sheet', () async {
      final lexicon = _bundled();
      expect(
        strongsReferenceLabel(id, await lexicon.lookup(id)),
        'H7218 rôʼsh “head”',
      );
    });
  });

  group('strongsMarkupRuns', () {
    test('splits bold and italic runs', () {
      expect(strongsMarkupRuns('<b>ἀγάπη</b>, -ης <i>LAE</i> love'), const [
        StrongsStyledRun('ἀγάπη', bold: true),
        StrongsStyledRun(', -ης '),
        StrongsStyledRun('LAE', italic: true),
        StrongsStyledRun(' love'),
      ]);
    });

    test('nests, and a missing closing tag runs to the end', () {
      expect(strongsMarkupRuns('<b>a <i>b</i></b> c <i>d'), const [
        StrongsStyledRun('a ', bold: true),
        StrongsStyledRun('b', bold: true, italic: true),
        StrongsStyledRun(' c '),
        StrongsStyledRun('d', italic: true),
      ]);
    });

    test('other angle brackets are text', () {
      expect(strongsMarkupRuns('a < b > c'), const [
        StrongsStyledRun('a < b > c'),
      ]);
      expect(strongsMarkupPlainText('<b>x</b> < y'), 'x < y');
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
