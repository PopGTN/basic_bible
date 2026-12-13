// Looking up a Strong's word from the reader, in both layouts:
// - long press (phones) or right-click (mouse) opens the word's sheet;
// - resting the mouse on it shows a short tooltip;
// - a plain tap still selects the verse;
// - the sheet lists the verse's other tagged words, to switch to in place;
// - "Find all verses" lists the verses with the number and moves the reader;
// - tagged words are styled by default (Highlight Strong's Words), including
//   tagged red-letter words, and the setting turns it off.

import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/annotations/application/view_models/annotation_data_view_models.dart';
import 'package:basic_bible/src/features/annotations/application/view_models/annotation_selection_view_models.dart';
import 'package:basic_bible/src/features/library/data/app_bible_repository.dart';
import 'package:basic_bible/src/features/library/data/remote_translation_catalog_service.dart';
import 'package:basic_bible/src/features/reader/application/view_models/bible_library_view_models.dart';
import 'package:basic_bible/src/features/reader/application/view_models/current_chapter_view_model.dart';
import 'package:basic_bible/src/features/reader/application/view_models/reader_preferences_view_models.dart';
import 'package:basic_bible/src/features/reader/application/view_models/reader_session_view_models.dart';
import 'package:basic_bible/src/features/reader/presentation/reader_view/bible_viewer_tab.dart';
import 'package:basic_bible/src/features/strongs/application/view_models/strongs_view_models.dart';
import 'package:basic_bible/src/features/strongs/data/strongs_lexicon.dart';
import 'package:basic_bible/src/features/strongs/models/strongs_models.dart';
import 'package:basic_bible/src/features/strongs/presentation/strongs_sheet.dart';
import 'package:basic_bible/src/features/strongs/presentation/strongs_sources_sheet.dart';
import 'package:basic_bible/src/models/bible_models.dart';
import 'package:basic_bible/src/services/app_database.dart';
import 'package:basic_bible/src/services/shared_preferences_provider.dart';
import 'package:basic_bible/src/services/translation_database_manager.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _lexicon = MemoryStrongsLexicon({
  'H7225': {
    'w': 'רֵאשִׁית',
    't': 'rêʼshîyth',
    'p': "ray-sheeth'",
    'm': 'n-f',
    'd': 'from the same as {H7218};',
    'x': 'the first, in place, time, order or rank',
    'k': 'beginning, chief(-est), first(-fruits, part, time), principal thing.',
  },
  'H430': {
    'w': 'אֱלֹהִים',
    't': 'ʼĕlôhîym',
    'd': 'plural of {H433};',
    'x': 'gods in the ordinary sense; but specifically of the supreme God',
    'k': 'angels, X exceeding, God (gods).',
  },
  'H433': {
    'w': 'אֱלוֹהַּ',
    't': 'ʼĕlôwahh',
    'x': 'a deity or the Deity',
    'k': 'God, god.',
  },
  'G25': {'w': 'ἀγαπάω', 't': 'agapáō', 'x': 'to love', 'k': '(be-)love(-ed).'},
}, senses: _senses);

// STEPBible's senses, as tool/strongs/build_stepbible_lexicon.py writes them.
final _senses = <String, dynamic>{
  'H7225': [
    ['first: beginning'],
    ['first: best'],
  ],
  'H433': [
    ['god'],
  ],
  'G25': [
    [
      'to love',
      '<b>ἀγαπάω</b>, -ῶ,\n<b>to love</b>, to feel and exhibit esteem and '
          'goodwill to a person, to prize and delight in a thing.\n'
          '${'1. <b>Of human affection</b>: to Christ, Jhn 8:42; to God, '
                  'Mat 22:37; with accusative of thing(s), Luk 11:43.\n' * 6}'
          '<i>SYN.</i>: φιλέω.',
    ],
  ],
};

BibleVerseSpan _span(
  String text, {
  String? strongs,
  BibleVerseSpanKind? kind,
  Map<String, String> extra = const {},
}) => BibleVerseSpan(
  text: text,
  kind:
      kind ??
      (strongs == null ? BibleVerseSpanKind.normal : BibleVerseSpanKind.word),
  metadata: {if (strongs != null) 'strongs': strongs, ...extra},
);

final _chapter = BibleChapter(
  number: 1,
  verses: [
    BibleVerse(
      number: 1,
      text: 'In the beginning God created the heaven',
      spans: [
        _span('In the'),
        _span('beginning', strongs: 'H7225'),
        _span('God', strongs: 'H0430'),
        // Tagged, but the test dictionary has no entry for it.
        _span('created', strongs: 'H1254'),
        _span('the heaven'),
      ],
    ),
    BibleVerse(
      number: 2,
      text: 'Jesus said, love one another',
      spans: [
        _span('Jesus said,'),
        _span(
          'love',
          strongs: 'G25',
          kind: BibleVerseSpanKind.wordsOfJesus,
          extra: const {'wordsOfJesus': 'true'},
        ),
        _span(
          'one another',
          kind: BibleVerseSpanKind.wordsOfJesus,
          extra: const {'wordsOfJesus': 'true'},
        ),
      ],
    ),
  ],
  blocks: const [
    BibleDocumentBlock(
      kind: BibleDocumentBlockKind.paragraph,
      text: '',
      metadata: {'beforeVerse': '1'},
    ),
  ],
);

final _concordanceHit = StrongsVerseHit(
  hit: const BibleSearchHit(
    bookId: 'GEN',
    chapter: 2,
    verse: 4,
    text: 'These are the generations ... in the beginning',
  ),
  words: const ['beginning'],
);

BibleBook _genesis() => BibleBook(
  id: 'GEN',
  name: 'Genesis',
  shortName: 'Gen',
  bookNumber: 1,
  chapters: [_chapter],
);

/// Inert storage for [_InMemoryRepository]: never reached, because the
/// whole book is already "loaded".
class _Unused {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _UnusedDatabase extends _Unused implements AppDatabase {}

class _UnusedManager extends _Unused implements TranslationDatabaseManager {}

class _UnusedCatalog extends _Unused
    implements RemoteTranslationCatalogService {}

/// Serves Genesis from memory, for continuous scrolling, which loads
/// chapters through the repository (as in verse_selection_rebuild_test).
class _InMemoryRepository extends AppBibleRepository {
  _InMemoryRepository()
    : super(_UnusedDatabase(), _UnusedManager(), _UnusedCatalog());

  final _loaded = [_genesis()];

  @override
  List<BibleBook>? peekLoadedTranslation(String translationId) => _loaded;
}

Future<ProviderContainer> _pumpReader(
  WidgetTester tester,
  ReaderLayoutMode mode, {
  Map<String, Object> prefs = const {},
  bool continuous = false,
}) async {
  SharedPreferences.setMockInitialValues({
    'bible_translation': 'kjv',
    'bible_book': 'GEN',
    'bible_chapter': 1,
    'reader_layout_mode': mode.name,
    'reader_continuous_scrolling': continuous,
    ...prefs,
  });
  final sharedPreferences = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(sharedPreferences),
        readableBibleBooksProvider.overrideWithValue(
          AsyncValue.data([_genesis()]),
        ),
        if (continuous)
          bibleRepositoryProvider.overrideWithValue(_InMemoryRepository()),
        currentChapterProvider.overrideWith((ref) async => _chapter),
        userAnnotationsProvider.overrideWith((ref) => Stream.value(const [])),
        availableTranslationsProvider.overrideWith((ref) async => const []),
        strongsLexiconProvider.overrideWith((ref) async => _lexicon),
        strongsConcordanceProvider.overrideWith(
          (ref, id) async =>
              id == const StrongsId(true, 7225) ? [_concordanceHit] : const [],
        ),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: BibleViewerTab(
            showBottomNav: () {},
            hideBottomNav: () {},
            showAppBar: () {},
            hideAppBar: () {},
            isSmallDevice: true,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return ProviderScope.containerOf(tester.element(find.byType(BibleViewerTab)));
}

/// The reader paragraph whose text contains [word].
RenderParagraph _paragraphWith(WidgetTester tester, String word) =>
    tester.renderObject<RenderParagraph>(
      find.byWidgetPredicate(
        (widget) =>
            widget is RichText &&
            widget.text.toPlainText().contains(word) &&
            // Only the reader's text, not a sheet's.
            find
                .ancestor(
                  of: find.byWidget(widget),
                  matching: find.byType(BibleViewerTab),
                )
                .evaluate()
                .isNotEmpty,
      ),
    );

/// The middle of [word] in the reader, in global coordinates.
Offset _centerOf(WidgetTester tester, String word) {
  final paragraph = _paragraphWith(tester, word);
  final start = paragraph.text.toPlainText().indexOf(word);
  final box = paragraph
      .getBoxesForSelection(
        TextSelection(baseOffset: start, extentOffset: start + word.length),
      )
      .first
      .toRect();
  return paragraph.localToGlobal(box.center);
}

/// The text span drawing [word] in the reader.
TextSpan _spanOf(WidgetTester tester, String word) {
  TextSpan? found;
  _paragraphWith(tester, word).text.visitChildren((span) {
    if (span is TextSpan && span.text?.trim() == word) {
      found = span;
      return false;
    }
    return true;
  });
  return found!;
}

void main() {
  for (final mode in ReaderLayoutMode.values) {
    group('${mode.name} mode', () {
      testWidgets('a long press on a tagged word opens its sheet', (
        tester,
      ) async {
        final container = await _pumpReader(tester, mode);

        await tester.longPressAt(_centerOf(tester, 'beginning'));
        await tester.pumpAndSettle();

        expect(find.byType(StrongsWordSheet), findsOneWidget);
        expect(find.textContaining('“beginning”'), findsOneWidget);
        expect(find.textContaining('Genesis 1:1'), findsOneWidget);
        expect(find.text('H7225 · Hebrew'), findsOneWidget);
        expect(find.text('רֵאשִׁית'), findsOneWidget);
        // STEPBible's glosses, one line per sense.
        expect(find.text('Meaning  ·  STEPBible'), findsOneWidget);
        expect(find.text('•  first: beginning'), findsOneWidget);
        expect(find.text('•  first: best'), findsOneWidget);
        expect(find.text("Strong's definition"), findsOneWidget);
        expect(find.text('Find all verses'), findsOneWidget);
        expect(
          container.read(selectedVersesProvider),
          isEmpty,
          reason: 'a long press looks the word up instead of selecting',
        );
      });

      testWidgets('a tap on a tagged word still selects the verse', (
        tester,
      ) async {
        final container = await _pumpReader(tester, mode);

        await tester.tapAt(_centerOf(tester, 'beginning'));
        await tester.pumpAndSettle();

        expect(find.byType(StrongsWordSheet), findsNothing);
        expect(container.read(selectedVersesProvider), [
          const BibleReference(bookId: 'GEN', chapter: 1, verse: 1),
        ]);
      });

      testWidgets('a right-click on a tagged word opens its sheet', (
        tester,
      ) async {
        final container = await _pumpReader(tester, mode);

        await tester.tapAt(
          _centerOf(tester, 'God'),
          buttons: kSecondaryMouseButton,
          kind: PointerDeviceKind.mouse,
        );
        await tester.pumpAndSettle();

        expect(find.byType(StrongsWordSheet), findsOneWidget);
        expect(find.text('H430 · Hebrew'), findsOneWidget);
        expect(container.read(selectedVersesProvider), isEmpty);
      });

      testWidgets('a long press on an untagged word does nothing', (
        tester,
      ) async {
        await _pumpReader(tester, mode);

        await tester.longPressAt(_centerOf(tester, 'heaven'));
        await tester.pumpAndSettle();

        expect(find.byType(StrongsWordSheet), findsNothing);
      });

      testWidgets('resting the mouse on a tagged word shows a tooltip', (
        tester,
      ) async {
        await _pumpReader(tester, mode);
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        addTearDown(mouse.removePointer);

        await mouse.moveTo(_centerOf(tester, 'beginning'));
        await tester.pump(const Duration(milliseconds: 100));
        expect(
          find.text('rêʼshîyth'),
          findsNothing,
          reason: 'passing over a word shows nothing',
        );

        await tester.pump(const Duration(milliseconds: 400));
        // One more frame: the dictionary finishes loading on first use.
        await tester.pump();
        expect(find.text('rêʼshîyth'), findsOneWidget);
        expect(find.text('first: beginning · first: best'), findsOneWidget);
        expect(find.text('Right-click for details'), findsOneWidget);
        expect(find.textContaining('KJV: beginning, chief'), findsOneWidget);

        // Straight to the next word: the tooltip follows at once (one more
        // frame: its entry is read from the dictionary).
        await mouse.moveTo(_centerOf(tester, 'God'));
        await tester.pump();
        await tester.pump();
        expect(find.text('ʼĕlôhîym'), findsOneWidget);
        expect(find.text('rêʼshîyth'), findsNothing);

        await mouse.moveTo(Offset.zero);
        await tester.pump(const Duration(milliseconds: 200));
        expect(find.text('ʼĕlôhîym'), findsNothing);
      });

      testWidgets('a tagged word without a dictionary entry says so', (
        tester,
      ) async {
        await _pumpReader(tester, mode);

        await tester.longPressAt(_centerOf(tester, 'created'));
        await tester.pumpAndSettle();

        expect(find.text('No dictionary entry for H1254.'), findsOneWidget);
      });

      testWidgets('tagged words are styled by default, red letters too', (
        tester,
      ) async {
        await _pumpReader(tester, mode);

        final beginning = _spanOf(tester, 'beginning').style!;
        expect(beginning.decoration, TextDecoration.underline);
        expect(beginning.fontWeight, FontWeight.w500);

        final love = _spanOf(tester, 'love').style!;
        expect(love.decoration, TextDecoration.underline);
        expect(love.color, Colors.red.shade700, reason: 'stays red');

        expect(_spanOf(tester, 'one another').style!.decoration, isNull);
        expect(_spanOf(tester, 'the heaven').style!.decoration, isNull);

        // Neighbouring tagged words are underlined separately: the space
        // between "beginning" and "God" is not part of either underline.
        final spaced = <TextSpan>[];
        _paragraphWith(tester, 'beginning').text.visitChildren((span) {
          if (span is TextSpan && span.text != null) spaced.add(span);
          return true;
        });
        final god = spaced.indexWhere((span) => span.text == 'God');
        expect(spaced[god - 1].text, ' ');
        expect(spaced[god - 1].style?.decoration, isNull);
      });

      testWidgets('Highlight Strong\'s Words off: plain text, lookup works', (
        tester,
      ) async {
        await _pumpReader(
          tester,
          mode,
          prefs: const {'reader_underline_word_metadata': false},
        );

        final beginning = _spanOf(tester, 'beginning').style!;
        expect(beginning.decoration, isNull);
        expect(beginning.fontWeight, FontWeight.normal);

        await tester.longPressAt(_centerOf(tester, 'beginning'));
        await tester.pumpAndSettle();
        expect(find.byType(StrongsWordSheet), findsOneWidget);
      });
    });
  }

  group('words in this verse', () {
    Finder chip(String label) => find.ancestor(
      of: find.textContaining(label, findRichText: true),
      matching: find.byType(ChoiceChip),
    );

    for (final mode in ReaderLayoutMode.values) {
      testWidgets('${mode.name}: switch to another word in place', (
        tester,
      ) async {
        await _pumpReader(tester, mode);

        await tester.longPressAt(_centerOf(tester, 'beginning'));
        await tester.pumpAndSettle();

        expect(find.text('Words in this verse'), findsOneWidget);
        expect(chip('beginning'), findsOneWidget);
        expect(chip('God'), findsOneWidget);
        expect(chip('created'), findsOneWidget);
        expect(tester.widget<ChoiceChip>(chip('beginning')).selected, isTrue);

        await tester.tap(chip('God'));
        await tester.pumpAndSettle();

        expect(find.byType(StrongsWordSheet), findsOneWidget);
        expect(find.textContaining('“God”'), findsOneWidget);
        expect(find.text('H430 · Hebrew'), findsOneWidget);
        expect(find.text('H7225 · Hebrew'), findsNothing);
        expect(tester.widget<ChoiceChip>(chip('God')).selected, isTrue);
        expect(tester.widget<ChoiceChip>(chip('beginning')).selected, isFalse);
      });
    }

    testWidgets('no list when the verse has one tagged word', (tester) async {
      await _pumpReader(tester, ReaderLayoutMode.verseList);

      await tester.longPressAt(_centerOf(tester, 'love'));
      await tester.pumpAndSettle();

      expect(find.text('G25 · Greek'), findsOneWidget);
      expect(find.text('Words in this verse'), findsNothing);
    });

    testWidgets('continuous scrolling finds the verse in a loaded chapter', (
      tester,
    ) async {
      await _pumpReader(tester, ReaderLayoutMode.verseList, continuous: true);

      await tester.longPressAt(_centerOf(tester, 'created'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Genesis 1:1'), findsOneWidget);
      expect(chip('beginning'), findsOneWidget);
      expect(tester.widget<ChoiceChip>(chip('created')).selected, isTrue);
    });
  });

  testWidgets('a long Greek meaning starts folded and opens in full', (
    tester,
  ) async {
    await _pumpReader(tester, ReaderLayoutMode.verseList);

    await tester.longPressAt(_centerOf(tester, 'love'));
    await tester.pumpAndSettle();

    expect(find.text('G25 · Greek'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(StrongsMeaningSection),
        matching: find.text('to love'),
      ),
      findsOneWidget,
    );
    final lexiconText = find.descendant(
      of: find.byType(StrongsLexiconText),
      matching: find.byType(Text),
    );
    Text meaning() => tester.widget<Text>(lexiconText.first);
    expect(meaning().maxLines, StrongsLexiconText.foldedLines);
    // Bold and italic come through from the lexicon text.
    final runs = meaning().textSpan!.toPlainText();
    expect(runs, startsWith('ἀγαπάω, -ῶ,\nto love, to feel'));
    expect(runs, isNot(contains('<b>')));

    await tester.ensureVisible(find.text('Show more'));
    await tester.tap(find.text('Show more'));
    await tester.pumpAndSettle();
    expect(meaning().maxLines, isNull);
    expect(find.text('Show less'), findsOneWidget);
  });

  testWidgets('an entry without STEPBible senses has no Meaning section', (
    tester,
  ) async {
    await _pumpReader(tester, ReaderLayoutMode.verseList);

    await tester.longPressAt(_centerOf(tester, 'God'));
    await tester.pumpAndSettle();

    expect(find.text('H430 · Hebrew'), findsOneWidget);
    expect(find.textContaining('Meaning'), findsNothing);
    expect(find.text("Strong's definition"), findsOneWidget);
  });

  testWidgets('a reference inside an entry names the word and opens it', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pumpReader(tester, ReaderLayoutMode.verseList);

    await tester.longPressAt(_centerOf(tester, 'God'));
    await tester.pumpAndSettle();
    // "plural of {H433};": the link says which word it is.
    expect(
      find.textContaining('plural of H433 ʼĕlôwahh “god”;'),
      findsOneWidget,
    );
    // A reference to a number the dictionary lacks stays a plain number.
    await tester.tap(find.text('beginning  H7225'));
    await tester.pumpAndSettle();
    expect(find.textContaining('from the same as H7218;'), findsOneWidget);
    await tester.tap(find.text('God  H430'));
    await tester.pumpAndSettle();

    // Screen readers get it as one link with a tap action.
    expect(
      find.semantics.byPredicate(
        (node) =>
            node.label == 'H433 ʼĕlôwahh “god”' &&
            node.flagsCollection.isLink &&
            node.getSemanticsData().hasAction(SemanticsAction.tap),
      ),
      findsOne,
    );

    await tester.tapOnText(find.textRange.ofSubstring('H433 ʼĕlôwahh “god”'));
    await tester.pumpAndSettle();

    expect(find.text('H433 · Hebrew'), findsOneWidget);
    expect(find.text('ʼĕlôwahh'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('one credit line opens the dictionary sources', (tester) async {
    await _pumpReader(tester, ReaderLayoutMode.verseList);

    await tester.longPressAt(_centerOf(tester, 'beginning'));
    await tester.pumpAndSettle();
    // A quiet line, not a paragraph of credits under every entry.
    expect(find.textContaining('prepared for digital use'), findsNothing);
    await tester.ensureVisible(find.text("Strong's · STEPBible"));
    await tester.pumpAndSettle();
    await tester.tap(find.text("Strong's · STEPBible"));
    await tester.pumpAndSettle();

    expect(find.byType(StrongsSourcesSheet), findsOneWidget);
    expect(find.text('Dictionary sources'), findsOneWidget);
    expect(find.text("Strong's dictionary"), findsOneWidget);
    expect(find.text('Public domain'), findsOneWidget);
    expect(find.textContaining('OpenScriptures'), findsOneWidget);
    // What STEPBible's CC BY 4.0 terms ask for: credit, licence, source.
    expect(find.text('Meanings: STEPBible'), findsOneWidget);
    expect(find.text('CC BY 4.0'), findsOneWidget);
    expect(find.textContaining('Tyndale House Cambridge'), findsOneWidget);
    // The rest is below the fold on a small window: the sheet scrolls.
    final sourcesList = find.descendant(
      of: find.byType(StrongsSourcesSheet),
      matching: find.byType(Scrollable),
    );
    for (final text in [
      'stepbible.github.io',
      'View license',
      'Open-source licenses',
    ]) {
      await tester.scrollUntilVisible(
        find.text(text),
        100,
        scrollable: sourcesList,
      );
      expect(find.text(text), findsOneWidget);
    }
  });

  testWidgets('Find all verses lists the verses and opens one', (tester) async {
    final container = await _pumpReader(tester, ReaderLayoutMode.verseList);

    await tester.longPressAt(_centerOf(tester, 'beginning'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Find all verses'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Find all verses'));
    await tester.pumpAndSettle();

    expect(find.text('Verses with H7225'), findsOneWidget);
    expect(find.text('1 verse'), findsOneWidget);
    await tester.tap(find.text('Genesis 2:4'));
    await tester.pumpAndSettle();

    expect(
      container.read(currentReferenceProvider),
      const BibleReference(bookId: 'GEN', chapter: 2, verse: 4),
    );
    expect(find.text('Verses with H7225'), findsNothing);
    expect(find.byType(StrongsWordSheet), findsNothing);
  });

  testWidgets('verse-list text is one accessibility node per verse', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pumpReader(tester, ReaderLayoutMode.verseList);

    final labels = <String>[];
    void visit(SemanticsNode node) {
      if (node.label.isNotEmpty) labels.add(node.label);
      node.visitChildren((child) {
        visit(child);
        return true;
      });
    }

    visit(
      tester
          .binding
          .renderViews
          .first
          .owner!
          .semanticsOwner!
          .rootSemanticsNode!,
    );
    expect(
      labels.where((label) => label.contains('beginning')).single,
      contains('In the beginning God created the heaven'),
    );
    expect(labels, isNot(contains('beginning')));
    semantics.dispose();
  });
}
