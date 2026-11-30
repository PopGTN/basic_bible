import 'package:basic_bible/src/features/reader/presentation/reference_picker/reference_preview_sheet.dart';
import 'package:basic_bible/src/features/settings/application/view_models/reader_font_view_models.dart';
import 'package:basic_bible/src/features/settings/data/reader_font_repository.dart';
import 'package:basic_bible/src/features/settings/models/reader_font.dart';
import 'package:basic_bible/src/models/bible_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _font = ReaderFont(
  id: 'test',
  name: 'Test',
  source: ReaderFontSource.imported,
  family: 'TestFamily',
);

class _Controller extends ReaderFontController {
  _Controller(super.repository) {
    state = state.copyWith(selected: _font);
  }
}

ResolvedReferencePreview _preview(int count) => ResolvedReferencePreview(
  reference: const BibleReference(bookId: 'JHN', chapter: 3, verse: 16),
  translationId: 'kjv',
  translationName: 'KJV',
  verses: [
    for (var i = 0; i < count; i++)
      (chapter: 3, verse: BibleVerse(number: 16 + i, text: 'Verse text $i')),
  ],
);

// #100: in the verse sheets only the verse text uses the reader font. The
// verse numbers beside it are interface text and keep the app font.
void main() {
  Future<void> pump(
    WidgetTester tester,
    ResolvedReferencePreview preview,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repository = ReaderFontRepository(
      prefs,
      registrar: (family, files) async {},
      assetKeys: () async => const [],
      deviceFontDirectories: const [],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          readerFontProvider.overrideWith((ref) => _Controller(repository)),
        ],
        child: MaterialApp(
          home: PassageText(
            preview: preview,
            style: const TextStyle(fontSize: 16),
            numberStyle: const TextStyle(fontSize: 10),
          ),
        ),
      ),
    );
  }

  testWidgets('a single verse uses the reader font', (tester) async {
    await pump(tester, _preview(1));
    final text = tester.widget<Text>(find.text('Verse text 0'));
    expect(text.style?.fontFamily, 'TestFamily');
  });

  testWidgets('a passage uses it for verses but not for the numbers', (
    tester,
  ) async {
    await pump(tester, _preview(2));
    final rich = tester.widget<Text>(find.byType(Text));
    final spans = (rich.textSpan! as TextSpan).children!.cast<TextSpan>();
    final numbers = spans.where((s) => s.text!.contains(' '));
    final verses = spans.where((s) => s.text!.startsWith('Verse text'));
    expect(numbers, isNotEmpty);
    expect(verses, isNotEmpty);
    expect(numbers.every((s) => s.style?.fontFamily != 'TestFamily'), isTrue);
    expect(verses.every((s) => s.style?.fontFamily == 'TestFamily'), isTrue);
  });
}
