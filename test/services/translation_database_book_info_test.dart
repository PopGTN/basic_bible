import 'package:basic_bible/src/models/bible_models.dart';
import 'package:basic_bible/src/services/translation_database.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late TranslationDatabase db;
  setUp(() async {
    db = TranslationDatabase(NativeDatabase.memory());
    await db.insertBible([
      const BibleBook(
        id: 'JHN',
        name: 'The Gospel According to John',
        shortName: 'John',
        bookNumber: 43,
        chapters: [
          BibleChapter(
            number: 3,
            verses: [BibleVerse(number: 16, text: 'For God so loved')],
          ),
        ],
      ),
    ]);
  });
  tearDown(() => db.close());

  test('getBookInfo reads one book without its chapters', () async {
    final book = await db.getBookInfo('jhn');
    expect(book, isNotNull);
    expect(book!.id, 'JHN');
    expect(book.shortName, 'John');
    expect(book.name, 'The Gospel According to John');
    expect(book.chapters, isEmpty);
  });

  test('getBookInfo is null for a book the translation lacks', () async {
    expect(await db.getBookInfo('GEN'), isNull);
  });
}
