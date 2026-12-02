import 'package:basic_bible/src/features/sync/models/lww.dart';

enum HymnLibraryEntryKind { repository, imported }

/// One book on the user's hymn book list, as synced between devices.
///
/// Repository books are synced by reference only ([repoUrl] + id); the
/// other device downloads them from the repository. Imported books carry
/// [contentFileId], their own file in the user's Drive, only when the user
/// turned on syncing imported files.
class HymnLibraryEntry implements LwwRecord {
  const HymnLibraryEntry({
    required this.id,
    required this.kind,
    required this.title,
    required this.updatedAt,
    this.shortTitle,
    this.repoId,
    this.repoUrl,
    this.sha256,
    this.contentFileId,
    this.removed = false,
  });

  /// The installed id: `<repoId>/<entryId>` or `local/<slug>`.
  final String id;
  final HymnLibraryEntryKind kind;
  final String title;
  final String? shortTitle;
  final String? repoId;
  final String? repoUrl;

  /// Digest of an imported book's file, to notice when it was re-imported
  /// with different content.
  final String? sha256;
  final String? contentFileId;
  @override
  final bool removed;
  @override
  final int updatedAt;

  @override
  String get key => id;

  /// The id inside its repository (`entryId` of `<repoId>/<entryId>`).
  String? get repoEntryId => repoId != null && id.startsWith('$repoId/')
      ? id.substring(repoId!.length + 1)
      : null;

  /// The same entry under a new name. Both parts are set, so a null
  /// [shortTitle] means "no short title" rather than "unchanged".
  HymnLibraryEntry withName(String title, String? shortTitle) =>
      HymnLibraryEntry(
        id: id,
        kind: kind,
        title: title,
        shortTitle: shortTitle,
        repoId: repoId,
        repoUrl: repoUrl,
        sha256: sha256,
        contentFileId: contentFileId,
        removed: removed,
        updatedAt: updatedAt,
      );

  HymnLibraryEntry copyWith({
    String? sha256,
    String? contentFileId,
    bool clearContentFile = false,
    bool? removed,
    required int updatedAt,
  }) => HymnLibraryEntry(
    id: id,
    kind: kind,
    title: title,
    shortTitle: shortTitle,
    repoId: repoId,
    repoUrl: repoUrl,
    sha256: sha256 ?? this.sha256,
    contentFileId: clearContentFile
        ? null
        : contentFileId ?? this.contentFileId,
    removed: removed ?? this.removed,
    updatedAt: updatedAt,
  );

  @override
  Map<String, Object?> toJson() => {
    'id': id,
    'kind': kind.name,
    'title': title,
    'shortTitle': shortTitle,
    'repoId': repoId,
    'repoUrl': repoUrl,
    'sha256': sha256,
    'contentFileId': contentFileId,
    'removed': removed,
    'updatedAt': updatedAt,
  };

  static HymnLibraryEntry? tryFromJson(Object? json) {
    if (json is! Map) return null;
    final kind = HymnLibraryEntryKind.values
        .where((k) => k.name == json['kind'])
        .firstOrNull;
    final id = json['id'];
    final title = json['title'];
    final updatedAt = json['updatedAt'];
    if (kind == null ||
        id is! String ||
        id.isEmpty ||
        title is! String ||
        updatedAt is! int) {
      return null;
    }
    String? text(String key) =>
        json[key] is String ? json[key] as String : null;
    final entry = HymnLibraryEntry(
      id: id,
      kind: kind,
      title: title,
      shortTitle: text('shortTitle'),
      repoId: text('repoId'),
      repoUrl: text('repoUrl'),
      sha256: text('sha256'),
      contentFileId: text('contentFileId'),
      removed: json['removed'] == true,
      updatedAt: updatedAt,
    );
    // A repository book is unusable without its repository's address (the
    // repository service validates that address before using it).
    if (kind == HymnLibraryEntryKind.repository &&
        (entry.repoEntryId == null || entry.repoUrl == null)) {
      return null;
    }
    return entry;
  }
}
