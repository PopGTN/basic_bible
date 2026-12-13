// "Find all verses" for a Strong's number, read from a translation's
// database. Translations write numbers padded (KJV: H0430) or not (BBE:
// H430), under `strongs` (USFX) or `strong` (USFM).

import 'package:basic_bible/src/features/strongs/models/strongs_models.dart';
import 'package:basic_bible/src/models/bible_models.dart';
import 'package:basic_bible/src/services/translation_database.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

BibleVerse _verse(int number, List<(String, String?)> words, {String? key}) =>
    BibleVerse(
      number: number,
      text: words.map((w) => w.$1).join(' '),
      spans: [
        for (final (text, strongs) in words)
          BibleVerseSpan(
            text: text,
            kind: strongs == null
                ? BibleVerseSpanKind.normal
                : BibleVerseSpanKind.word,
            metadata: {if (strongs != null) key ?? 'strongs': strongs},
          ),
      ],
    );

void main() {
  late TranslationDatabase db;

  setUp(() async {
    db = TranslationDatabase(NativeDatabase.memory());
    await db.insertBible([
      BibleBook(
        id: 'GEN',
        name: 'Genesis',
        shortName: 'Gen',
        bookNumber: 1,
        chapters: [
          BibleChapter(
            number: 1,
            verses: [
              _verse(1, [
                ('In the', null),
                ('beginning', 'H7225'),
                ('God', 'H0430'),
              ]),
              // H4300 contains "H430": must not count.
              _verse(2, [('strong', 'H4300')]),
              // Unpadded, several numbers on one word, USFM key.
              _verse(3, [('God said', 'H430 H559')], key: 'strong'),
              _verse(4, [('light', 'H216')]),
            ],
          ),
        ],
      ),
      BibleBook(
        id: 'PSA',
        name: 'Psalms',
        shortName: 'Ps',
        bookNumber: 19,
        chapters: [
          BibleChapter(
            number: 1,
            verses: [
              _verse(1, [('Blessed', 'H835'), ('God', 'H0430')]),
            ],
          ),
        ],
      ),
    ]);
  });
  tearDown(() => db.close());

  test('finds the number in every form, in Bible order', () async {
    final hits = await db.searchStrongs(const StrongsId(true, 430));
    expect(hits.map((h) => '${h.hit.bookId} ${h.hit.chapter}:${h.hit.verse}'), [
      'GEN 1:1',
      'GEN 1:3',
      'PSA 1:1',
    ]);
    expect(hits.first.words, ['God']);
    expect(hits[1].words, ['God said']);
    expect(hits.first.hit.text, 'In the beginning God');
  });

  test('stops at the limit', () async {
    final hits = await db.searchStrongs(const StrongsId(true, 430), limit: 2);
    expect(hits, hasLength(2));
  });

  test('is empty for a number no verse uses', () async {
    expect(await db.searchStrongs(const StrongsId(false, 25)), isEmpty);
  });
}
