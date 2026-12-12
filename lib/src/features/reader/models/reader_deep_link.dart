import 'package:basic_bible/src/models/bible_models.dart';
import 'package:basic_bible/src/utils/reference_utils.dart';
import 'package:equatable/equatable.dart';

/// URL scheme registered on Android and iOS (#40).
const String kReaderLinkScheme = 'basicbible';

/// The web app, where shared links point (served by `deploy_web.yml`). The
/// web page offers to open the link in the app on phones (see
/// `web/index.html`), and on Android the app claims these links itself
/// (`AndroidManifest.xml`). Build with `--dart-define=SHARE_WEB_ORIGIN=...` to
/// point somewhere else; links to Basic Bible's own site are still understood
/// when opened.
const String kReaderWebOrigin = String.fromEnvironment(
  'SHARE_WEB_ORIGIN',
  defaultValue: 'https://bible.fromgravelhill.ca',
);

/// A link that opens the reader at a book/chapter (and optionally a verse
/// or group of verses), optionally in a specific translation (#40).
///
/// Accepted forms (book = ID like `JHN` or a name/abbreviation like `John`):
///   basicbible://bible/JHN/3/16?translation=kjv
///   /bible/John/3            (web path, or what Android/iOS hand Flutter)
///   /JHN/3/16                (custom-scheme link after the OS drops the host)
///   /bible/JHN.3.16          (single dotted segment)
///   https://bible.fromgravelhill.ca/bible/MRK/13/11-12?t=kjv  (shared website link)
/// `t=` is accepted as a short form of `translation=`.
///
/// The verse part may name several verses, all emphasised when the link
/// opens: `11-12` (a passage), `3,5,7-9` (a shared selection), `31-2:3`
/// (a passage into the next chapter) or `16,4:1` (an item in a later
/// chapter). Items count from the link's chapter unless they give their own.
class ReaderDeepLink extends Equatable {
  const ReaderDeepLink({
    required this.reference,
    this.translationId,
    this.focus,
  });

  /// A link to a group of verses (any order), e.g. a reader selection being
  /// shared. Opens at the earliest verse and emphasises all of them. Only
  /// verses in the first given verse's book are included; null when [verses]
  /// names no verse.
  static ReaderDeepLink? forVerses(
    Iterable<BibleReference> verses, {
    String? translationId,
  }) {
    final focus = VerseFocus.fromVerses(verses);
    if (focus == null) return null;
    return ReaderDeepLink(
      reference: focus.start,
      translationId: translationId,
      focus: focus.isSingleVerse ? null : focus,
    );
  }

  final BibleReference reference;
  final String? translationId;

  /// Every verse to emphasise, when the link names more than [reference]
  /// alone. Starts at [reference].
  final VerseFocus? focus;

  List<String> get _pathSegments => [
    reference.bookId,
    '${reference.chapter}',
    if (focus != null)
      _formatVerseSpec(focus!, reference.chapter)
    else if (reference.verse != null)
      '${reference.verse}',
  ];

  /// Canonical shareable link, e.g. for Markdown notes.
  Uri toUri() => Uri(
    scheme: kReaderLinkScheme,
    host: 'bible',
    pathSegments: _pathSegments,
    queryParameters: translationId == null
        ? null
        : {'translation': translationId},
  );

  /// The same link on the website ([origin], default [kReaderWebOrigin]),
  /// e.g. `https://bible.fromgravelhill.ca/bible/MRK/13/11-12?t=kjv`: it opens in
  /// any browser, and offers the app to people who have it.
  Uri toWebUri({String origin = kReaderWebOrigin}) {
    final base = Uri.parse(origin);
    return base.replace(
      pathSegments: [
        ...base.pathSegments.where((s) => s.isNotEmpty),
        'bible',
        ..._pathSegments,
      ],
      queryParameters: translationId == null ? null : {'t': translationId},
    );
  }

  /// Parses [uri], or returns null when it isn't a reader link. Only paths
  /// whose first segment is a real book and second a chapter number qualify,
  /// so app routes such as `/home/notes` never match.
  static ReaderDeepLink? tryParse(Uri uri) {
    var segments = [
      // A full custom-scheme URI keeps "bible" as the host.
      if (uri.scheme == kReaderLinkScheme && uri.host.isNotEmpty) uri.host,
      ...uri.pathSegments.where((s) => s.isNotEmpty),
    ].map(Uri.decodeComponent).toList();

    if (segments.isNotEmpty &&
        const {'bible', 'read'}.contains(segments.first.toLowerCase())) {
      segments = segments.sublist(1);
    }
    if (segments.length == 1 && segments.single.contains('.')) {
      segments = segments.single.split('.');
    }
    if (segments.length < 2 || segments.length > 3) return null;

    final bookId = resolveBookIdFromName(segments[0]);
    final chapter = int.tryParse(segments[1]);
    if (bookId == null || chapter == null || chapter < 1) return null;
    VerseFocus? focus;
    if (segments.length == 3) {
      focus = _parseVerseSpec(bookId, chapter, segments[2]);
      if (focus == null) return null;
    }

    final translation =
        (uri.queryParameters['translation'] ?? uri.queryParameters['t'])
            ?.trim()
            .toLowerCase();
    return ReaderDeepLink(
      reference:
          focus?.start ?? BibleReference(bookId: bookId, chapter: chapter),
      translationId: translation == null || translation.isEmpty
          ? null
          : translation,
      focus: focus == null || focus.isSingleVerse ? null : focus,
    );
  }

  @override
  List<Object?> get props => [reference, translationId, focus];
}

/// One verse-spec item: `v`, `v-w`, `v-c:w`, optionally prefixed `c:`.
/// Numbers are capped at three digits (no book has more than 150 chapters or
/// a chapter more than 176 verses), so `int.parse` below can never overflow
/// and throw on a mangled link.
final _verseSpecItem = RegExp(
  r'^(?:(\d{1,3}):)?(\d{1,3})(?:-(?:(\d{1,3}):)?(\d{1,3}))?$',
);

/// Upper bound on items in one link, so a hostile link can't build a huge
/// focus.
const _maxVerseSpecItems = 50;

/// Parses the verse part of a link (see [ReaderDeepLink]); null when it is
/// malformed (zero, backwards ranges, junk).
VerseFocus? _parseVerseSpec(String bookId, int chapter, String spec) {
  final items = spec.split(',').map((item) => item.trim()).toList();
  if (items.isEmpty || items.length > _maxVerseSpecItems) return null;
  final ranges = <BibleReferenceRange>[];
  for (final item in items) {
    final match = _verseSpecItem.firstMatch(item);
    if (match == null) return null;
    int? number(int group) {
      final digits = match.group(group);
      return digits == null ? null : int.parse(digits);
    }

    final startChapter = number(1) ?? chapter;
    final startVerse = number(2)!;
    final endChapter = number(3) ?? startChapter;
    final endVerse = number(4) ?? startVerse;
    if (startChapter < 1 || startVerse < 1 || endVerse < 1) return null;
    if (endChapter < startChapter ||
        (endChapter == startChapter && endVerse < startVerse)) {
      return null;
    }
    ranges.add(
      BibleReferenceRange(
        start: BibleReference(
          bookId: bookId,
          chapter: startChapter,
          verse: startVerse,
        ),
        endChapter: endChapter == startChapter ? null : endChapter,
        endVerse: endChapter == startChapter && endVerse == startVerse
            ? null
            : endVerse,
      ),
    );
  }
  ranges.sort(
    (a, b) => a.start.chapter != b.start.chapter
        ? a.start.chapter.compareTo(b.start.chapter)
        : a.start.verse!.compareTo(b.start.verse!),
  );
  return VerseFocus(ranges);
}

/// The verse part of a link for [focus], counted from [chapter].
String _formatVerseSpec(VerseFocus focus, int chapter) {
  final items = <String>[];
  for (final range in focus.ranges) {
    final start = range.start;
    final head = start.chapter == chapter
        ? '${start.verse}'
        : '${start.chapter}:${start.verse}';
    if (range.isSingleVerse) {
      items.add(head);
    } else if (range.endChapter != start.chapter) {
      items.add('$head-${range.endChapter}:${range.endVerse ?? 1}');
    } else {
      items.add('$head-${range.endVerse}');
    }
  }
  return items.join(',');
}
