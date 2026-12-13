// A translation installed in its SQLite database is kept in memory as a shell
// (books and chapters, no verses); the reader reads its chapters from the
// database. Holding every verse after an import or a download kept the whole
// Bible in memory for the rest of the run.

import 'dart:io';

import 'package:basic_bible/src/features/library/data/app_bible_repository.dart';
import 'package:basic_bible/src/features/library/data/bible_import_service.dart';
import 'package:basic_bible/src/features/library/data/remote_translation_catalog_service.dart';
import 'package:basic_bible/src/models/bible_models.dart';
import 'package:basic_bible/src/services/app_database.dart';
import 'package:basic_bible/src/services/translation_database_manager.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

BibleBook _book(String id, int bookNumber, int chapters) => BibleBook(
  id: id,
  name: id,
  shortName: id,
  bookNumber: bookNumber,
  chapters: [
    for (var c = 1; c <= chapters; c++)
      BibleChapter(
        number: c,
        verses: [
          for (var v = 1; v <= 3; v++)
            BibleVerse(number: v, text: '$id $c:$v text'),
        ],
      ),
  ],
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late AppDatabase appDb;
  late TranslationDatabaseManager dbManager;
  late AppBibleRepository repository;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('installed_memory_');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => tempDir.path,
        );
    appDb = AppDatabase(NativeDatabase.memory());
    dbManager = TranslationDatabaseManager();
    repository = AppBibleRepository(
      appDb,
      dbManager,
      RemoteTranslationCatalogService(),
    );
  });

  tearDown(() async {
    await dbManager.closeAll();
    await appDb.close();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          null,
        );
    await tempDir.delete(recursive: true);
  });

  test('an imported translation is remembered without its verses, and its '
      'chapters are read from the database', () async {
    final source = File('${tempDir.path}/mine.xml')
      ..writeAsStringSync('<usfx></usfx>');
    final translation = await repository.importPreparedBible(
      BibleImportRequest(
        filePath: source.path,
        format: BibleFormat.usfx,
        importedBooks: [_book('GEN', 1, 3), _book('EXO', 2, 2)],
        id: 'mine',
        name: 'My Bible',
        language: 'en',
        description: '',
      ),
    );

    final remembered = repository.peekLoadedTranslation(translation.id)!;
    expect(remembered.map((b) => b.id), ['GEN', 'EXO']);
    expect(remembered.first.chapters.map((c) => c.number), [1, 2, 3]);
    expect(
      remembered.expand((b) => b.chapters).every((c) => c.verses.isEmpty),
      isTrue,
      reason: 'the full text must not stay in memory',
    );
    expect(repository.getAllBooks(), remembered);

    final chapter = await repository.loadChapterVerses(
      translation.id,
      'EXO',
      2,
    );
    expect(chapter!.verses.map((v) => v.text), [
      'EXO 2:1 text',
      'EXO 2:2 text',
      'EXO 2:3 text',
    ]);
  });

  test('loading an installed translation again keeps only the shell', () async {
    final source = File('${tempDir.path}/mine.xml')
      ..writeAsStringSync('<usfx></usfx>');
    await repository.importPreparedBible(
      BibleImportRequest(
        filePath: source.path,
        format: BibleFormat.usfx,
        importedBooks: [_book('GEN', 1, 2)],
        id: 'mine',
        name: 'My Bible',
        language: 'en',
        description: '',
      ),
    );

    // A fresh repository (as after a restart) reads the installed database.
    final restarted = AppBibleRepository(
      appDb,
      dbManager,
      RemoteTranslationCatalogService(),
    );
    final books = await restarted.loadBibleForReading('mine');
    expect(books.single.chapters, hasLength(2));
    expect(books.single.chapters.every((c) => c.verses.isEmpty), isTrue);
    expect(
      (await restarted.loadChapterVerses('mine', 'GEN', 1))!.verses,
      hasLength(3),
    );
  });
}
