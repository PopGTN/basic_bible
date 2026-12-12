import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/annotations/models/user_annotations.dart';
import 'package:basic_bible/src/features/annotations/presentation/annotation_detail_screen.dart';
import 'package:basic_bible/src/features/memory/models/memory_verse.dart';
import 'package:basic_bible/src/features/memory/presentation/memory_entry_points.dart';
import 'package:basic_bible/src/models/bible_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

BibleReference _r(String book, int chapter, int verse) =>
    BibleReference(bookId: book, chapter: chapter, verse: verse);

AnnotationVerseLink _link(int chapter, int verse) => AnnotationVerseLink(
  bookId: 'ROM',
  chapter: chapter,
  verse: verse,
  translationId: 'web',
  translationName: 'World English Bible',
);

UserAnnotation _note({List<String> labels = const []}) => UserAnnotation(
  type: UserAnnotationType.note,
  noteText: 'Hope',
  primaryVerse: _link(8, 28),
  linkedVerses: [_link(8, 29), _link(12, 2)],
  labels: labels,
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
);

void main() {
  group('from a reader selection', () {
    test('verses in tap order become one passage in reading order', () {
      final (draft, problem) = memoryDraftFromSelection(
        [_r('JHN', 3, 17), _r('JHN', 3, 16)],
        translationId: 'kjv',
        translationName: 'KJV',
      );
      expect(problem, isNull);
      expect(draft!.choices.single, [_r('JHN', 3, 16), _r('JHN', 3, 17)]);
      expect(draft.translationId, 'kjv');
      expect(draft.canExtend, isFalse);
    });

    test('two books, or too many verses, explain why not', () {
      expect(
        memoryDraftFromSelection([
          _r('JHN', 3, 16),
          _r('ROM', 5, 8),
        ], translationId: 'kjv').$2,
        MemoryDraftProblem.severalBooks,
      );
      expect(
        memoryDraftFromSelection([
          for (var v = 1; v <= maxMemoryVerseLines + 1; v++) _r('PSA', 119, v),
        ], translationId: 'kjv').$2,
        MemoryDraftProblem.tooManyVerses,
      );
    });
  });

  test('a note offers each of its verse ranges, with its tags', () {
    final draft = memoryDraftFromAnnotation(_note(labels: ['Hope']));
    expect(draft.choices, [
      [_r('ROM', 8, 28), _r('ROM', 8, 29)],
      [_r('ROM', 12, 2)],
    ]);
    expect(draft.tags, ['Hope']);
    expect(draft.translationId, 'web');
    expect(draft.translationName, 'World English Bible');
  });

  testWidgets('note details offer Memorize only when wired', (tester) async {
    Future<void> pump({Future<void> Function()? onAddToMemory}) =>
        tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: AnnotationDetailScreen(
              annotation: _note(),
              books: const [],
              onPreviewVerses: (_) async {},
              onOpenReference: () async {},
              onEdit: () async {},
              onDelete: () async {},
              onAddToMemory: onAddToMemory,
            ),
          ),
        );

    await pump();
    expect(find.text('Memorize'), findsNothing);

    var asked = 0;
    await pump(onAddToMemory: () async => asked++);
    await tester.tap(find.text('Memorize'));
    expect(asked, 1);
  });
}
