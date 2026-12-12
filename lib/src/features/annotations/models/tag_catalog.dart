import 'package:basic_bible/src/features/annotations/models/user_annotations.dart';

/// Tidies a tag the user typed: trims it and collapses inner runs of
/// whitespace, so `"  christian   living "` becomes `"christian living"`.
/// Returns an empty string for blank input.
String normalizeTag(String raw) => raw.trim().replaceAll(RegExp(r'\s+'), ' ');

/// Every tag already used on the user's notes (or memory verses), with how
/// many items use it.
///
/// Feeds the tag field's autocomplete in the note editor and the memory
/// verse editor, and the Tags filter on the Notes screen. Tags are matched case-insensitively throughout:
/// typing `"Christian Living"` when `"christian living"` already exists
/// reuses the existing spelling ([canonicalize]) instead of creating a
/// near-duplicate that would split the filter in two.
class TagCatalog {
  TagCatalog._(this._usage, this._byKey);

  factory TagCatalog.fromAnnotations(Iterable<UserAnnotation> annotations) =>
      TagCatalog.fromTagLists(annotations.map((a) => a.labels));

  /// A catalog of the tags on any tagged items, one tag list per item.
  ///
  /// The first spelling seen wins, so pass the lists whose spelling should
  /// be kept first (memory verses pass their own tags before note tags).
  factory TagCatalog.fromTagLists(Iterable<Iterable<String>> tagLists) {
    final usage = <String, int>{};
    final byKey = <String, String>{};
    for (final labels in tagLists) {
      // An item listing the same tag twice still counts once.
      final seenOnThisItem = <String>{};
      for (final label in labels) {
        final tag = normalizeTag(label);
        if (tag.isEmpty) continue;
        final key = tag.toLowerCase();
        if (!seenOnThisItem.add(key)) continue;
        // The first spelling seen wins; later case variants fold into it.
        final canonical = byKey.putIfAbsent(key, () => tag);
        usage[canonical] = (usage[canonical] ?? 0) + 1;
      }
    }
    return TagCatalog._(usage, byKey);
  }

  static final empty = TagCatalog._(const {}, const {});

  final Map<String, int> _usage;
  final Map<String, String> _byKey;

  bool get isEmpty => _usage.isEmpty;

  /// All known tags, sorted alphabetically (case-insensitive).
  List<String> get tags =>
      _usage.keys.toList()..sort((a, b) => _compareIgnoringCase(a, b));

  /// How many notes use [tag] (case-insensitive), or 0 if it is unknown.
  int usageOf(String tag) =>
      _usage[_byKey[normalizeTag(tag).toLowerCase()]] ?? 0;

  /// The existing spelling of [tag] if one is known, otherwise [tag]
  /// normalized.
  String canonicalize(String tag) {
    final normalized = normalizeTag(tag);
    return _byKey[normalized.toLowerCase()] ?? normalized;
  }

  /// Tags to offer for [query], best match first, leaving out [exclude]
  /// (the tags already on the note, compared case-insensitively).
  ///
  /// Ranking: tags that start with the query, then tags with a word that
  /// starts with it, then any other tag containing it. Within each group the
  /// most used tags come first, then alphabetical. An empty query lists every
  /// tag by usage, so the field can show suggestions as soon as it is focused.
  List<String> suggestionsFor(
    String query, {
    Iterable<String> exclude = const [],
    int limit = 8,
  }) {
    final needle = normalizeTag(query).toLowerCase();
    final excluded = {
      for (final tag in exclude) normalizeTag(tag).toLowerCase(),
    };

    final ranked = <({String tag, int rank})>[];
    for (final tag in _usage.keys) {
      final key = tag.toLowerCase();
      if (excluded.contains(key)) continue;
      final rank = _matchRank(key, needle);
      if (rank != null) ranked.add((tag: tag, rank: rank));
    }

    ranked.sort((a, b) {
      final byRank = a.rank.compareTo(b.rank);
      if (byRank != 0) return byRank;
      final byUsage = _usage[b.tag]!.compareTo(_usage[a.tag]!);
      if (byUsage != 0) return byUsage;
      return _compareIgnoringCase(a.tag, b.tag);
    });
    return [for (final entry in ranked.take(limit)) entry.tag];
  }

  /// 0 = prefix, 1 = word prefix, 2 = substring, null = no match.
  static int? _matchRank(String key, String needle) {
    if (needle.isEmpty || key.startsWith(needle)) return 0;
    final index = key.indexOf(needle);
    if (index < 0) return null;
    // Word prefix: the match follows a separator ("living" starts a word in
    // "christian living", "iving" does not).
    for (var i = index; i >= 0; i = key.indexOf(needle, i + 1)) {
      if (_wordSeparator.hasMatch(key[i - 1])) return 1;
    }
    return 2;
  }

  static final _wordSeparator = RegExp(r'[\s\-_/.,:;&+()]');

  static int _compareIgnoringCase(String a, String b) {
    final byLower = a.toLowerCase().compareTo(b.toLowerCase());
    return byLower != 0 ? byLower : a.compareTo(b);
  }
}
