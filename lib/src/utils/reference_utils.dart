import 'package:basic_bible/src/models/bible_models.dart';
import 'package:basic_bible/src/utils/book_name_shortener.dart';
import 'package:basic_bible/src/utils/book_names.dart';

/// Parse a reference string like "John 3:16" into a [BibleReference].
BibleReference? parseReferenceString(String refString) {
  final parts = refString.split(' ');
  if (parts.length < 2) return null;

  String bookName = parts[0];
  int? chapter;
  int? verse;

  if (parts.length > 2 &&
      (parts[0].startsWith('1') ||
          parts[0].startsWith('2') ||
          parts[0].startsWith('3'))) {
    bookName = '${parts[0]} ${parts[1]}';
    final chapterVerse = parts[2].split(':');
    chapter = int.tryParse(chapterVerse[0]);
    if (chapterVerse.length > 1) verse = int.tryParse(chapterVerse[1]);
  } else {
    final chapterVerse = parts[1].split(':');
    chapter = int.tryParse(chapterVerse[0]);
    if (chapterVerse.length > 1) verse = int.tryParse(chapterVerse[1]);
  }

  final mapped = _mapBookNameToId(bookName);
  if (mapped != null && chapter != null) {
    return BibleReference(bookId: mapped, chapter: chapter, verse: verse);
  }
  return null;
}

/// Parse a structured parser target like `JHN.3.16` or `John.3.16`.
BibleReference? parseStructuredReferenceTarget(String? target) {
  if (target == null || target.trim().isEmpty) return null;

  final cleanedTarget = target.trim().split(RegExp(r'[\s-]')).first;
  final parts = cleanedTarget.split('.');
  if (parts.length < 2) return null;

  final rawBookId = parts[0];
  final bookId = _normalizeStructuredBookId(rawBookId);
  final chapter = int.tryParse(parts[1]);
  final verse = parts.length > 2 ? int.tryParse(parts[2]) : null;

  if (bookId == null || chapter == null) return null;
  return BibleReference(bookId: bookId, chapter: chapter, verse: verse);
}

/// Resolves a human-written book name or abbreviation to a canonical book ID.
///
/// Accepts full names ("Genesis", "1 Samuel"), OSIS/USFM-style codes
/// ("GEN", "Matt", "1Chr") and — as used in source cross-reference labels —
/// any unambiguous prefix of a canonical name ("Ps", "Is", "Mat", "Luk",
/// "1 Cor"). Returns null when the name is unknown or ambiguous ("Jo").
String? resolveBookIdFromName(String rawName) {
  final name = rawName.trim().replaceAll(RegExp(r'\.$'), '');
  if (name.isEmpty) return null;

  final exact = _mapBookNameToId(name);
  if (exact != null) return exact;

  final compact = name.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toUpperCase();
  if (compact.isEmpty) return null;
  final structured = _normalizeStructuredBookId(compact);
  if (structured != null) return structured;

  final matches = _canonicalBookIdsByCompactName.keys.where(
    (canonical) => canonical.startsWith(compact),
  );
  if (matches.length == 1) return _canonicalBookIdsByCompactName[matches.first];
  return null;
}

/// "1SAMUEL" -> "1SA" etc., built once from the canonical name table.
final Map<String, String> _canonicalBookIdsByCompactName = {
  for (final id in _canonicalBookIdOrder)
    _canonicalBookNameOrNull(
      id,
    )!.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toUpperCase(): id,
};

const _canonicalBookIdOrder = [
  'GEN', 'EXO', 'LEV', 'NUM', 'DEU', 'JOS', 'JDG', 'RUT', '1SA', '2SA', //
  '1KI', '2KI', '1CH', '2CH', 'EZR', 'NEH', 'EST', 'JOB', 'PSA', 'PRO', //
  'ECC', 'SNG', 'ISA', 'JER', 'LAM', 'EZK', 'DAN', 'HOS', 'JOL', 'AMO', //
  'OBA', 'JON', 'MIC', 'NAM', 'HAB', 'ZEP', 'HAG', 'ZEC', 'MAL', 'MAT', //
  'MRK', 'LUK', 'JHN', 'ACT', 'ROM', '1CO', '2CO', 'GAL', 'EPH', 'PHP', //
  'COL', '1TH', '2TH', '1TI', '2TI', 'TIT', 'PHM', 'HEB', 'JAS', '1PE', //
  '2PE', '1JN', '2JN', '3JN', 'JUD', 'REV',
];

/// Chapter number of the single synthetic page given to a book that has text
/// but no chapters, such as a USFX `FRT` preface or `GLO` glossary (#87).
/// Real chapters start at 1, so 0 can never collide with one.
const int kFrontMatterChapter = 0;

bool isFrontMatterChapter(int chapterNumber) =>
    chapterNumber == kFrontMatterChapter;

/// "Genesis 3", or just "Preface" for a front-matter page.
String chapterReferenceLabel(String bookName, int chapterNumber) =>
    isFrontMatterChapter(chapterNumber) ? bookName : '$bookName $chapterNumber';

/// Position of a book in the canonical 66-book order (Genesis = 0). Accepts
/// IDs or names. Unknown books sort after the canon, alphabetically.
int canonicalBookIndex(String bookId) {
  final id = resolveBookIdFromName(bookId) ?? bookId.toUpperCase();
  final index = _canonicalBookIdOrder.indexOf(id);
  return index < 0 ? _canonicalBookIdOrder.length : index;
}

/// Reading order: book (canonical), then chapter, then verse; a reference
/// without a verse (whole chapter) sorts before its verses.
int compareReferencesInReadingOrder(BibleReference a, BibleReference b) {
  final byBook = canonicalBookIndex(
    a.bookId,
  ).compareTo(canonicalBookIndex(b.bookId));
  if (byBook != 0) return byBook;
  final byId = a.bookId.compareTo(b.bookId); // only matters for unknown books
  if (byId != 0) return byId;
  final byChapter = a.chapter.compareTo(b.chapter);
  if (byChapter != 0) return byChapter;
  return (a.verse ?? 0).compareTo(b.verse ?? 0);
}

/// Prefer parser-provided targets and only fall back to display-label parsing.
BibleReference? parseAnyReference({String? target, required String label}) {
  return parseStructuredReferenceTarget(target) ?? parseReferenceString(label);
}

/// The chapter [direction] steps (+1 next, -1 previous) from [from], crossing
/// book boundaries and skipping chapterless books. A book missing from
/// [books] falls back to the first book and an unknown chapter to the book's
/// first, matching what the reader displays. Null at either end of [books].
BibleReference? adjacentChapterReference(
  List<BibleBook> books,
  BibleReference from,
  int direction,
) {
  if (books.isEmpty) return null;
  final book = resolveBookFromReference(books, from.bookId) ?? books.first;
  var bookIndex = books.indexOf(book);
  final found = book.chapters.indexWhere((c) => c.number == from.chapter);
  var chapterIndex = (found < 0 ? 0 : found) + direction;
  while (chapterIndex < 0 || chapterIndex >= books[bookIndex].chapters.length) {
    bookIndex += direction;
    if (bookIndex < 0 || bookIndex >= books.length) return null;
    chapterIndex = direction > 0 ? 0 : books[bookIndex].chapters.length - 1;
  }
  final target = books[bookIndex];
  return BibleReference(
    bookId: target.id,
    chapter: target.chapters[chapterIndex].number,
  );
}

// Compiled once: this runs per span per verse per frame, and building the
// RegExps inside it showed up as allocation churn.
final _leadingNoSpace = RegExp(r"^[.,;:!?)}\]”’]");
final _trailingNoSpace = RegExp(r"[(\[{“‘/]$");

/// Whether a space belongs between two adjacent verse spans, so punctuation
/// hugs its word ("word," not "word ,").
bool needsSpaceBetweenSpans(String previous, String current) =>
    previous.isNotEmpty &&
    !current.startsWith(_leadingNoSpace) &&
    !_trailingNoSpace.hasMatch(previous);

/// Resolve a reference book ID against the books currently available in the
/// loaded translation. This keeps the reader usable when translations expose
/// the same book with a slightly different source-specific ID or casing.
BibleBook? resolveBookFromReference(
  List<BibleBook> books,
  String referenceBookId,
) {
  if (books.isEmpty) return null;

  final exactMatch = books.where((book) => book.id == referenceBookId);
  if (exactMatch.isNotEmpty) {
    return exactMatch.first;
  }

  final referenceTokens = _bookMatchTokens(referenceBookId);
  for (final book in books) {
    final bookTokens = {
      ..._bookMatchTokens(book.id),
      ..._bookMatchTokens(book.shortName),
      ..._bookMatchTokens(book.name),
      for (final tocLabel in book.tocLabels) ..._bookMatchTokens(tocLabel.text),
    };
    if (bookTokens.any(referenceTokens.contains)) {
      return book;
    }
  }

  return null;
}

/// Where the reader gets book names from (#99).
enum BookNameMode {
  /// The names written in the Bible translation's own file.
  translation,

  /// The app language's standard names, whatever language the translation is.
  appLanguage,

  /// The translation's names, with the app-language name shown underneath
  /// when it is different.
  both,
}

/// How book names are shown right now. [current] is kept in sync with the
/// "Book names" setting and the app language by `bookNameStyleProvider`, so
/// the many places that format a reference don't each need the settings.
class BookNameStyle {
  const BookNameStyle({
    this.mode = BookNameMode.translation,
    this.languageCode = 'en',
  });

  final BookNameMode mode;
  final String languageCode;

  static BookNameStyle current = const BookNameStyle();

  @override
  bool operator ==(Object other) =>
      other is BookNameStyle &&
      other.mode == mode &&
      other.languageCode == languageCode;

  @override
  int get hashCode => Object.hash(mode, languageCode);
}

/// A book's standard name in [languageCode], or null when the book is not one
/// of the 66 canonical books (front matter, deuterocanon, ...).
String? canonicalBookName(String bookId, String languageCode) {
  final id = bookId.trim().toUpperCase();
  if (languageCode != 'en') {
    final localized = kLocalizedBookNames[languageCode]?[id];
    if (localized != null) return localized;
  }
  return _canonicalBookNameOrNull(bookId);
}

/// [fileBookName] results. Book names are formatted for every visible verse,
/// reference and picker row (and in sort comparators), so each book's name is
/// worked out once; books are immutable, and the cache goes with them.
final _fileBookNames = Expando<String>('fileBookName');

/// The name the Bible translation's own file gives the book, in its
/// language, for navigation: "Genesis", not "The First Book of Moses...".
///
/// [BibleBook.name] can't be used for this: the parser fills it from a
/// built-in English table. In order of preference:
/// 1. [BibleBook.shortName]: the file's own short name (USFM `\h`/`\toc2`,
///    OSIS `short`). It holds the book id when the file has none, or when the
///    translation was parsed before short names were kept.
/// 2. The table-of-contents short name (level 2), then long title (level 1).
/// 3. The parser's name, the English name, then the id made readable.
String fileBookName(BibleBook book) =>
    _fileBookNames[book] ??= _computeFileBookName(book);

String _computeFileBookName(BibleBook book) {
  final shortName = book.shortName.trim();
  if (_isUsableName(shortName, book.id)) return shortName;

  for (final level in const [2, 1]) {
    for (final label in book.tocLabels) {
      if (label.level != level) continue;
      final text = label.text.trim();
      if (!_isUsableName(text, book.id)) continue;
      if (level == 2 && _isLegacyOsisHeading(book, text)) continue;
      return text;
    }
  }

  final primaryName = book.name.trim();
  if (primaryName.isNotEmpty && !_isPlaceholderBookName(primaryName, book.id)) {
    return primaryName;
  }
  return _canonicalBookNameOrNull(book.id) ?? humanizeBookId(book.id);
}

/// Whether [text] is an introduction heading that an older OSIS parse stored
/// as a TOC label (it numbered every title before chapter 1). Those blocks
/// are tagged `sourceTag: title`; USFX's `<h>` header (often the same text as
/// a real short name) is not. Remove once a parser version bump has
/// re-parsed every cached translation.
bool _isLegacyOsisHeading(BibleBook book, String text) =>
    book.introductionBlocks.any(
      (block) =>
          block.metadata['sourceTag'] == 'title' && block.text.trim() == text,
    );

/// A name fit for a list row or the reference bar.
bool _isUsableName(String text, String bookId) =>
    text.length >= 2 &&
    text.length <= 60 &&
    !text.contains('\n') &&
    !_isPlaceholderBookName(text, bookId);

/// The book name to show, following the "Book names" setting.
String preferredBookName(BibleBook book, {BookNameStyle? style}) {
  style ??= BookNameStyle.current;
  final own = fileBookName(book);
  if (style.mode == BookNameMode.appLanguage) {
    return canonicalBookName(book.id, style.languageCode) ?? own;
  }
  return own;
}

/// [shortenBookName] of [fileBookName], worked out once per book: the
/// reference screen formats every row on each rebuild and while scrolling.
final _shortFileBookNames = Expando<String>('shortFileBookName');

/// Just the book's name, for the reference bar and reference screen:
/// "Solomon", not "The Song of Solomon". Spelled as in the translation's
/// file, or the app language's standard name in [BookNameMode.appLanguage]
/// (shortened the same way: "Song of Solomon" → "Solomon").
String shortBookName(BibleBook book, {BookNameStyle? style}) {
  style ??= BookNameStyle.current;
  if (style.mode == BookNameMode.appLanguage) {
    final canonical = canonicalBookName(book.id, style.languageCode);
    if (canonical != null) return shortenBookName(canonical);
  }
  return _shortFileBookNames[book] ??= shortenBookName(fileBookName(book));
}

/// [shortBookName] for a reference's book id, like
/// [displayBookNameForReference].
String shortBookNameForReference(List<BibleBook> books, String bookId) {
  final book = resolveBookFromReference(books, bookId);
  return book != null
      ? shortBookName(book)
      : displayBookNameForReference(books, bookId);
}

/// The app-language name shown in brackets under the translation's name on
/// the reference screen, or null when there is nothing to add.
///
/// With [translationLanguage] known, it is shown whenever the translation is
/// in another language than the app (unless the setting already shows
/// app-language names), and never when they match: KJV "Song of Solomon"
/// gets no English name added in an English app. Without it, only the
/// [BookNameMode.both] setting adds it.
String? secondaryBookName(
  BibleBook book, {
  BookNameStyle? style,
  String? translationLanguage,
}) {
  style ??= BookNameStyle.current;
  if (style.mode == BookNameMode.appLanguage) return null;
  if (translationLanguage == null) {
    if (style.mode != BookNameMode.both) return null;
  } else if (_baseLanguage(translationLanguage) ==
      _baseLanguage(style.languageCode)) {
    return null;
  }
  final other = canonicalBookName(book.id, style.languageCode);
  if (other == null) return null;
  final own = shortBookName(book, style: style).toLowerCase();
  final otherLower = other.toLowerCase();
  return otherLower == own || otherLower == fileBookName(book).toLowerCase()
      ? null
      : other;
}

final _languageSeparator = RegExp('[-_]');

/// "en" for "en", "en-US", "en_GB", "eng"; used to compare language codes.
String _baseLanguage(String code) {
  final base = code.trim().toLowerCase().split(_languageSeparator).first;
  const iso3 = {
    'eng': 'en',
    'spa': 'es',
    'fra': 'fr',
    'fre': 'fr',
    'deu': 'de',
    'ger': 'de',
    'zho': 'zh',
    'chi': 'zh',
  };
  return iso3[base] ?? base;
}

bool _isPlaceholderBookName(String rawName, String bookId) {
  final name = rawName.trim();
  final normalizedName = name.toUpperCase();
  if (normalizedName.isEmpty) return true;

  // Some parser/source combinations still fall back to generic placeholders
  // like "Unknown". When richer labels such as TOC entries exist, prefer
  // those over carrying the placeholder into the reader UI.
  if (normalizedName == 'UNKNOWN') return true;
  // A name that is just the book id ("JOB", "SNG") is a placeholder, unless
  // the book's real name happens to match its id: KJV's "Job" for JOB.
  // Without this, "Job" was skipped and the long title "The Book of Job"
  // shown instead.
  return normalizedName == bookId.trim().toUpperCase() &&
      name != _canonicalBookNameOrNull(bookId);
}

String displayBookNameForReference(
  List<BibleBook> books,
  String referenceBookId,
) {
  final currentBook = resolveBookFromReference(books, referenceBookId);
  if (currentBook != null) {
    return preferredBookName(currentBook);
  }

  final style = BookNameStyle.current;
  final canonical = style.mode == BookNameMode.appLanguage
      ? canonicalBookName(referenceBookId, style.languageCode)
      : _canonicalBookNameOrNull(referenceBookId);
  return canonical ?? humanizeBookId(referenceBookId);
}

/// When a translation exposes a source-specific book ID we don't recognize,
/// display a readable version of that raw ID instead of forcing it through a
/// hardcoded canonical-name list.
String humanizeBookId(String bookId) {
  final normalizedId =
      _normalizeStructuredBookId(bookId) ?? bookId.trim().toUpperCase();
  final prettified = _prettifyFallbackBookId(normalizedId);
  return prettified.isEmpty ? normalizedId : prettified;
}

String? _canonicalBookNameOrNull(String bookId) {
  final normalizedId = bookId.trim().toUpperCase();
  const canonicalNames = {
    'GEN': 'Genesis',
    'EXO': 'Exodus',
    'LEV': 'Leviticus',
    'NUM': 'Numbers',
    'DEU': 'Deuteronomy',
    'JOS': 'Joshua',
    'JDG': 'Judges',
    'RUT': 'Ruth',
    '1SA': '1 Samuel',
    '2SA': '2 Samuel',
    '1KI': '1 Kings',
    '2KI': '2 Kings',
    '1CH': '1 Chronicles',
    '2CH': '2 Chronicles',
    'EZR': 'Ezra',
    'NEH': 'Nehemiah',
    'EST': 'Esther',
    'JOB': 'Job',
    'PSA': 'Psalms',
    'PRO': 'Proverbs',
    'ECC': 'Ecclesiastes',
    'SNG': 'Song of Solomon',
    'ISA': 'Isaiah',
    'JER': 'Jeremiah',
    'LAM': 'Lamentations',
    'EZK': 'Ezekiel',
    'DAN': 'Daniel',
    'HOS': 'Hosea',
    'JOL': 'Joel',
    'AMO': 'Amos',
    'OBA': 'Obadiah',
    'JON': 'Jonah',
    'MIC': 'Micah',
    'NAM': 'Nahum',
    'HAB': 'Habakkuk',
    'ZEP': 'Zephaniah',
    'HAG': 'Haggai',
    'ZEC': 'Zechariah',
    'MAL': 'Malachi',
    'MAT': 'Matthew',
    'MRK': 'Mark',
    'LUK': 'Luke',
    'JHN': 'John',
    'ACT': 'Acts',
    'ROM': 'Romans',
    '1CO': '1 Corinthians',
    '2CO': '2 Corinthians',
    'GAL': 'Galatians',
    'EPH': 'Ephesians',
    'PHP': 'Philippians',
    'COL': 'Colossians',
    '1TH': '1 Thessalonians',
    '2TH': '2 Thessalonians',
    '1TI': '1 Timothy',
    '2TI': '2 Timothy',
    'TIT': 'Titus',
    'PHM': 'Philemon',
    'HEB': 'Hebrews',
    'JAS': 'James',
    '1PE': '1 Peter',
    '2PE': '2 Peter',
    '1JN': '1 John',
    '2JN': '2 John',
    '3JN': '3 John',
    'JUD': 'Jude',
    'REV': 'Revelation',
  };

  final directMatch = canonicalNames[normalizedId];
  if (directMatch != null) return directMatch;

  final normalizedStructured = _normalizeStructuredBookId(normalizedId);
  if (normalizedStructured == null) return null;
  return canonicalNames[normalizedStructured];
}

String? _mapBookNameToId(String bookName) {
  const bookNameToIdMap = {
    'Genesis': 'GEN',
    'Exodus': 'EXO',
    'Leviticus': 'LEV',
    'Numbers': 'NUM',
    'Deuteronomy': 'DEU',
    'Joshua': 'JOS',
    'Judges': 'JDG',
    'Ruth': 'RUT',
    '1 Samuel': '1SA',
    '2 Samuel': '2SA',
    '1 Kings': '1KI',
    '2 Kings': '2KI',
    '1 Chronicles': '1CH',
    '2 Chronicles': '2CH',
    'Ezra': 'EZR',
    'Nehemiah': 'NEH',
    'Esther': 'EST',
    'Job': 'JOB',
    'Psalms': 'PSA',
    'Proverbs': 'PRO',
    'Ecclesiastes': 'ECC',
    'Song of Solomon': 'SNG',
    'Song of Songs': 'SNG',
    'Isaiah': 'ISA',
    'Jeremiah': 'JER',
    'Lamentations': 'LAM',
    'Ezekiel': 'EZK',
    'Daniel': 'DAN',
    'Hosea': 'HOS',
    'Joel': 'JOL',
    'Amos': 'AMO',
    'Obadiah': 'OBA',
    'Jonah': 'JON',
    'Micah': 'MIC',
    'Nahum': 'NAM',
    'Habakkuk': 'HAB',
    'Zephaniah': 'ZEP',
    'Haggai': 'HAG',
    'Zechariah': 'ZEC',
    'Malachi': 'MAL',
    'Matthew': 'MAT',
    'Mark': 'MRK',
    'Luke': 'LUK',
    'John': 'JHN',
    'Acts': 'ACT',
    'Romans': 'ROM',
    '1 Corinthians': '1CO',
    '2 Corinthians': '2CO',
    'Galatians': 'GAL',
    'Ephesians': 'EPH',
    'Philippians': 'PHP',
    'Colossians': 'COL',
    '1 Thessalonians': '1TH',
    '2 Thessalonians': '2TH',
    '1 Timothy': '1TI',
    '2 Timothy': '2TI',
    'Titus': 'TIT',
    'Philemon': 'PHM',
    'Hebrews': 'HEB',
    'James': 'JAS',
    '1 Peter': '1PE',
    '2 Peter': '2PE',
    '1 John': '1JN',
    '2 John': '2JN',
    '3 John': '3JN',
    'Jude': 'JUD',
    'Revelation': 'REV',
  };
  return bookNameToIdMap[bookName];
}

Set<String> _bookMatchTokens(String rawValue) {
  final trimmed = rawValue.trim();
  if (trimmed.isEmpty) return const {};

  final collapsed = trimmed.replaceAll(RegExp(r'[^A-Za-z0-9]'), '');
  final uppercase = collapsed.toUpperCase();
  final normalizedStructured = _normalizeStructuredBookId(uppercase);
  final mappedName = _mapBookNameToId(trimmed);

  return {
    trimmed,
    trimmed.toUpperCase(),
    collapsed,
    uppercase,
    if (normalizedStructured != null) normalizedStructured,
    if (mappedName != null) mappedName,
  };
}

String? _normalizeStructuredBookId(String rawBookId) {
  final normalized = rawBookId.trim();
  if (normalized.isEmpty) return null;

  const structuredBookIdMap = {
    'GEN': 'GEN',
    'EXOD': 'EXO',
    'EXO': 'EXO',
    'LEV': 'LEV',
    'NUM': 'NUM',
    'DEUT': 'DEU',
    'DEU': 'DEU',
    'JOSH': 'JOS',
    'JOS': 'JOS',
    'JUDG': 'JDG',
    'JDG': 'JDG',
    'RUTH': 'RUT',
    'RUT': 'RUT',
    '1SAM': '1SA',
    '2SAM': '2SA',
    '1KGS': '1KI',
    '2KGS': '2KI',
    '1KI': '1KI',
    '2KI': '2KI',
    '1CHR': '1CH',
    '2CHR': '2CH',
    'EZRA': 'EZR',
    'EZR': 'EZR',
    'NEH': 'NEH',
    'ESTH': 'EST',
    'EST': 'EST',
    'JOB': 'JOB',
    'PS': 'PSA',
    'PSA': 'PSA',
    'PROV': 'PRO',
    'PRO': 'PRO',
    'ECCL': 'ECC',
    'ECC': 'ECC',
    'SONG': 'SNG',
    'SNG': 'SNG',
    'ISA': 'ISA',
    'JER': 'JER',
    'LAM': 'LAM',
    'EZEK': 'EZK',
    'EZK': 'EZK',
    'DAN': 'DAN',
    'HOS': 'HOS',
    'JOEL': 'JOL',
    'JOL': 'JOL',
    'AMOS': 'AMO',
    'AMO': 'AMO',
    'OBAD': 'OBA',
    'OBA': 'OBA',
    'JONAH': 'JON',
    'JON': 'JON',
    'MIC': 'MIC',
    'NAH': 'NAM',
    'NAM': 'NAM',
    'HAB': 'HAB',
    'ZEPH': 'ZEP',
    'ZEP': 'ZEP',
    'HAG': 'HAG',
    'ZECH': 'ZEC',
    'ZEC': 'ZEC',
    'MAL': 'MAL',
    'MATT': 'MAT',
    'MAT': 'MAT',
    'MARK': 'MRK',
    'MRK': 'MRK',
    'LUKE': 'LUK',
    'LUK': 'LUK',
    'JOHN': 'JHN',
    'JHN': 'JHN',
    'ACTS': 'ACT',
    'ACT': 'ACT',
    'ROM': 'ROM',
    '1COR': '1CO',
    '2COR': '2CO',
    'GAL': 'GAL',
    'EPH': 'EPH',
    'PHIL': 'PHP',
    'PHP': 'PHP',
    'COL': 'COL',
    '1THESS': '1TH',
    '2THESS': '2TH',
    '1TIM': '1TI',
    '2TIM': '2TI',
    'TITUS': 'TIT',
    'TIT': 'TIT',
    'PHLM': 'PHM',
    'PHILEM': 'PHM',
    'HEB': 'HEB',
    'JAS': 'JAS',
    '1PET': '1PE',
    '2PET': '2PE',
    '1JOHN': '1JN',
    '2JOHN': '2JN',
    '3JOHN': '3JN',
    'JUDE': 'JUD',
    'JUD': 'JUD',
    'REV': 'REV',
  };

  return structuredBookIdMap[normalized.toUpperCase()];
}

/// Public helper to map book id to human name (used by the viewer title).
String bookIdToName(String bookId) {
  final normalizedId = bookId.trim().toUpperCase();
  final mapped = _canonicalBookNameOrNull(normalizedId);
  if (mapped != null) return mapped;

  final normalizedStructured =
      _normalizeStructuredBookId(normalizedId) ?? normalizedId;
  final normalizedMapped = _canonicalBookNameOrNull(normalizedStructured);
  if (normalizedMapped != null) return normalizedMapped;

  final prettified = _prettifyFallbackBookId(normalizedStructured);

  return prettified.isEmpty ? normalizedId : prettified;
}

String _prettifyFallbackBookId(String rawValue) {
  final buffer = StringBuffer();
  for (var index = 0; index < rawValue.length; index++) {
    final char = rawValue[index];
    final previous = index > 0 ? rawValue[index - 1] : '';

    if (char == '_') {
      buffer.write(' ');
      continue;
    }

    final isDigit = RegExp(r'\d').hasMatch(char);
    final previousIsLetter =
        previous.isNotEmpty && RegExp(r'[A-Za-z]').hasMatch(previous);
    if (isDigit && previousIsLetter) {
      buffer.write(' ');
    }

    buffer.write(char);
  }

  return buffer.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
}

BibleBookType getBookType(String bookId) {
  // This is a simplified list. You can expand it.
  const newTestamentIds = {
    'MAT',
    'MRK',
    'LUK',
    'JHN',
    'ACT',
    'ROM',
    '1CO',
    '2CO',
    'GAL',
    'EPH',
    'PHP',
    'COL',
    '1TH',
    '2TH',
    '1TI',
    '2TI',
    'TIT',
    'PHM',
    'HEB',
    'JAS',
    '1PE',
    '2PE',
    '1JN',
    '2JN',
    '3JN',
    'JUD',
    'REV',
  };
  return newTestamentIds.contains(bookId.toUpperCase())
      ? BibleBookType.newTestament
      : BibleBookType.oldTestament;
}
