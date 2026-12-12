import 'dart:convert';

import 'package:basic_bible/src/features/sync/models/lww.dart';
import 'package:basic_bible/src/models/bible_models.dart';
import 'package:basic_bible/src/utils/reference_utils.dart';

/// Version of the memory game's files in Drive (`memory_verses.sync`,
/// `memory_progress.sync`, `memory_activity.sync`). App versions that only
/// know an older one leave the files alone instead of rewriting them, so
/// raise it whenever older versions would lose something by rewriting.
///
/// - 1: first version.
const int memorySyncSchema = 1;

/// Most verses one memory passage can hold. A game session plays a handful
/// of short pieces; a whole chapter would not fit in one.
const int maxMemoryVerseLines = 10;

/// Longest text kept for one verse (characters).
const int maxMemoryLineLength = 2000;

/// One verse of a memory passage, with its text as it was when saved.
class MemoryVerseLine {
  const MemoryVerseLine({
    required this.chapter,
    required this.verse,
    required this.text,
  });

  final int chapter;
  final int verse;
  final String text;

  BibleReference referenceIn(String bookId) =>
      BibleReference(bookId: bookId, chapter: chapter, verse: verse);

  Map<String, Object?> toJson() => {'c': chapter, 'v': verse, 't': text};

  static MemoryVerseLine? tryFromJson(Object? json) {
    if (json case {
      'c': final int chapter,
      'v': final int verse,
      't': final String text,
    } when chapter > 0 && verse > 0 && text.trim().isNotEmpty) {
      return MemoryVerseLine(chapter: chapter, verse: verse, text: text);
    }
    return null;
  }

  @override
  bool operator ==(Object other) =>
      other is MemoryVerseLine &&
      other.chapter == chapter &&
      other.verse == verse &&
      other.text == text;

  @override
  int get hashCode => Object.hash(chapter, verse, text);
}

/// A passage the user is memorizing: one or more verses of one book, the
/// translation they learn it in, and their tags ("Comfort", "Psalms").
///
/// The verse text is a snapshot taken when the passage was saved, so the
/// game works offline and on devices that do not have that translation.
///
/// How well it is known is deliberately *not* here but in `MemoryProgress`:
/// practice changes it on every session, and as part of this record it
/// would let a game played on one device overwrite a tag edit made on
/// another.
///
/// A removed passage is kept as a hidden tombstone ([deleted] == true, with
/// its text dropped) for a while so the removal reaches the user's other
/// devices through sync.
class MemoryVerse implements LwwRecord {
  const MemoryVerse({
    required this.id,
    required this.bookId,
    required this.lines,
    required this.translationId,
    required this.createdAt,
    required this.updatedAt,
    this.translationName = '',
    this.tags = const [],
    this.deleted = false,
    this.unknownFields = const {},
  });

  final String id;
  final String bookId;

  /// In reading order. Empty only on a tombstone.
  final List<MemoryVerseLine> lines;
  final String translationId;

  /// Shown under the passage ("King James Version"); may be empty.
  final String translationName;
  final List<String> tags;

  /// Milliseconds since epoch. Orders the list (newest first).
  final int createdAt;

  /// Milliseconds since epoch of the last change, removal included.
  @override
  final int updatedAt;
  final bool deleted;

  /// Fields written by a newer app version, kept and written back as they
  /// are so this version never deletes data it does not understand.
  final Map<String, Object?> unknownFields;

  @override
  String get key => id;

  @override
  bool get removed => deleted;

  /// The whole passage as one text, verses separated by a space.
  String get text => lines.map((line) => line.text.trim()).join(' ');

  List<BibleReference> get references => [
    for (final line in lines) line.referenceIn(bookId),
  ];

  /// Same verses in the same translation (the text may differ slightly).
  bool samePassageAs(MemoryVerse other) =>
      other.bookId == bookId &&
      other.translationId == translationId &&
      other.lines.length == lines.length &&
      [
        for (var i = 0; i < lines.length; i++)
          other.lines[i].chapter == lines[i].chapter &&
              other.lines[i].verse == lines[i].verse,
      ].every((same) => same);

  /// Whether any of [tags] is on this passage (case-insensitive). An empty
  /// filter matches every passage.
  bool hasAnyTag(Iterable<String> filter) {
    final wanted = {for (final tag in filter) tag.toLowerCase()};
    if (wanted.isEmpty) return true;
    return tags.any((tag) => wanted.contains(tag.toLowerCase()));
  }

  MemoryVerse copyWith({
    List<String>? tags,
    List<MemoryVerseLine>? lines,
    bool? deleted,
    required int updatedAt,
  }) => MemoryVerse(
    id: id,
    bookId: bookId,
    lines: lines ?? this.lines,
    translationId: translationId,
    translationName: translationName,
    tags: tags ?? this.tags,
    createdAt: createdAt,
    updatedAt: updatedAt,
    deleted: deleted ?? this.deleted,
    unknownFields: unknownFields,
  );

  /// The hidden record that tells other devices this passage was removed:
  /// no text or tags, just enough to win the merge.
  MemoryVerse tombstone(int now) => MemoryVerse(
    id: id,
    bookId: bookId,
    lines: const [],
    translationId: translationId,
    createdAt: createdAt,
    updatedAt: now,
    deleted: true,
    unknownFields: unknownFields,
  );

  static const _knownKeys = {
    'id',
    'book',
    'lines',
    'translation',
    'translationName',
    'tags',
    'createdAt',
    'updatedAt',
    'deleted',
  };

  /// Fixed key order, so equal passages always encode to the same text.
  @override
  Map<String, Object?> toJson() => {
    'id': id,
    'book': bookId,
    'lines': [for (final line in lines) line.toJson()],
    'translation': translationId,
    if (translationName.isNotEmpty) 'translationName': translationName,
    if (tags.isNotEmpty) 'tags': tags,
    'createdAt': createdAt,
    'updatedAt': updatedAt,
    'deleted': deleted,
    for (final key in unknownFields.keys.toList()..sort())
      key: unknownFields[key],
  };

  String toJsonString() => jsonEncode(toJson());

  /// Returns null for anything that is not a usable passage, so one damaged
  /// record never costs the user the rest of the list.
  static MemoryVerse? tryFromJson(Object? json) {
    if (json is! Map) return null;
    final id = json['id'];
    final bookId = json['book'];
    final translationId = json['translation'];
    final createdAt = json['createdAt'];
    if (id is! String || id.isEmpty) return null;
    if (bookId is! String || bookId.isEmpty) return null;
    if (translationId is! String || createdAt is! int) return null;
    final deleted = json['deleted'] == true;
    final rawLines = json['lines'];
    final lines = <MemoryVerseLine>[
      if (rawLines is List)
        for (final entry in rawLines)
          if (MemoryVerseLine.tryFromJson(entry) case final line?) line,
    ];
    if (!deleted && lines.isEmpty) return null;
    final rawTags = json['tags'];
    final translationName = json['translationName'];
    final updatedAt = json['updatedAt'];
    return MemoryVerse(
      id: id,
      bookId: bookId,
      lines: List.unmodifiable(lines),
      translationId: translationId,
      translationName: translationName is String ? translationName : '',
      tags: List.unmodifiable([
        if (rawTags is List)
          for (final tag in rawTags)
            if (tag is String && tag.trim().isNotEmpty) tag,
      ]),
      createdAt: createdAt,
      updatedAt: updatedAt is int ? updatedAt : createdAt,
      deleted: deleted,
      unknownFields: {
        for (final MapEntry(:key, :value) in json.entries)
          if (key is String && !_knownKeys.contains(key)) key: value,
      },
    );
  }

  static MemoryVerse? tryParse(String raw) {
    try {
      return tryFromJson(jsonDecode(raw));
    } catch (_) {
      return null;
    }
  }

  @override
  bool operator ==(Object other) =>
      other is MemoryVerse &&
      jsonEncode(other.toJson()) == jsonEncode(toJson());

  @override
  int get hashCode => Object.hash(id, updatedAt, deleted);
}

/// Newest first; the id breaks ties so every device shows the same order.
int compareMemoryVerses(MemoryVerse a, MemoryVerse b) {
  final byTime = b.createdAt.compareTo(a.createdAt);
  return byTime != 0 ? byTime : a.id.compareTo(b.id);
}

/// "John 3:16–18", "John 3:16, 18" or "John 3:36; 4:1–2" for [lines]
/// (in reading order), with [bookName] already in the app's naming style.
String memoryPassageLabel(String bookName, List<MemoryVerseLine> lines) {
  if (lines.isEmpty) return bookName;
  final groups = <({int chapter, int first, int last})>[];
  for (final line in lines) {
    final last = groups.isEmpty ? null : groups.last;
    if (last != null &&
        last.chapter == line.chapter &&
        line.verse == last.last + 1) {
      groups[groups.length - 1] = (
        chapter: last.chapter,
        first: last.first,
        last: line.verse,
      );
    } else {
      groups.add((chapter: line.chapter, first: line.verse, last: line.verse));
    }
  }
  final buffer = StringBuffer('$bookName ');
  int? chapter;
  for (final group in groups) {
    final verses = group.first == group.last
        ? '${group.first}'
        : '${group.first}–${group.last}';
    if (chapter == null) {
      buffer.write('${group.chapter}:$verses');
    } else if (group.chapter == chapter) {
      buffer.write(', $verses');
    } else {
      buffer.write('; ${group.chapter}:$verses');
    }
    chapter = group.chapter;
  }
  return buffer.toString();
}

/// [memoryPassageLabel] with the book named as the app names it; pass the
/// translation's [books] when available.
String memoryVerseLabel(
  MemoryVerse verse, {
  List<BibleBook> books = const [],
}) => memoryPassageLabel(
  displayBookNameForReference(books, verse.bookId),
  verse.lines,
);
