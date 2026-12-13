part of 'bible_viewer_tab.dart';

/// What some of a paragraph's spans stand for, recorded while its text is
/// built (see `_buildVerseContentSpans`) and handed to [_ReaderParagraphText]:
/// - [verseTaps]: the verse a text span belongs to, whose tap recognizer the
///   paragraph runs when the span is tapped (document mode).
/// - [inlineTargets]: a word that can be looked up (a Strong's word), opened
///   by a long press or right-click on it.
class _ParagraphSpans {
  final Map<InlineSpan, TapGestureRecognizer> verseTaps =
      Map<InlineSpan, TapGestureRecognizer>.identity();
  final Map<InlineSpan, ReaderInlineTarget> inlineTargets =
      Map<InlineSpan, ReaderInlineTarget>.identity();
}

/// What one span of a paragraph does when pressed.
class _SpanRole {
  const _SpanRole({this.verseTap, this.target});

  final TapGestureRecognizer? verseTap;
  final ReaderInlineTarget? target;
}

/// The [RichText] of the reader's verse text, in both layouts: a verse card
/// in verse-list mode, a paragraph or poetry line in document mode. It
/// handles presses on its spans itself instead of giving the spans
/// recognizers.
///
/// Why: Flutter gives every text span that has a recognizer its own
/// accessibility node. Sources like the KJV split each verse into a span per
/// word (Strong's numbers), so a long paragraph (KJV Luke 1: verses 5-80)
/// became ~1,800 tappable word nodes. When an accessibility service is on
/// (TalkBack, and also password managers such as Bitwarden), Flutter updates
/// the nodes of every paragraph crossing the edge of the screen on every
/// frame and sends them to Android's main thread, which then fell behind
/// ("Skipped 30 frames"): scrolling such a chapter stuttered. Without
/// recognizers on the words, each verse's text is one node.
///
/// The paragraph runs Flutter's own hit test, and when it lands on a span:
/// - of a verse (document mode), it hands the pointer to that verse's tap
///   recognizer, as the span itself used to: tapping a word selects its
///   verse. (Verse cards handle taps with their own `InkWell`.)
/// - that is a lookup target, it also hands the pointer to its own long-press
///   and right-click recognizers, which open the target's sheet through
///   [lookup]. A quick tap still selects the verse; holding wins over the
///   tap once the long press is recognised.
///
/// The hand cursor and mouse hover (tooltips) come from the spans'
/// `mouseCursor` and `onEnter`/`onExit`, which add no accessibility nodes.
class _ReaderParagraphText extends RichText {
  _ReaderParagraphText._({
    required TextSpan super.text,
    required _ParagraphSpans spans,
    required this.lookup,
  }) : _spanRoles = _indexSpanRoles(text, spans);

  /// [buildText] builds the paragraph's text, recording in `spans` what its
  /// verse text spans stand for.
  factory _ReaderParagraphText.build(
    TextSpan Function(_ParagraphSpans spans) buildText, {
    required ReaderInlineLookup lookup,
  }) {
    final spans = _ParagraphSpans();
    return _ReaderParagraphText._(
      text: buildText(spans),
      spans: spans,
      lookup: lookup,
    );
  }

  final ReaderInlineLookup lookup;

  /// The role of each span of [text], in [InlineSpan.visitChildren] order.
  /// Kept by position rather than by span: when a rebuild produces an equal
  /// text, the render object keeps its old span objects.
  final List<_SpanRole?> _spanRoles;

  static List<_SpanRole?> _indexSpanRoles(
    InlineSpan text,
    _ParagraphSpans spans,
  ) {
    final roles = <_SpanRole?>[];
    text.visitChildren((span) {
      final verseTap = spans.verseTaps[span];
      final target = spans.inlineTargets[span];
      roles.add(
        verseTap == null && target == null
            ? null
            : _SpanRole(verseTap: verseTap, target: target),
      );
      return true;
    });
    return roles;
  }

  @override
  RenderParagraph createRenderObject(BuildContext context) => _ReaderParagraph(
    text,
    spanRoles: _spanRoles,
    lookup: lookup,
    textAlign: textAlign,
    textDirection: textDirection ?? Directionality.of(context),
    softWrap: softWrap,
    overflow: overflow,
    textScaler: textScaler,
    maxLines: maxLines,
    strutStyle: strutStyle,
    textWidthBasis: textWidthBasis,
    textHeightBehavior: textHeightBehavior,
    locale: locale ?? Localizations.maybeLocaleOf(context),
    registrar: selectionRegistrar,
    selectionColor: selectionColor,
  );

  @override
  void updateRenderObject(BuildContext context, RenderParagraph renderObject) {
    super.updateRenderObject(context, renderObject);
    (renderObject as _ReaderParagraph)
      ..spanRoles = _spanRoles
      ..lookup = lookup;
  }
}

class _ReaderParagraph extends RenderParagraph {
  _ReaderParagraph(
    super.text, {
    required this.spanRoles,
    required this.lookup,
    super.textAlign,
    required super.textDirection,
    super.softWrap,
    super.overflow,
    super.textScaler,
    super.maxLines,
    super.strutStyle,
    super.textWidthBasis,
    super.textHeightBehavior,
    super.locale,
    super.registrar,
    super.selectionColor,
  });

  List<_SpanRole?> spanRoles;
  ReaderInlineLookup lookup;

  LongPressGestureRecognizer? _longPress;
  TapGestureRecognizer? _secondaryTap;

  /// The target the last pointer went down on.
  ReaderInlineTarget? _pressedTarget;

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final hit = super.hitTestChildren(result, position: position);
    // Flutter adds the text span under the pointer, if any, as the last entry.
    if (!hit) return false;
    if (result.path.last.target case final InlineSpan span) {
      final role = _roleFor(span);
      if (role?.verseTap case final recognizer?) {
        result.add(HitTestEntry(_VerseTap(recognizer)));
      }
      if (role?.target case final target?) {
        result.add(HitTestEntry(_InlineTargetPress(this, target)));
      }
    }
    return true;
  }

  _SpanRole? _roleFor(InlineSpan hitSpan) {
    var index = 0;
    _SpanRole? found;
    text.visitChildren((span) {
      if (identical(span, hitSpan)) {
        if (index < spanRoles.length) found = spanRoles[index];
        return false;
      }
      index++;
      return true;
    });
    return found;
  }

  void _addTargetPointer(PointerDownEvent event, ReaderInlineTarget target) {
    _pressedTarget = target;
    // Each recognizer only takes the pointers it has callbacks for: the long
    // press the primary button or a finger, the tap the secondary button.
    (_longPress ??= LongPressGestureRecognizer(debugOwner: this)
          ..onLongPressStart = (_) => _openPressedTarget(longPress: true))
        .addPointer(event);
    (_secondaryTap ??= TapGestureRecognizer(debugOwner: this)
          ..onSecondaryTapUp = (_) => _openPressedTarget(longPress: false))
        .addPointer(event);
  }

  void _openPressedTarget({required bool longPress}) {
    final target = _pressedTarget;
    if (target == null) return;
    lookup.open(target, longPress: longPress);
  }

  @override
  void dispose() {
    _longPress?.dispose();
    _secondaryTap?.dispose();
    super.dispose();
  }
}

/// Starts a verse's tap on pointer down, as [TextSpan.handleEvent] does for a
/// span with a recognizer.
class _VerseTap implements HitTestTarget {
  _VerseTap(this.recognizer);

  final TapGestureRecognizer recognizer;

  @override
  void handleEvent(PointerEvent event, HitTestEntry entry) {
    if (event is PointerDownEvent) recognizer.addPointer(event);
  }
}

/// Starts a lookup target's long press and right-click on pointer down.
class _InlineTargetPress implements HitTestTarget {
  _InlineTargetPress(this.paragraph, this.target);

  final _ReaderParagraph paragraph;
  final ReaderInlineTarget target;

  @override
  void handleEvent(PointerEvent event, HitTestEntry entry) {
    if (event is PointerDownEvent) paragraph._addTargetPointer(event, target);
  }
}
