/// Turns verse text into the words the memory game plays with.
///
/// Bible text is messier than it looks: the bundled KJV starts paragraphs
/// with "¶", ASV has stray "[" brackets, quotes are curly, dashes join words
/// ("LORD—and"), and Chinese has no spaces at all. Every token here is one
/// word with the punctuation around it attached, so the game never asks the
/// player to place a lone comma.
library;

/// One word of a passage.
class MemoryToken {
  const MemoryToken({
    required this.leading,
    required this.word,
    required this.trailing,
    required this.line,
    this.joinsNext = false,
  });

  /// Punctuation before the word, e.g. an opening quote.
  final String leading;

  /// The word itself, as printed ("LORD's").
  final String word;

  /// Punctuation after the word ("," or ".”").
  final String trailing;

  /// Index of the verse ([MemoryVerse.lines]) the word belongs to.
  final int line;

  /// No space before the next word (Chinese and Japanese text).
  final bool joinsNext;

  /// The word as printed with its punctuation.
  String get text => '$leading$word$trailing';

  /// What answers are compared on: lower case, curly quotes and accents
  /// folded, apostrophes and hyphens ignored.
  String get core => foldMemoryWord(word);

  /// The letter to type for this word in "Type it".
  String get firstLetter => core.isEmpty ? '' : core[0];

  @override
  String toString() => text;
}

/// A run of words played as one exercise: `tokens[start..end)`.
class MemoryChunk {
  const MemoryChunk(this.start, this.end);

  final int start;
  final int end;

  int get length => end - start;

  @override
  bool operator ==(Object other) =>
      other is MemoryChunk && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'MemoryChunk($start, $end)';
}

final _letterOrDigit = RegExp(r'[\p{L}\p{N}]', unicode: true);
final _unspacedScript = RegExp(
  r'[\p{Script=Han}\p{Script=Hiragana}\p{Script=Katakana}]',
  unicode: true,
);
final _whitespace = RegExp(r'\s+');

/// Characters that mark up the text rather than belong to it.
final _markup = RegExp(r'[¶\[\]]');

/// Dashes that join two words without spaces ("LORD—and").
final _joiningDash = RegExp(r'([—―–])(?=\S)');

/// Splits [lines] (one string per verse) into words.
List<MemoryToken> tokenizeMemoryLines(List<String> lines) {
  final tokens = <MemoryToken>[];
  for (var lineIndex = 0; lineIndex < lines.length; lineIndex++) {
    final cleaned = lines[lineIndex]
        .replaceAll(_markup, ' ')
        .replaceAllMapped(_joiningDash, (m) => '${m[1]} ')
        .trim();
    if (cleaned.isEmpty) continue;
    for (final piece in cleaned.split(_whitespace)) {
      if (_unspacedScript.hasMatch(piece)) {
        _addUnspaced(tokens, piece, lineIndex);
      } else {
        _addPiece(tokens, piece, lineIndex);
      }
    }
  }
  return tokens;
}

void _addPiece(List<MemoryToken> tokens, String piece, int line) {
  final chars = piece.runes.map(String.fromCharCode).toList();
  var first = 0;
  while (first < chars.length && !_letterOrDigit.hasMatch(chars[first])) {
    first++;
  }
  if (first == chars.length) {
    _attachPunctuation(tokens, piece);
    return;
  }
  var last = chars.length - 1;
  while (!_letterOrDigit.hasMatch(chars[last])) {
    last--;
  }
  tokens.add(
    MemoryToken(
      leading: chars.sublist(0, first).join(),
      word: chars.sublist(first, last + 1).join(),
      trailing: chars.sublist(last + 1).join(),
      line: line,
    ),
  );
}

/// Chinese or Japanese: every character is a word, punctuation attaches to
/// the character before it, and a run of Latin letters stays one word.
void _addUnspaced(List<MemoryToken> tokens, String piece, int line) {
  final pieceStart = tokens.length;
  final latin = StringBuffer();
  var leading = '';
  void flushLatin() {
    if (latin.isEmpty) return;
    _addPiece(tokens, latin.toString(), line);
    latin.clear();
  }

  for (final rune in piece.runes) {
    final char = String.fromCharCode(rune);
    if (_unspacedScript.hasMatch(char)) {
      flushLatin();
      tokens.add(
        MemoryToken(
          leading: leading,
          word: char,
          trailing: '',
          line: line,
          joinsNext: true,
        ),
      );
      leading = '';
    } else if (_letterOrDigit.hasMatch(char)) {
      if (latin.isEmpty && leading.isNotEmpty) {
        latin.write(leading);
        leading = '';
      }
      latin.write(char);
    } else if (latin.isNotEmpty) {
      latin.write(char); // punctuation after a Latin word
    } else if (tokens.length > pieceStart) {
      _attachPunctuation(tokens, char);
    } else {
      leading += char; // opening punctuation (「) before the first character
    }
  }
  flushLatin();
  if (leading.isNotEmpty) _attachPunctuation(tokens, leading);
  // The piece ends where the source had a space.
  if (tokens.length > pieceStart) {
    tokens.add(_withJoin(tokens.removeLast(), false));
  }
}

MemoryToken _withJoin(MemoryToken token, bool joinsNext) => MemoryToken(
  leading: token.leading,
  word: token.word,
  trailing: token.trailing,
  line: token.line,
  joinsNext: joinsNext,
);

void _attachPunctuation(List<MemoryToken> tokens, String punctuation) {
  if (tokens.isEmpty) return; // leading stray punctuation: drop it
  final last = tokens.removeLast();
  tokens.add(
    MemoryToken(
      leading: last.leading,
      word: last.word,
      trailing: last.joinsNext
          ? '${last.trailing}$punctuation'
          : '${last.trailing} $punctuation'.replaceAll('  ', ' '),
      line: last.line,
      joinsNext: last.joinsNext,
    ),
  );
}

/// Whether "Type it" can be played: every word must have a first letter
/// the keyboard can type directly, which rules out Chinese and Japanese
/// (typed through an input method, not letter by letter).
bool memoryTextSupportsTyping(List<MemoryToken> tokens) =>
    tokens.isNotEmpty && !tokens.any((t) => _unspacedScript.hasMatch(t.word));

/// Lays [tokens] out as text, the way the passage reads.
String joinMemoryTokens(Iterable<MemoryToken> tokens) {
  final buffer = StringBuffer();
  MemoryToken? previous;
  for (final token in tokens) {
    if (previous != null && !previous.joinsNext) buffer.write(' ');
    buffer.write(token.text);
    previous = token;
  }
  return buffer.toString();
}

const _folds = {
  'à': 'a',
  'á': 'a',
  'â': 'a',
  'ã': 'a',
  'ä': 'a',
  'å': 'a',
  'æ': 'ae',
  'ç': 'c',
  'è': 'e',
  'é': 'e',
  'ê': 'e',
  'ë': 'e',
  'ì': 'i',
  'í': 'i',
  'î': 'i',
  'ï': 'i',
  'ñ': 'n',
  'ò': 'o',
  'ó': 'o',
  'ô': 'o',
  'õ': 'o',
  'ö': 'o',
  'ø': 'o',
  'œ': 'oe',
  'ù': 'u',
  'ú': 'u',
  'û': 'u',
  'ü': 'u',
  'ý': 'y',
  'ÿ': 'y',
  'ß': 'ss',
};

/// [word] as compared by the game: "LORD’s" and "Lord's" are the same
/// answer, and "é" can be typed as "e".
String foldMemoryWord(String word) {
  final buffer = StringBuffer();
  for (final rune in word.toLowerCase().runes) {
    final char = String.fromCharCode(rune);
    if (char == "'" || char == '’' || char == '‘' || char == '-') continue;
    buffer.write(_folds[char] ?? char);
  }
  return buffer.toString();
}

/// The start of [word] as written that covers the first [foldedLength]
/// characters of its folded form: what to show of a word while it is
/// being typed ("Whoso" for "whoso" typed of "Whosoever").
String memoryWordPrefix(String word, int foldedLength) {
  if (foldedLength <= 0) return '';
  final buffer = StringBuffer();
  var folded = 0;
  for (final rune in word.runes) {
    if (folded >= foldedLength) break;
    final char = String.fromCharCode(rune);
    buffer.write(char);
    folded += foldMemoryWord(char).length;
  }
  return buffer.toString();
}

/// Splits a passage into pieces of at most [maxWords] words, one exercise
/// each. Pieces end at a verse end or after punctuation where possible, so
/// they read as phrases, and a short last piece joins the one before.
List<MemoryChunk> chunkMemoryTokens(List<MemoryToken> tokens, {int? maxWords}) {
  if (tokens.isEmpty) return const [];
  final unspaced = !memoryTextSupportsTyping(tokens);
  final max = maxWords ?? (unspaced ? 20 : 16);
  final min = (max / 2).ceil();
  final chunks = <MemoryChunk>[];
  var start = 0;
  var lastBreak = -1; // index after the last token ending in punctuation

  for (var i = 0; i < tokens.length; i++) {
    final length = i + 1 - start;
    final token = tokens[i];
    final endsVerse = i + 1 < tokens.length && tokens[i + 1].line != token.line;
    if (_endsPhrase(token)) lastBreak = i + 1;
    if (endsVerse && length >= min) {
      chunks.add(MemoryChunk(start, i + 1));
      start = i + 1;
      lastBreak = -1;
    } else if (length >= max) {
      final end = lastBreak > start + min - 1 ? lastBreak : i + 1;
      chunks.add(MemoryChunk(start, end));
      start = end;
      lastBreak = -1;
    }
  }
  if (start < tokens.length) chunks.add(MemoryChunk(start, tokens.length));

  // A tail of one to three words is no exercise; give it to the piece before.
  if (chunks.length > 1 && chunks.last.length < 4) {
    final tail = chunks.removeLast();
    final previous = chunks.removeLast();
    chunks.add(MemoryChunk(previous.start, tail.end));
  }
  return chunks;
}

bool _endsPhrase(MemoryToken token) =>
    token.trailing.contains(RegExp(r'[.,;:!?。，；：！？、]'));
