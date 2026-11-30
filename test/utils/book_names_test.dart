import 'package:basic_bible/src/models/bible_models.dart';
import 'package:basic_bible/src/utils/reference_utils.dart';
import 'package:flutter_test/flutter_test.dart';

BibleBook _book(String id, String name, {List<BibleTocLabel> toc = const []}) =>
    BibleBook(id: id, name: name, shortName: id, bookNumber: 1, tocLabels: toc);

void main() {
  tearDown(() => BookNameStyle.current = const BookNameStyle());

  // The parser names every book from an English table, so a French file's
  // real names only exist in its table-of-contents labels (#99).
  final genese = _book(
    'GEN',
    'Genesis',
    toc: const [
      BibleTocLabel(text: 'Le livre de la Genèse', level: 1),
      BibleTocLabel(text: 'Genèse', level: 2),
      BibleTocLabel(text: 'Gen', level: 3),
    ],
  );

  test('a translation shows the names written in its own file', () {
    expect(preferredBookName(genese), 'Genèse');
  });

  test('an English file without labels keeps the parser name', () {
    expect(preferredBookName(_book('EXO', 'Exodus')), 'Exodus');
  });

  test('abbreviation labels are not used as the name', () {
    final book = _book(
      'EXO',
      'Exodus',
      toc: const [BibleTocLabel(text: 'Exo', level: 3)],
    );
    expect(preferredBookName(book), 'Exodus');
  });

  test('app language mode uses the standard name in that language', () {
    const style = BookNameStyle(
      mode: BookNameMode.appLanguage,
      languageCode: 'de',
    );
    expect(preferredBookName(genese, style: style), '1. Mose');
    expect(secondaryBookName(genese, style: style), isNull);
  });

  test('both mode adds the app-language name when it differs', () {
    const style = BookNameStyle(mode: BookNameMode.both, languageCode: 'en');
    expect(preferredBookName(genese, style: style), 'Genèse');
    expect(secondaryBookName(genese, style: style), 'Genesis');
    // Nothing to add when both names are the same.
    expect(secondaryBookName(_book('EXO', 'Exodus'), style: style), isNull);
  });

  test('the default style adds nothing underneath', () {
    expect(secondaryBookName(genese), isNull);
  });

  test('references follow the current style', () {
    BookNameStyle.current = const BookNameStyle(
      mode: BookNameMode.appLanguage,
      languageCode: 'es',
    );
    expect(displayBookNameForReference([genese], 'GEN'), 'Génesis');
    expect(displayBookNameForReference(const [], 'JHN'), 'Juan');
  });

  test("the file's short name comes before its TOC labels", () {
    const book = BibleBook(
      id: 'GEN',
      name: 'Genesis',
      shortName: 'Genèse',
      bookNumber: 1,
      tocLabels: [BibleTocLabel(text: 'Le livre de la Genèse', level: 1)],
    );
    expect(preferredBookName(book), 'Genèse');
  });

  test('a short name that is only the book id is ignored', () {
    // Translations parsed before short names were kept store the id there.
    final book = _book(
      'GEN',
      'Genesis',
      toc: const [
        BibleTocLabel(text: 'The First Book of Moses', level: 1),
        BibleTocLabel(text: 'Genesis', level: 2),
      ],
    );
    expect(book.shortName, 'GEN');
    expect(preferredBookName(book), 'Genesis');
  });

  test('a heading an old OSIS parse stored as a TOC label is skipped', () {
    const book = BibleBook(
      id: 'GEN',
      name: 'Genesis',
      shortName: 'GEN',
      bookNumber: 1,
      tocLabels: [
        BibleTocLabel(text: 'Das erste Buch Mose', level: 1),
        BibleTocLabel(text: 'Einleitung', level: 2),
      ],
      introductionBlocks: [
        BibleDocumentBlock(
          kind: BibleDocumentBlockKind.heading,
          text: 'Einleitung',
          metadata: {'sourceTag': 'title'},
        ),
      ],
    );
    expect(preferredBookName(book), 'Das erste Buch Mose');
  });

  test("a USFX header matching the short name doesn't hide it", () {
    // USFX stores <h>Genesis</h> as an intro block too (no sourceTag).
    const book = BibleBook(
      id: 'GEN',
      name: 'Genesis',
      shortName: 'GEN',
      bookNumber: 1,
      tocLabels: [
        BibleTocLabel(text: 'The First Book of Moses', level: 1),
        BibleTocLabel(text: 'Genesis', level: 2),
      ],
      introductionBlocks: [
        BibleDocumentBlock(
          kind: BibleDocumentBlockKind.heading,
          text: 'Genesis',
        ),
      ],
    );
    expect(preferredBookName(book), 'Genesis');
  });

  // KJV (sqlite): short name stored as the id, real names only in TOC labels.
  final kjvJob = _book(
    'JOB',
    'Job',
    toc: const [
      BibleTocLabel(text: 'The Book of Job', level: 1),
      BibleTocLabel(text: 'Job', level: 2),
      BibleTocLabel(text: 'Job', level: 3),
    ],
  );
  final kjvSong = _book(
    'SNG',
    'Song of Solomon',
    toc: const [
      BibleTocLabel(text: 'The Song of Solomon', level: 1),
      BibleTocLabel(text: 'Song of Solomon', level: 2),
      BibleTocLabel(text: 'Sng', level: 3),
    ],
  );

  test('a real name that matches the book id is not a placeholder', () {
    expect(preferredBookName(kjvJob), 'Job');
    expect(preferredBookName(kjvSong), 'Song of Solomon');
  });

  test('English app-language names call SNG "Song of Solomon" ("Solomon" short)', () {
    const style = BookNameStyle(
      mode: BookNameMode.appLanguage,
      languageCode: 'en',
    );
    expect(preferredBookName(kjvSong, style: style), 'Song of Solomon');
    expect(shortBookName(kjvSong, style: style), 'Solomon');
  });

  test('no bracketed name when the translation is in the app language', () {
    const style = BookNameStyle(mode: BookNameMode.both, languageCode: 'en');
    for (final lang in ['en', 'en-US', 'eng']) {
      expect(
        secondaryBookName(kjvSong, style: style, translationLanguage: lang),
        isNull,
      );
    }
    expect(
      secondaryBookName(kjvJob, style: style, translationLanguage: 'en'),
      isNull,
    );
    const fr = BookNameStyle(mode: BookNameMode.both, languageCode: 'fr');
    expect(
      secondaryBookName(kjvSong, style: fr, translationLanguage: 'en'),
      isNotNull,
    );
  });
}
