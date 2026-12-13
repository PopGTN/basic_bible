part of 'bible_viewer_tab.dart';

/// How a verse's spans look, from the reader display settings. Shared by the
/// reader text and the verse details sheet so the two always match.
class _SpanStyle {
  const _SpanStyle({
    required this.boldDivineName,
    required this.boldWordsOfJesus,
    required this.underlineProperNames,
    required this.highlightTaggedWords,
    required this.useSourceBoldStyling,
  });

  /// Reads the settings. [ref] is watched, so the text rebuilds when one
  /// changes.
  factory _SpanStyle.watch(WidgetRef ref) => _SpanStyle(
    boldDivineName: ref.watch(boldDivineNameProvider),
    boldWordsOfJesus: ref.watch(boldWordsOfJesusProvider),
    underlineProperNames: ref.watch(underlineProperNamesProvider),
    highlightTaggedWords: ref.watch(underlineWordMetadataProvider),
    useSourceBoldStyling: ref.watch(useSourceBoldStylingProvider),
  );

  final bool boldDivineName;
  final bool boldWordsOfJesus;
  final bool underlineProperNames;

  /// "Highlight Strong's Words": tagged words get the accent colour, medium
  /// weight and an underline.
  final bool highlightTaggedWords;
  final bool useSourceBoldStyling;

  /// Whether [span] is a word the source tags: with a Strong's number, or
  /// marked as a word (`<w>`) for its lemma or morphology.
  ///
  /// Decided from the metadata, not only the span kind: a tagged word inside
  /// the words of Jesus, a poetry line or a divine name keeps that kind but
  /// still carries its Strong's number.
  static bool isTaggedWord(BibleVerseSpan span) =>
      span.kind == BibleVerseSpanKind.word ||
      StrongsId.fromSpan(span).isNotEmpty;

  /// A span's [text] split into the space or line break in front of it
  /// (added by `_displaySpans`) and the rest. A tagged word's space is drawn
  /// as a plain span of its own, so it is not underlined and neighbouring
  /// tagged words read as separate words instead of one long underline.
  /// Other spans are not split.
  static (String space, String word) splitLeadingSpace(
    String text, {
    required bool tagged,
  }) {
    if (!tagged) return ('', text);
    final wordStart = text.length - text.trimLeft().length;
    return (text.substring(0, wordStart), text.substring(wordStart));
  }

  /// The colour of a span. [base] is the verse's text colour; its alpha
  /// (verse-focus dimming) carries over to red letters and tagged words.
  Color? color(
    BibleVerseSpanKind kind, {
    required bool tagged,
    required Color? base,
    required Color accent,
  }) {
    final alpha = base?.a ?? 1.0;
    if (kind == BibleVerseSpanKind.wordsOfJesus) {
      return Colors.red.shade700.withValues(alpha: alpha);
    }
    if (tagged && highlightTaggedWords) return accent.withValues(alpha: alpha);
    return base;
  }

  FontStyle fontStyle(BibleVerseSpanKind kind) {
    switch (kind) {
      case BibleVerseSpanKind.translatorAddition:
      case BibleVerseSpanKind.quote:
      case BibleVerseSpanKind.poetry:
      case BibleVerseSpanKind.selah:
      case BibleVerseSpanKind.emphasis:
      case BibleVerseSpanKind.italic:
      case BibleVerseSpanKind.foreignLanguage:
        return FontStyle.italic;
      default:
        return FontStyle.normal;
    }
  }

  FontWeight fontWeight(BibleVerseSpanKind kind, {required bool tagged}) {
    final taggedWeight = tagged && highlightTaggedWords
        ? FontWeight.w500
        : FontWeight.normal;
    switch (kind) {
      // Red letters keep their own weight setting.
      case BibleVerseSpanKind.wordsOfJesus:
        return boldWordsOfJesus ? FontWeight.w600 : FontWeight.normal;
      case BibleVerseSpanKind.divineNameTag:
        return boldDivineName ? FontWeight.w700 : taggedWeight;
      case BibleVerseSpanKind.acrosticHeading:
      case BibleVerseSpanKind.bold:
      case BibleVerseSpanKind.keyword:
        return useSourceBoldStyling ? FontWeight.w700 : FontWeight.normal;
      default:
        return taggedWeight;
    }
  }

  TextDecoration? decoration(BibleVerseSpanKind kind, {required bool tagged}) {
    if (tagged && highlightTaggedWords) return TextDecoration.underline;
    if (kind == BibleVerseSpanKind.properName && underlineProperNames) {
      return TextDecoration.underline;
    }
    return null;
  }

  /// The style of a span's text, without background.
  TextStyle textStyle(
    BibleVerseSpan span, {
    required Color? base,
    required Color accent,
  }) {
    final tagged = isTaggedWord(span);
    return TextStyle(
      color: color(span.kind, tagged: tagged, base: base, accent: accent),
      fontStyle: fontStyle(span.kind),
      fontWeight: fontWeight(span.kind, tagged: tagged),
      decoration: decoration(span.kind, tagged: tagged),
    );
  }
}
