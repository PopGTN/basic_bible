import 'package:basic_bible/src/features/library/data/bible_parser_worker.dart';
import 'package:basic_bible/src/features/reader/presentation/reference_picker/chapter_reference_text.dart';
import 'package:basic_bible/src/utils/reference_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('a long book name is cut short, never the chapter number', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(
          child: SizedBox(
            width: 160,
            child: ChapterReferenceText(
              bookName: 'The First Book of Moses, Commonly Called Genesis',
              chapterNumber: 3,
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull); // no overflow
    expect(find.text(' 3'), findsOneWidget);
    final chapter = tester.getRect(find.text(' 3'));
    expect(
      chapter.right,
      lessThanOrEqualTo(tester.getRect(find.byType(SizedBox)).right),
    );
  });

  testWidgets('a front-matter page shows only its name', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ChapterReferenceText(
          bookName: 'Preface',
          chapterNumber: kFrontMatterChapter,
        ),
      ),
    );
    expect(find.text('Preface'), findsOneWidget);
    expect(find.byType(Row), findsNothing);
  });

  test("parsing keeps the file's short book name", () async {
    final books = await parseBibleContentToBooks(
      '''<?xml version="1.0" encoding="utf-8"?>
<usfx>
<book id="GEN"><h>Genèse</h><toc level="1">Le livre de la Genèse</toc><toc level="2">Genèse</toc>
<c id="1"/><p><v id="1"/>Au commencement.<ve/></p></book>
<book id="EXO"><c id="1"/><p><v id="1"/>Voici.<ve/></p></book>
</usfx>''',
    );
    expect(books.first.shortName, 'Genèse');
    expect(preferredBookName(books.first), 'Genèse');
    // No short name in the file: the id, as before.
    expect(books.last.shortName, 'EXO');
  });
}
