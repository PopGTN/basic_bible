// The Strong's dictionary as the app reads it: the bundled files copied into
// a SQLite database once, then read one entry at a time.

import 'dart:io';
import 'dart:typed_data';

import 'package:basic_bible/src/features/strongs/data/strongs_lexicon.dart';
import 'package:basic_bible/src/features/strongs/models/strongs_models.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

/// Serves assets straight from the repository.
class _FileBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(File(key).readAsBytesSync());
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late File dbFile;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('strongs_db_');
    dbFile = File('${tempDir.path}/strongs.sqlite');
  });

  tearDown(() => tempDir.deleteSync(recursive: true));

  Future<StrongsDatabaseLexicon> open() => StrongsDatabaseLexicon.open(
    bundle: _FileBundle(),
    executor: NativeDatabase(dbFile),
  );

  void changeH1InDatabase() {
    final db = sqlite3.open(dbFile.path);
    db.execute(
      "UPDATE strongs_entries SET entry = '{\"w\":\"changed\"}' WHERE id = 'H1'",
    );
    db.dispose();
  }

  test('reads every entry exactly as the bundled files hold it', () async {
    final memory = MemoryStrongsLexicon.fromGzipBytes(
      File(kStrongsLexiconAsset).readAsBytesSync(),
      senses: File(kStepBibleLexiconAsset).readAsBytesSync(),
    );
    final lexicon = await open();
    addTearDown(lexicon.close);

    expect(await lexicon.count(), memory.length);
    for (final isHebrew in [true, false]) {
      for (var n = 1; n <= (isHebrew ? 8674 : 5624); n++) {
        final id = StrongsId(isHebrew, n);
        expect(
          await lexicon.lookup(id),
          await memory.lookup(id),
          reason: id.key,
        );
      }
    }
    // A number Strong left unused.
    expect(await lexicon.lookup(const StrongsId(false, 3250)), isNull);
  });

  test('imports once, and again only when the bundled files change', () async {
    var lexicon = await open();
    final h1 = await lexicon.lookup(const StrongsId(true, 1));
    await lexicon.close();

    // Same files: the database is used as it is, so a change made to it
    // stays.
    changeH1InDatabase();
    lexicon = await open();
    expect((await lexicon.lookup(const StrongsId(true, 1)))!.word, 'changed');
    await lexicon.close();

    // Different files (here, a different recorded version): imported again.
    final db = sqlite3.open(dbFile.path);
    db.execute("UPDATE strongs_meta SET value = 'older'");
    db.dispose();
    lexicon = await open();
    expect(await lexicon.lookup(const StrongsId(true, 1)), h1);
    await lexicon.close();
  });

  test('the version follows the files\' contents', () {
    final strongs = File(kStrongsLexiconAsset).readAsBytesSync();
    final senses = File(kStepBibleLexiconAsset).readAsBytesSync();
    final version = strongsAssetsVersion(strongs, senses);
    expect(strongsAssetsVersion(strongs, senses), version);
    expect(
      strongsAssetsVersion(senses, strongs),
      isNot(version),
      reason: 'swapped files',
    );
    final edited = Uint8List.fromList(strongs)..[strongs.length - 6] ^= 1;
    expect(strongsAssetsVersion(edited, senses), isNot(version));
  });
}
