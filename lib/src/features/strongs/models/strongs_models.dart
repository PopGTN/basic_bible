import 'package:basic_bible/src/models/bible_models.dart';
import 'package:equatable/equatable.dart';

/// A Strong's number such as `H430` or `G25`: the testament letter and the
/// number without padding.
///
/// Bible files write the number in different ways: padded (`H0430`, the KJV
/// and ASV) or not (`H430`, the BBE), and OSIS as `strong:H430`.
/// [StrongsId.tryParse] reads all of them, so a word from any translation
/// finds the same dictionary entry.
class StrongsId extends Equatable {
  const StrongsId(this.isHebrew, this.number);

  final bool isHebrew;
  final int number;

  /// `H430` / `G25`: the key the dictionary uses.
  String get key => '${isHebrew ? 'H' : 'G'}$number';

  /// The number zero-padded to four digits (`H0430`), as the KJV and ASV
  /// store it.
  String get padded =>
      '${isHebrew ? 'H' : 'G'}${number.toString().padLeft(4, '0')}';

  static final RegExp _pattern = RegExp(
    r"^(?:strong'?s?[:\s-]*)?([hg])\s*0*(\d{1,4})[a-z]?$",
    caseSensitive: false,
  );

  static final RegExp _separators = RegExp(r'[\s,;|]+');

  /// Reads `H430`, `h0430`, `strong:H430`, `Strong's G25` and the like.
  ///
  /// Returns null for anything else, including 0 and numbers past the end of
  /// the dictionary (Hebrew 1-8674, Greek 1-5624).
  static StrongsId? tryParse(String? text) {
    if (text == null) return null;
    final match = _pattern.firstMatch(text.trim());
    if (match == null) return null;
    final isHebrew = match.group(1)!.toLowerCase() == 'h';
    final number = int.parse(match.group(2)!);
    if (number < 1 || number > (isHebrew ? 8674 : 5624)) return null;
    return StrongsId(isHebrew, number);
  }

  /// Every Strong's number tagged on [span], in order, without repeats.
  ///
  /// The USFX and OSIS parsers store it under `strongs`, the USFM parser
  /// under `strong`. One word may carry several numbers, separated by spaces,
  /// commas or `|`.
  static List<StrongsId> fromSpan(BibleVerseSpan span) {
    final raw = span.metadata['strongs'] ?? span.metadata['strong'];
    if (raw == null || raw.isEmpty) return const [];
    final ids = <StrongsId>[];
    for (final part in raw.split(_separators)) {
      final id = tryParse(part);
      if (id != null && !ids.contains(id)) ids.add(id);
    }
    return ids;
  }

  @override
  List<Object?> get props => [isHebrew, number];

  @override
  String toString() => key;
}

/// Where the meanings shown for an entry come from.
enum StrongsMeaningSource {
  /// STEPBible's brief lexicons: English glosses (and Abbott-Smith's
  /// meanings for Greek). Their glosses may be translated for the reader
  /// ([StrongsEntry.glossesTranslated]).
  stepBible,

  /// The United Bible Societies' dictionaries, in the reader's language:
  /// glosses and a short definition for each meaning.
  ubs,
}

/// One entry of Strong's Concise Dictionary.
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
    this.senses = const [],
    this.meaningSource = StrongsMeaningSource.stepBible,
    this.glossesTranslated = false,
  });

  final StrongsId id;

  /// The word in Hebrew or Greek script.
  final String word;
  final String transliteration;
  final String pronunciation;

  /// Hebrew entries only, e.g. `n-m`. Strong's Greek dictionary has none.
  final String? partOfSpeech;

  /// Where the word comes from, e.g. `plural of {H433};`.
  ///
  /// `{H433}` marks a reference to another entry (see [strongsTextParts]).
  final String? origin;

  /// Strong's definition, e.g. `to love (in a social or moral sense)`.
  final String? definition;

  /// How the King James Version translates the word.
  final String? kjvUsage;

  /// Modern short meanings from STEPBible's brief lexicons, in the order
  /// STEPBible lists them; empty when it has none. A Strong's number can
  /// cover several senses ("first: beginning", "first: best") or, in Hebrew,
  /// several words that Strong did not tell apart.
  final List<StrongsSense> senses;

  /// Where [senses] come from: STEPBible in English, or the reader's
  /// language (see [localizeStrongsEntry]).
  final StrongsMeaningSource meaningSource;

  /// STEPBible's glosses, machine-translated into the reader's language
  /// (the meanings under them stay in English).
  final bool glossesTranslated;

  /// The distinct glosses of [senses], e.g. `first: beginning · first: best`,
  /// or null when there are none.
  String? get glossSummary {
    final glosses = <String>[];
    for (final sense in senses) {
      if (!glosses.contains(sense.gloss)) glosses.add(sense.gloss);
    }
    return glosses.isEmpty ? null : glosses.join(' · ');
  }

  /// The word's gloss without a sense, for naming the entry in a reference:
  /// the first sense's gloss up to its colon ("to do/make: do" gives
  /// "to do/make"), and of several glosses the first ("primer, primero"
  /// gives "primer"). Null when there are no senses.
  String? get shortGloss {
    if (senses.isEmpty) return null;
    var gloss = senses.first.gloss;
    for (final separator in const [':', ',', '、', '；', ';']) {
      final at = gloss.indexOf(separator);
      if (at > 0) gloss = gloss.substring(0, at);
    }
    gloss = gloss.trim();
    return gloss.isEmpty ? null : gloss;
  }

  /// [origin] and [definition] joined, as they read in the printed
  /// dictionary. Strong's Greek entries often start the meaning in the origin
  /// ("of uncertain affinity; a deity, ..."), so they are shown together.
  String? get fullDefinition {
    final parts = [origin, definition].whereType<String>().toList();
    return parts.isEmpty ? null : parts.join(' ');
  }

  /// Builds the entry from the Strong's dictionary data ([json]) and the
  /// STEPBible senses for the same number.
  factory StrongsEntry.fromJson(
    StrongsId id,
    Map<String, dynamic> json, {
    List<StrongsSense> senses = const [],
  }) {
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
      senses: senses,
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
    senses,
    meaningSource,
    glossesTranslated,
  ];

  /// This entry with other [senses] (see [localizeStrongsEntry]).
  StrongsEntry withMeanings(
    List<StrongsSense> senses, {
    required StrongsMeaningSource source,
    bool glossesTranslated = false,
  }) => StrongsEntry(
    id: id,
    word: word,
    transliteration: transliteration,
    pronunciation: pronunciation,
    partOfSpeech: partOfSpeech,
    origin: origin,
    definition: definition,
    kjvUsage: kjvUsage,
    senses: senses,
    meaningSource: source,
    glossesTranslated: glossesTranslated,
  );
}

/// One sense of a Strong's number from STEPBible's brief lexicons (TBESH for
/// Hebrew, TBESG for Greek): a gloss of a word or two by Tyndale House
/// scholars and, for Greek, the meaning from Abbott-Smith's lexicon.
class StrongsSense extends Equatable {
  const StrongsSense({required this.gloss, this.meaning});

  /// E.g. `love`, `to love`, or `first: beginning`: the word's gloss, then
  /// after a colon the sense, when the number has several.
  final String gloss;

  /// Greek only: the lexicon text, with `<b>`, `<i>` and line breaks
  /// (see [strongsMarkupRuns]). Hebrew meanings are not bundled; see
  /// `tool/strongs/build_stepbible_lexicon.py`.
  final String? meaning;

  /// Reads the bundled form: `[gloss]` or `[gloss, meaning]`.
  static StrongsSense? fromJson(Object? json) {
    if (json is! List || json.isEmpty || json.first is! String) return null;
    final gloss = (json.first as String).trim();
    if (gloss.isEmpty) return null;
    final meaning = json.length > 1 && json[1] is String
        ? (json[1] as String).trim()
        : '';
    return StrongsSense(
      gloss: gloss,
      meaning: meaning.isEmpty ? null : meaning,
    );
  }

  @override
  List<Object?> get props => [gloss, meaning];
}

/// [entry] with its meanings in the reader's language, when there are any:
/// - [ubsSenses], the UBS dictionary's meanings for the entry's number,
///   replace STEPBible's;
/// - otherwise [glossTranslations] (English gloss to translated gloss)
///   translate STEPBible's glosses, keeping their meanings; a gloss without
///   a translation stays in English.
/// Without either, or when neither has anything for this entry, [entry] is
/// returned as it is.
StrongsEntry localizeStrongsEntry(
  StrongsEntry entry, {
  List<StrongsSense>? ubsSenses,
  Map<String, String>? glossTranslations,
}) {
  if (ubsSenses != null && ubsSenses.isNotEmpty) {
    return entry.withMeanings(ubsSenses, source: StrongsMeaningSource.ubs);
  }
  if (glossTranslations == null ||
      !entry.senses.any((sense) => glossTranslations[sense.gloss] != null)) {
    return entry;
  }
  return entry.withMeanings(
    [
      for (final sense in entry.senses)
        StrongsSense(
          gloss: glossTranslations[sense.gloss] ?? sense.gloss,
          meaning: sense.meaning,
        ),
    ],
    source: StrongsMeaningSource.stepBible,
    glossesTranslated: true,
  );
}

/// A run of lexicon text with its style.
class StrongsStyledRun extends Equatable {
  const StrongsStyledRun(this.text, {this.bold = false, this.italic = false});

  final String text;
  final bool bold;
  final bool italic;

  @override
  List<Object?> get props => [text, bold, italic];
}

final RegExp _styleTag = RegExp(r'<(/?)([bi])>');

/// [markup] (a [StrongsSense.meaning]) split into styled runs. Only `<b>` and
/// `<i>` are tags; anything else is text. A missing closing tag ends at the
/// end of the text.
List<StrongsStyledRun> strongsMarkupRuns(String markup) {
  final runs = <StrongsStyledRun>[];
  var bold = false;
  var italic = false;
  var cursor = 0;
  void add(int end) {
    if (end > cursor) {
      runs.add(
        StrongsStyledRun(
          markup.substring(cursor, end),
          bold: bold,
          italic: italic,
        ),
      );
    }
  }

  for (final match in _styleTag.allMatches(markup)) {
    add(match.start);
    final on = match.group(1)!.isEmpty;
    if (match.group(2) == 'b') {
      bold = on;
    } else {
      italic = on;
    }
    cursor = match.end;
  }
  add(markup.length);
  return runs;
}

/// [markup] without its `<b>` and `<i>` tags.
String strongsMarkupPlainText(String markup) =>
    markup.replaceAll(_styleTag, '');

/// A word of a verse, as the translation shows it, with the Strong's numbers
/// the source tags it with.
class StrongsWord extends Equatable {
  const StrongsWord({required this.text, required this.ids});

  final String text;

  /// Never empty.
  final List<StrongsId> ids;

  /// The tagged words of [verse] in reading order, each distinct word and
  /// number once (KJV Genesis 1:1 has "the" twice, both H853).
  static List<StrongsWord> fromVerse(BibleVerse verse) {
    final words = <StrongsWord>[];
    for (final span in verse.spans) {
      final ids = StrongsId.fromSpan(span);
      final text = span.text.trim();
      if (ids.isEmpty || text.isEmpty) continue;
      final word = StrongsWord(text: text, ids: ids);
      if (!words.contains(word)) words.add(word);
    }
    return words;
  }

  @override
  List<Object?> get props => [text, ids];
}

/// A piece of dictionary text: plain text, or a reference to another entry
/// (written `{H433}` in the data).
class StrongsTextPart {
  const StrongsTextPart.text(this.text) : reference = null;
  const StrongsTextPart.reference(StrongsId this.reference) : text = null;

  final String? text;
  final StrongsId? reference;
}

final RegExp _entryReference = RegExp(r'\{([HG]\d{1,4})\}');

/// [text] split into plain text and `{H433}` references to other entries.
List<StrongsTextPart> strongsTextParts(String text) {
  final parts = <StrongsTextPart>[];
  var cursor = 0;
  for (final match in _entryReference.allMatches(text)) {
    if (match.start > cursor) {
      parts.add(StrongsTextPart.text(text.substring(cursor, match.start)));
    }
    final id = StrongsId.tryParse(match.group(1));
    parts.add(
      id == null
          ? StrongsTextPart.text(match.group(1)!)
          : StrongsTextPart.reference(id),
    );
    cursor = match.end;
  }
  if (cursor < text.length) {
    parts.add(StrongsTextPart.text(text.substring(cursor)));
  }
  return parts;
}

/// How a reference to [id] reads inside an entry: the number, then the word
/// it names, e.g. `H7218 rôʼsh “head”`, so the reader sees what it refers
/// to without opening it. [entry] is the referenced entry, when the
/// dictionary has one; without it the label is just the number.
String strongsReferenceLabel(StrongsId id, StrongsEntry? entry) {
  if (entry == null) return id.key;
  return [
    id.key,
    if (entry.transliteration.isNotEmpty) entry.transliteration,
    if (entry.shortGloss case final gloss?) '“$gloss”',
  ].join(' ');
}

/// [text] with `{H433}` references written as plain `H433`.
String strongsPlainText(String text) =>
    text.replaceAllMapped(_entryReference, (match) => match.group(1)!);

/// A verse that uses a Strong's number, with the words that carry it.
class StrongsVerseHit extends Equatable {
  const StrongsVerseHit({required this.hit, required this.words});

  final BibleSearchHit hit;

  /// The distinct words of the verse tagged with the number, for
  /// highlighting.
  final List<String> words;

  @override
  List<Object?> get props => [hit, words];
}

/// The distinct words of [spans] tagged with [id].
List<String> strongsWordsFor(Iterable<BibleVerseSpan> spans, StrongsId id) {
  final words = <String>[];
  for (final span in spans) {
    final text = span.text.trim();
    if (text.isEmpty || !StrongsId.fromSpan(span).contains(id)) continue;
    if (!words.contains(text)) words.add(text);
  }
  return words;
}

/// The verses of [books] that use [id], at most [limit]: the in-memory
/// counterpart of the database search, for translations that only exist for
/// this session and have no database.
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
