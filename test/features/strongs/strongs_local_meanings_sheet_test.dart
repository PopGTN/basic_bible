// The Strong's sheet in the reader's language: Spanish shows the UBS
// dictionary's meanings (glosses over a short definition) and credits UBS;
// German shows STEPBible's glosses machine-translated, and says so; while a
// language's file downloads, the English meanings show with a note.

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart' show GZipEncoder;
import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/strongs/application/view_models/strongs_view_models.dart';
import 'package:basic_bible/src/features/strongs/data/strongs_lexicon.dart';
import 'package:basic_bible/src/features/strongs/data/strongs_meanings.dart';
import 'package:basic_bible/src/features/strongs/models/strongs_models.dart';
import 'package:basic_bible/src/features/strongs/presentation/strongs_sheet.dart';
import 'package:crypto/crypto.dart' show sha256;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Uint8List _gzipJson(Object json) => Uint8List.fromList(
  GZipEncoder().encodeBytes(utf8.encode(jsonEncode(json))),
);

final _spanish = _gzipJson({
  'source': 'ubs',
  'senses': {
    'H7225': [
      ['primer, primero', 'estado en el que una entidad es la primera'],
      ['principio', 'punto en el tiempo en donde un evento empieza'],
    ],
  },
});

final _german = _gzipJson({
  'source': 'stepbible-glosses',
  'glosses': {
    'first: beginning': 'erster: Anfang',
    'first: best': 'erster: das Beste',
  },
});

StrongsMeaningsFile _file(
  String language,
  StrongsMeaningsKind kind,
  Uint8List bytes,
) => StrongsMeaningsFile(
  language: language,
  kind: kind,
  size: bytes.length,
  sha256: sha256.convert(bytes).toString(),
);

/// Hands out [bytes] when [response] completes. (The real downloader's
/// HTTP path is covered in strongs_meanings_test, outside the widget
/// tester's fake clock, which its stream timeouts never finish under.)
class _FakeDownloader extends StrongsMeaningsDownloader {
  _FakeDownloader([Future<Uint8List>? response]) : _response = response;

  final Future<Uint8List>? _response;

  @override
  Future<Uint8List> download(StrongsMeaningsFile file) =>
      _response ?? (throw StateError('no download expected'));
}

MemoryStrongsLexicon _lexicon() => MemoryStrongsLexicon(
  {
    'H7225': {
      'w': 'רֵאשִׁית',
      't': 'rêʼshîyth',
      'x': 'the first, in place, time, order or rank',
    },
  },
  senses: {
    'H7225': [
      ['first: beginning'],
      ['first: best'],
    ],
  },
);

Future<void> _pumpSheet(
  WidgetTester tester, {
  required String language,
  required StrongsMeaningsFile? file,
  required StrongsLexicon lexicon,
  Future<Uint8List>? download,
  bool settle = true,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        strongsLexiconProvider.overrideWith((ref) async => lexicon),
        strongsLanguageProvider.overrideWithValue(language),
        strongsMeaningsFileProvider.overrideWith((ref, _) => file),
        strongsMeaningsDownloaderProvider.overrideWithValue(
          _FakeDownloader(download),
        ),
      ],
      child: MaterialApp(
        locale: Locale(language),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(
          body: StrongsEntrySheet(id: StrongsId(true, 7225)),
        ),
      ),
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    // A download in progress keeps a spinner turning, and settling would
    // run fake time past the download's timeout: a few frames instead.
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }
}

Finder _rich(String text) => find.text(text, findRichText: true);

void main() {
  testWidgets('Spanish: UBS meanings, credited to UBS', (tester) async {
    final file = _file('es', StrongsMeaningsKind.ubs, _spanish);
    final lexicon = _lexicon();
    await lexicon.importMeanings('es', file.version, _spanish);
    await _pumpSheet(tester, language: 'es', file: file, lexicon: lexicon);

    expect(_rich('Significado  ·  UBS'), findsOneWidget);
    expect(find.text('primer, primero'), findsOneWidget);
    expect(
      find.text('punto en el tiempo en donde un evento empieza'),
      findsOneWidget,
    );
    expect(find.textContaining('first: beginning'), findsNothing);
    expect(find.text('Traducido automáticamente del inglés'), findsNothing);

    // One credit line naming the sources; the sources sheet credits UBS.
    await tester.ensureVisible(find.text('Strong · UBS · STEPBible'));
    await tester.tap(find.text('Strong · UBS · STEPBible'));
    await tester.pumpAndSettle();
    final ubsLabel = find.text('Significados: Sociedades Bíblicas Unidas');
    await tester.scrollUntilVisible(
      ubsLabel,
      200,
      scrollable: find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(Scrollable),
      ),
    );
    expect(ubsLabel, findsOneWidget);
    expect(find.text('CC BY-SA 4.0'), findsOneWidget);
    expect(
      find.textContaining('© United Bible Societies, 2023'),
      findsOneWidget,
    );
  });

  testWidgets('German: translated glosses, marked as machine-translated', (
    tester,
  ) async {
    final file = _file('de', StrongsMeaningsKind.translatedGlosses, _german);
    final lexicon = _lexicon();
    await lexicon.importMeanings('de', file.version, _german);
    await _pumpSheet(tester, language: 'de', file: file, lexicon: lexicon);

    expect(_rich('Bedeutung  ·  STEPBible'), findsOneWidget);
    expect(
      find.text('Maschinell aus dem Englischen übersetzt'),
      findsOneWidget,
    );
    expect(find.text('•  erster: Anfang'), findsOneWidget);
    expect(find.text('•  erster: das Beste'), findsOneWidget);

    // No UBS credit in German.
    await tester.ensureVisible(find.text('Strong · STEPBible'));
    await tester.tap(find.text('Strong · STEPBible'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Vereinigte Bibelgesellschaften'), findsNothing);
    expect(find.text('CC BY-SA 4.0'), findsNothing);
  });

  testWidgets('English meanings while the language downloads, then the '
      'language\'s', (tester) async {
    final file = _file('es', StrongsMeaningsKind.ubs, _spanish);
    final response = Completer<Uint8List>();
    await _pumpSheet(
      tester,
      language: 'es',
      file: file,
      lexicon: _lexicon(),
      download: response.future,
      settle: false,
    );

    expect(
      find.text('Descargando los significados en español…'),
      findsOneWidget,
    );
    expect(find.text('•  first: beginning'), findsOneWidget);
    expect(_rich('Significado  ·  STEPBible'), findsOneWidget);

    response.complete(_spanish);
    await tester.pumpAndSettle();

    expect(find.text('Descargando los significados en español…'), findsNothing);
    expect(_rich('Significado  ·  UBS'), findsOneWidget);
    expect(find.text('principio'), findsOneWidget);
  });

  testWidgets('a word with many UBS meanings starts with the first few', (
    tester,
  ) async {
    final many = _gzipJson({
      'source': 'ubs',
      'senses': {
        'H7225': [
          for (var i = 1; i <= 7; i++) ['sentido $i', 'definición $i'],
        ],
      },
    });
    final file = _file('es', StrongsMeaningsKind.ubs, many);
    final lexicon = _lexicon();
    await lexicon.importMeanings('es', file.version, many);
    await _pumpSheet(tester, language: 'es', file: file, lexicon: lexicon);

    expect(find.text('sentido 4'), findsOneWidget);
    expect(find.text('sentido 5'), findsNothing);
    await tester.ensureVisible(find.text('Mostrar más'));
    await tester.tap(find.text('Mostrar más'));
    await tester.pumpAndSettle();
    expect(find.text('sentido 7'), findsOneWidget);
  });
}
