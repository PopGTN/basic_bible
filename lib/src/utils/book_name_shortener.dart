/// Shortens a Bible translation's own book name to just the book's name, for
/// the reference bar and reference screen: "The Song of Solomon" → "Solomon",
/// "The First Epistle of Paul the Apostle to the Corinthians" →
/// "1 Corinthians", "Das Evangelium nach Matthäus" → "Matthäus".
///
/// Only words around the name are removed; the name itself keeps the file's
/// spelling. Names no rule recognises are returned unchanged.
String shortenBookName(String name) {
  var text = name.trim().replaceAll(_whitespace, ' ');
  if (text.isEmpty) return name;

  // "Ecclesiastes; or, the Preacher", "The First Book of Samuel otherwise
  // called the First Book of the Kings": keep what comes first.
  text = text.split(_alternativeTitle).first.trim();
  // "The First Book of Moses, called Genesis" → "Genesis".
  final called = _calledName.firstMatch(text);
  if (called != null) text = called.group(1)!.trim();

  for (final rule in _rules) {
    final match = rule.pattern.firstMatch(text);
    if (match == null) continue;
    final ordinal = rule.hasOrdinal ? _ordinal(match.namedGroup('n')) : null;
    final rest = _stripArticle(match.namedGroup('name')!.trim());
    if (rest.length < 2) continue;
    text = ordinal == null ? rest : '$ordinal $rest';
    break;
  }
  text = _stripArticle(text);
  return text.length >= 2 ? text : name.trim();
}

// Compiled once (top-level finals are lazy): results are cached per book by
// the caller, but this still runs for every book of each opened translation.
final _whitespace = RegExp(r'\s+');
final _alternativeTitle = RegExp(r'\s*[;(]|,\s*or\b|\s+otherwise\b');
final _calledName = RegExp(
  r',?\s+(?:called|commonly called|genannt|appelé|llamado)\s+(.+)$',
  caseSensitive: false,
);
final _leadingArticle = RegExp(
  r'^(?:The|Das|Der|Die|Le|La|Les|El|Los|Las)\s+(.{2,})$',
  caseSensitive: false,
);
final _digit = RegExp(r'^[1-5]$');

class _Rule {
  _Rule(String pattern)
    : pattern = RegExp(pattern, caseSensitive: false, unicode: true),
      hasOrdinal = pattern.contains('(?<n>');
  final RegExp pattern;

  /// [RegExpMatch.namedGroup] throws for a group the pattern doesn't have.
  final bool hasOrdinal;
}

const _n =
    r'(?:(?<n>First|Second|Third|Fourth|Fifth|1st|2nd|3rd|[1-5]'
    r'|Premi[eè]re?|Deuxi[eè]me|Seconde?|Troisi[eè]me'
    r'|Primer[oa]?|Segund[oa]|Tercer[oa]?'
    r'|Erste[rns]?|Zweite[rns]?|Dritte[rns]?|Vierte[rns]?|F[uü]nfte[rns]?)\s+)?';

final _rules = [
  // English
  _Rule(r'^(?:The\s+)?Song\s+of\s+(?<name>Solomon)$'),
  _Rule(
    '^(?:The\\s+)?$_n(?:General\\s+)?Epistle\\s+(?:General\\s+)?of\\s+'
    r'(?:Paul\s+(?:the\s+Apostle\s+)?to\s+(?:the\s+)?|St\.?\s+|Saint\s+)?'
    r'(?<name>.+)$',
  ),
  _Rule(
    r'^(?:The\s+)?(?:Holy\s+)?Gospel\s+(?:according\s+to|of)\s+'
    r'(?:St\.?\s+|Saint\s+)?(?<name>.+)$',
  ),
  _Rule(
    '^(?:The\\s+)?$_n'
    r'Book\s+of\s+(?:the\s+)?(?:Prophet\s+)?(?<name>.+)$',
  ),
  _Rule(r'^(?:The\s+)?(?<name>Acts)\s+of\s+the\s+Apostles$'),
  _Rule(r'^(?:The\s+)?(?<name>Revelation|Apocalypse)\b.*$'),
  _Rule(r'^(?:The\s+)?(?<name>Lamentations)\s+of\s+.+$'),
  // French
  _Rule(
    r"^(?:L[ae]\s+|L’|L')?(?:Saint\s+)?[ÉE]vangile\s+selon\s+"
    r'(?:saint\s+)?(?<name>.+)$',
  ),
  _Rule(
    '^$_n[ÉE]p[iî]tre\\s+(?:de\\s+(?:saint\\s+)?Paul(?:\\s+ap[oô]tre)?\\s+)?'
    r"(?:aux|au|à|de|d’|d')\s*(?<name>.+)$",
  ),
  _Rule(
    r'^(?:Le\s+)?' + _n + r"Livre\s+(?:des?|du|de\s+la|d’|d')\s*(?<name>.+)$",
  ),
  // Spanish
  _Rule(
    r'^(?:El\s+)?(?:Santo\s+)?Evangelio\s+(?:seg[uú]n|de)\s+'
    r'(?:San\s+|Santo\s+)?(?<name>.+)$',
  ),
  _Rule(
    '^$_n(?:Carta|Ep[ií]stola)\\s+(?:del\\s+ap[oó]stol\\s+)?(?:San\\s+)?'
    r'(?:Pablo\s+)?(?:a\s+los\s+|a\s+|de\s+(?:San\s+)?)(?<name>.+)$',
  ),
  _Rule(
    r'^(?:El\s+)?' + _n + r'Libro\s+(?:de\s+los|de\s+la|del|de)\s+(?<name>.+)$',
  ),
  // German
  _Rule(r'^(?:Das\s+)?(?:Heilige\s+)?Evangelium\s+nach\s+(?<name>.+)$'),
  _Rule(
    '^(?:Der\\s+)?${_n}Brief\\s+(?:des\\s+(?:Apostels\\s+)?Paulus\\s+)?'
    r'(?:an\s+(?:die|den)\s+|des\s+|an\s+)(?<name>.+)$',
  ),
  _Rule(r'^(?:Das\s+)?' + _n + r'Buch\s+(?:der\s+|des\s+)?(?<name>.+)$'),
];

String _stripArticle(String text) {
  final match = _leadingArticle.firstMatch(text);
  return match?.group(1) ?? text;
}

String? _ordinal(String? word) {
  if (word == null) return null;
  final w = word.toLowerCase();
  if (_digit.hasMatch(w)) return w;
  if (w.startsWith('fir') ||
      w == '1st' ||
      w.startsWith('prem') ||
      w.startsWith('prim') ||
      w.startsWith('erst')) {
    return '1';
  }
  if (w.startsWith('sec') ||
      w == '2nd' ||
      w.startsWith('deux') ||
      w.startsWith('seg') ||
      w.startsWith('zwei')) {
    return '2';
  }
  if (w.startsWith('thi') ||
      w == '3rd' ||
      w.startsWith('trois') ||
      w.startsWith('terc') ||
      w.startsWith('drit')) {
    return '3';
  }
  if (w.startsWith('fourth') || w.startsWith('vier')) return '4';
  if (w.startsWith('fifth') || w.startsWith('fünf') || w.startsWith('funf')) {
    return '5';
  }
  return null;
}
