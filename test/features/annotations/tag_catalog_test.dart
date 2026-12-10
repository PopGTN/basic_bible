import 'package:basic_bible/src/features/annotations/models/tag_catalog.dart';
import 'package:basic_bible/src/features/annotations/models/user_annotations.dart';
import 'package:flutter_test/flutter_test.dart';

UserAnnotation _note(List<String> labels) => UserAnnotation(
  type: UserAnnotationType.note,
  primaryVerse: const AnnotationVerseLink(
    bookId: 'JHN',
    chapter: 3,
    verse: 16,
    translationId: 'kjv',
    translationName: 'KJV',
  ),
  noteText: 'note',
  labels: labels,
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
);

TagCatalog _catalog(List<List<String>> notes) =>
    TagCatalog.fromAnnotations([for (final labels in notes) _note(labels)]);

void main() {
  group('normalizeTag', () {
    test('trims and collapses whitespace', () {
      expect(normalizeTag('  christian \t  living '), 'christian living');
      expect(normalizeTag('   '), '');
    });
  });

  group('TagCatalog.fromAnnotations', () {
    test('lists distinct tags alphabetically, ignoring case', () {
      final catalog = _catalog([
        ['prayer', 'Faith'],
        ['faith', 'hope'],
        ['  Prayer  '],
      ]);
      expect(catalog.tags, ['Faith', 'hope', 'prayer']);
    });

    test('counts each note once and folds case variants together', () {
      final catalog = _catalog([
        ['faith', 'Faith', 'FAITH'],
        ['Faith'],
        ['hope'],
      ]);
      expect(catalog.usageOf('faith'), 2);
      expect(catalog.usageOf('HOPE'), 1);
      expect(catalog.usageOf('love'), 0);
    });

    test('skips blank labels', () {
      expect(
        _catalog([
          ['', '  '],
        ]).isEmpty,
        isTrue,
      );
    });
  });

  group('canonicalize', () {
    final catalog = _catalog([
      ['christian living'],
    ]);

    test('reuses the existing spelling of a known tag', () {
      expect(catalog.canonicalize('  Christian   Living'), 'christian living');
    });

    test('normalizes an unknown tag', () {
      expect(catalog.canonicalize(' New  Tag '), 'New Tag');
    });
  });

  group('suggestionsFor', () {
    final catalog = _catalog([
      ['christian living', 'prayer'],
      ['christian living', 'church'],
      ['christian living', 'Christmas'],
      ['prayer', 'reliving'],
      ['chores'],
    ]);

    test('empty query lists every tag, most used first', () {
      expect(catalog.suggestionsFor(''), [
        'christian living',
        'prayer',
        'chores',
        'Christmas',
        'church',
        'reliving',
      ]);
    });

    test('is case-insensitive', () {
      expect(catalog.suggestionsFor('CHRIST'), [
        'christian living',
        'Christmas',
      ]);
    });

    test('ranks prefix, then word prefix, then substring matches', () {
      expect(catalog.suggestionsFor('living'), [
        'christian living',
        'reliving',
      ]);
      // Neither is a word prefix, so usage decides.
      expect(catalog.suggestionsFor('iving'), ['christian living', 'reliving']);
      // "ch" prefixes four tags; usage breaks the tie, then the alphabet.
      expect(catalog.suggestionsFor('ch'), [
        'christian living',
        'chores',
        'Christmas',
        'church',
      ]);
      expect(
        _catalog([
          ['re-read'],
          ['bread'],
          ['read'],
        ]).suggestionsFor('read'),
        ['read', 're-read', 'bread'],
      );
    });

    test('leaves out tags already on the note, ignoring case', () {
      expect(
        catalog.suggestionsFor('', exclude: ['Prayer', 'CHURCH']),
        isNot(anyOf(contains('prayer'), contains('church'))),
      );
    });

    test('respects the limit', () {
      expect(catalog.suggestionsFor('', limit: 2), hasLength(2));
    });

    test('returns nothing when no tag matches', () {
      expect(catalog.suggestionsFor('zzz'), isEmpty);
    });
  });
}
