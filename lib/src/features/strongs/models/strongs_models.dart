import 'package:basic_bible/src/models/bible_models.dart';
import 'package:equatable/equatable.dart';

/// A Strong's number such as `H430` or `G25`: the testament letter and the
/// number without padding. Bible data pads the number differently (`H0430`,
/// `H430`) and OSIS marks it `strong:H430`; [StrongsId.tryParse] reads all of
/// them, so a number from any translation finds the same dictionary entry.
class StrongsId extends Equatable {
  const StrongsId(this.isHebrew, this.number);

  final bool isHebrew;
  final int number;

  /// `H430` / `G25`: the key used by the lexicon.
  String get key => '${isHebrew ? 'H' : 'G'}$number';

  /// The number as zero-padded to four digits (`H0430`), which is how the
  /// bundled KJV and ASV store it.
  String get padded =>
      '${isHebrew ? 'H' : 'G'}${number.toString().padLeft(4, '0')}';

  static final RegExp _pattern = RegExp(
    r"^(?:strong'?s?[:\s-]*)?([hg])\s*0*(\d{1,4})[a-z]?$",
    caseSensitive: false,
  );

  /// Reads `H430`, `h0430`, `strong:H430`, `Strong's G25` and the like.
  /// Returns null for anything else (including 0 and numbers past the
  /// dictionary: Hebrew 1-8674, Greek 1-5624).
  static StrongsId? tryParse(String? text) {
    if (text == null) return null;
    final match = _pattern.firstMatch(text.trim());
    if (match == null) return null;
    final isHebrew = match.group(1)!.toLowerCase() == 'h';
    final number = int.parse(match.group(2)!);
    if (number < 1 || number > (isHebrew ? 8674 : 5624)) return null;
    return StrongsId(isHebrew, number);
  }

  /// Every Strong's number tagged on [span] (the parsers store it under
  /// `strongs`, USFM under `strong`; a word may carry several, separated by
  /// spaces, commas or `|`).
  static List<StrongsId> fromSpan(BibleVerseSpan span) {
    final raw = span.metadata['strongs'] ?? span.metadata['strong'];
    if (raw == null) return const [];
    return [
      for (final part in raw.split(RegExp(r'[\s,;|]+')))
        if (tryParse(part) case final id?) id,
    ];
  }

  @override
  List<Object?> get props => [isHebrew, number];

  @override
  String toString() => key;
}

/// One dictionary entry from Strong's Concise Dictionary.
class StrongsEntry extends Equatable {
  const StrongsEntry({
    required this.id,
    required this.word,
    required this.transliteration,
    required this.pronunciation,
    this.partOfSpeech,
    this.origin,
    this.definition,
    this.kjvUsage,
  });

  final StrongsId id;

  /// The original-language word (Hebrew or Greek script).
  final String word;
  final String transliteration;
  final String pronunciation;

  /// Hebrew only (e.g. `n-m`); Strong's Greek has none.
  final String? partOfSpeech;

  /// Derivation, e.g. `plural of {H433};`. `{H433}` marks another entry.
  final String? origin;

  /// Strong's definition, e.g. `to love (in a social or moral sense)`.
  final String? definition;

  /// How the King James Version renders the word.
  final String? kjvUsage;

  factory StrongsEntry.fromJson(StrongsId id, Map<String, dynamic> json) {
    String? text(String key) {
      final value = json[key];
      return value is String && value.isNotEmpty ? value : null;
    }

    return StrongsEntry(
      id: id,
      word: text('w') ?? '',
      transliteration: text('t') ?? '',
      pronunciation: text('p') ?? '',
      partOfSpeech: text('m'),
      origin: text('d'),
      definition: text('x'),
      kjvUsage: text('k'),
    );
  }

  @override
  List<Object?> get props => [
    id,
    word,
    transliteration,
    pronunciation,
    partOfSpeech,
    origin,
    definition,
    kjvUsage,
  ];
}

/// A verse that uses a Strong's number, with the words that carry it.
class StrongsVerseHit extends Equatable {
  const StrongsVerseHit({required this.hit, required this.words});

  final BibleSearchHit hit;

  /// Distinct texts of the tagged words in this verse, for highlighting.
  final List<String> words;

  @override
  List<Object?> get props => [hit, words];
}

/// A word of a verse with the Strong's number(s) it carries.
class StrongsWord extends Equatable {
  const StrongsWord({required this.text, required this.ids});

  final String text;
  final List<StrongsId> ids;

  /// The tagged words of [verse], in reading order.
  static List<StrongsWord> fromVerse(BibleVerse verse) {
    final words = <StrongsWord>[];
    for (final span in verse.spans) {
      final ids = StrongsId.fromSpan(span);
      final text = span.text.trim();
      if (ids.isEmpty || text.isEmpty) continue;
      words.add(StrongsWord(text: text, ids: ids));
    }
    return words;
  }

  @override
  List<Object?> get props => [text, ids];
}

/// Distinct texts of the words of [spans] tagged with [id].
List<String> strongsWordsFor(Iterable<BibleVerseSpan> spans, StrongsId id) {
  final words = <String>[];
  for (final span in spans) {
    final text = span.text.trim();
    if (text.isEmpty || !StrongsId.fromSpan(span).contains(id)) continue;
    if (!words.contains(text)) words.add(text);
  }
  return words;
}

/// In-memory counterpart of the database concordance, for session-only
/// translations that have no database.
List<StrongsVerseHit> searchStrongsInMemory(
  List<BibleBook> books,
  StrongsId id, {
  int limit = 1000,
}) {
  final hits = <StrongsVerseHit>[];
  for (final book in books) {
    for (final chapter in book.chapters) {
      for (final verse in chapter.verses) {
        final words = strongsWordsFor(verse.spans, id);
        if (words.isEmpty) continue;
        hits.add(
          StrongsVerseHit(
            hit: BibleSearchHit(
              bookId: book.id,
              chapter: chapter.number,
              verse: verse.number,
              text: verse.text,
            ),
            words: words,
          ),
        );
        if (hits.length >= limit) return hits;
      }
    }
  }
  return hits;
}
