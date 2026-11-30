import 'package:basic_bible/src/models/bible_models.dart';
import 'package:basic_bible/src/utils/book_name_shortener.dart';
import 'package:basic_bible/src/utils/reference_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(() => BookNameStyle.current = const BookNameStyle());

  group('shortenBookName', () {
    const cases = {
      // English (KJV long titles)
      'The Song of Solomon': 'Solomon',
      'Song of Solomon': 'Solomon',
      'The Book of Job': 'Job',
      'The First Book of Moses, called Genesis': 'Genesis',
      'The First Book of the Kings': '1 Kings',
      'The First Book of Samuel otherwise called the First Book of the Kings':
          '1 Samuel',
      'The Book of Psalms': 'Psalms',
      'The Proverbs': 'Proverbs',
      'Ecclesiastes; or, the Preacher': 'Ecclesiastes',
      'The Book of the Prophet Isaiah': 'Isaiah',
      'The Lamentations of Jeremiah': 'Lamentations',
      'The Gospel According to St. Matthew': 'Matthew',
      'The Acts of the Apostles': 'Acts',
      'The Epistle of Paul the Apostle to the Romans': 'Romans',
      'The First Epistle of Paul the Apostle to the Corinthians':
          '1 Corinthians',
      'The General Epistle of James': 'James',
      'The First Epistle General of Peter': '1 Peter',
      'The Third Epistle of John': '3 John',
      'The Revelation of St. John the Divine': 'Revelation',
      // Already short: unchanged
      'Genesis': 'Genesis',
      '1 Corinthians': '1 Corinthians',
      'Song of Songs': 'Song of Songs',
      'Ruth': 'Ruth',
      // French
      'Évangile selon Matthieu': 'Matthieu',
      'Première épître aux Corinthiens': '1 Corinthiens',
      'Le livre de la Genèse': 'Genèse',
      // Spanish
      'El Santo Evangelio según San Mateo': 'Mateo',
      'Primera Epístola del apóstol San Pablo a los Corintios': '1 Corintios',
      // German
      'Das Evangelium nach Matthäus': 'Matthäus',
      'Das erste Buch Mose': '1 Mose',
      'Der Brief des Paulus an die Römer': 'Römer',
      'Das Hohelied': 'Hohelied',
    };
    cases.forEach((input, expected) {
      test('"$input" → "$expected"', () {
        expect(shortenBookName(input), expected);
      });
    });
  });

  // KJV sqlite: short name is the id, names live in TOC labels.
  const song = BibleBook(
    id: 'SNG',
    name: 'Song of Solomon',
    shortName: 'SNG',
    bookNumber: 22,
    tocLabels: [
      BibleTocLabel(text: 'The Song of Solomon', level: 1),
      BibleTocLabel(text: 'Song of Solomon', level: 2),
      BibleTocLabel(text: 'Sng', level: 3),
    ],
  );

  test('reference names are short and spelled as in the file', () {
    expect(shortBookName(song), 'Solomon');
    expect(shortBookNameForReference(const [song], 'SNG'), 'Solomon');
  });

  test('brackets only when the translation is in another language', () {
    const en = BookNameStyle(languageCode: 'en');
    const fr = BookNameStyle(languageCode: 'fr');
    expect(
      secondaryBookName(song, style: en, translationLanguage: 'en'),
      isNull,
    );
    expect(
      secondaryBookName(song, style: fr, translationLanguage: 'en'),
      isNotNull,
    );
    // App-language mode already shows the app-language name.
    const frApp = BookNameStyle(
      mode: BookNameMode.appLanguage,
      languageCode: 'fr',
    );
    expect(
      secondaryBookName(song, style: frApp, translationLanguage: 'en'),
      isNull,
    );
  });
}
