part of 'bible_viewer_tab.dart';

class _DocumentBlockView extends StatelessWidget {
  const _DocumentBlockView({
    required this.block,
    required this.fontSize,
    this.lineSpacing = 1.0,
    this.isEmphasized = false,
  });

  final BibleDocumentBlock block;
  final double fontSize;
  final double lineSpacing;
  final bool isEmphasized;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Theme text styles carry fixed sizes (24/22/16/14). Scale them by the
    // user's reader size relative to the 16 default so headings, intros and
    // poetry follow the size setting, not just the verse text. At the default
    // size the result is identical to before.
    final scale = fontSize / FontSizeService.defaultSize;
    final isHeading = block.kind == BibleDocumentBlockKind.heading;
    final isIntro = block.kind == BibleDocumentBlockKind.introduction;

    // Level 1 = major section heading (ms), 2 = standard section (s),
    // 3+ = sub-section (s2, s3). The parser library owns heading hierarchy.
    final headingLevel = isHeading ? (block.level ?? 2) : 0;

    final style = switch (block.kind) {
      BibleDocumentBlockKind.heading => switch (headingLevel) {
        1 => theme.textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.w800,
        ),
        3 => theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
          fontStyle: FontStyle.italic,
        ),
        _ => theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
      },
      BibleDocumentBlockKind.preface => theme.textTheme.bodyLarge,
      BibleDocumentBlockKind.introduction =>
        theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
        ),
      BibleDocumentBlockKind.poetry => theme.textTheme.bodyLarge?.copyWith(
        fontStyle: FontStyle.italic,
      ),
      _ => theme.textTheme.bodyMedium,
    };

    final bottomPadding = isHeading
        ? (headingLevel == 1
              ? 16.0
              : headingLevel >= 3
              ? 8.0
              : 12.0)
        : 10.0;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomPadding, left: isIntro ? 12 : 0),
      child: Text(
        block.text,
        style: style?.copyWith(
          fontSize:
              (style.fontSize ?? FontSizeService.defaultSize) * scale +
              (isEmphasized ? 1 : 0),
          color: isEmphasized ? theme.colorScheme.secondary : style.color,
          height: 1.5 * lineSpacing,
        ),
        textAlign: isHeading ? TextAlign.center : TextAlign.start,
      ),
    );
  }
}

class _DocumentBlockSection extends StatelessWidget {
  const _DocumentBlockSection({
    required this.blocks,
    required this.fontSize,
    this.lineSpacing = 1.0,
    this.eyebrow,
  });

  final String? eyebrow;
  final List<BibleDocumentBlock> blocks;
  final double fontSize;
  final double lineSpacing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (eyebrow != null) ...[
            if (eyebrow != null)
              Text(
                eyebrow!,
                style: theme.textTheme.labelMedium?.copyWith(
                  fontSize:
                      (theme.textTheme.labelMedium?.fontSize ?? 12) *
                      (fontSize / FontSizeService.defaultSize),
                  color: colors.secondary,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
            const SizedBox(height: 10),
          ],
          for (final block in blocks)
            _DocumentBlockView(
              block: block,
              fontSize: fontSize,
              lineSpacing: lineSpacing,
            ),
        ],
      ),
    );
  }
}

class _TableBlockSection extends StatelessWidget {
  const _TableBlockSection({
    required this.rows,
    required this.fontSize,
    this.lineSpacing = 1.0,
  });

  final List<BibleDocumentBlock> rows;
  final double fontSize;
  final double lineSpacing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final dataRows = rows
        .where((b) => b.kind == BibleDocumentBlockKind.tableRow)
        .toList();
    if (dataRows.isEmpty) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.55),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < dataRows.length; i++)
            _buildRow(context, dataRows[i], i, colors),
        ],
      ),
    );
  }

  Widget _buildRow(
    BuildContext context,
    BibleDocumentBlock row,
    int index,
    ColorScheme colors,
  ) {
    final isHeader = row.metadata['role'] == 'label';
    final cellsRaw = row.metadata['cells'] ?? row.text;
    final cells = cellsRaw.split('\t');

    return Container(
      color: isHeader
          ? colors.surfaceContainerHighest.withValues(alpha: 0.6)
          : index.isOdd
          ? colors.surfaceContainerLow.withValues(alpha: 0.3)
          : null,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          for (var c = 0; c < cells.length; c++) ...[
            if (c > 0) const SizedBox(width: 12),
            Expanded(
              child: Text(
                cells[c],
                style: TextStyle(
                  fontSize: fontSize,
                  fontWeight: isHeader ? FontWeight.w700 : FontWeight.normal,
                  height: 1.4 * lineSpacing,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final shimmerBase = colors.surfaceContainerHigh;
    final shimmerHighlight = colors.surfaceContainerHighest;

    return Shimmer.fromColors(
      baseColor: shimmerBase,
      highlightColor: shimmerHighlight,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
        itemCount: 12,
        itemBuilder: (context, index) => _SkeletonVerseRow(index: index),
      ),
    );
  }
}

class _SkeletonVerseRow extends StatelessWidget {
  const _SkeletonVerseRow({required this.index});
  final int index;

  @override
  Widget build(BuildContext context) {
    final lineCount = 1 + (index % 3);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 22,
            height: 16,
            margin: const EdgeInsets.only(top: 2, right: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < lineCount; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Container(
                      height: 14,
                      width: i == lineCount - 1
                          ? MediaQuery.sizeOf(context).width * 0.55
                          : double.infinity,
                      color: Colors.white,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 16),
            SelectableText(
              message,
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Consumer(
              builder: (context, ref, child) {
                return ElevatedButton(
                  // Retry what the reader actually renders from: the book list
                  // and the current chapter. (This used to invalidate the
                  // unused full-Bible provider, which retried nothing and
                  // started a full load instead.)
                  onPressed: () {
                    ref.invalidate(bibleBooksShellProvider);
                    ref.invalidate(currentChapterProvider);
                  },
                  child: Text(AppLocalizations.of(context)!.retryAction),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// The [RichText] of a document paragraph or poetry line, which handles taps
/// on verse text itself instead of each word carrying the verse's recognizer.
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
/// Taps behave exactly as before: the paragraph runs Flutter's own hit test,
/// and when it lands on one of a verse's text spans, the paragraph hands the
/// pointer to that verse's recognizer, as the span itself used to. The hand
/// cursor over verse text on desktop is kept by the spans' `mouseCursor`.
class _DocumentParagraphText extends RichText {
  _DocumentParagraphText._({
    required TextSpan super.text,
    required Map<InlineSpan, TapGestureRecognizer> verseTaps,
  }) : _verseTapsBySpanIndex = _indexVerseTaps(text, verseTaps);

  /// [buildText] builds the paragraph's text, recording in `verseTaps` which
  /// recognizer each verse text span stands for (see
  /// `_buildVerseContentSpans`'s `tapsHandledByParagraph`).
  factory _DocumentParagraphText.build(
    TextSpan Function(Map<InlineSpan, TapGestureRecognizer> verseTaps)
    buildText,
  ) {
    final verseTaps = Map<InlineSpan, TapGestureRecognizer>.identity();
    return _DocumentParagraphText._(
      text: buildText(verseTaps),
      verseTaps: verseTaps,
    );
  }

  /// The recognizer for each span of [text], in [InlineSpan.visitChildren]
  /// order. Kept by position rather than by span: when a rebuild produces an
  /// equal text, the render object keeps its old span objects.
  final List<TapGestureRecognizer?> _verseTapsBySpanIndex;

  static List<TapGestureRecognizer?> _indexVerseTaps(
    InlineSpan text,
    Map<InlineSpan, TapGestureRecognizer> verseTaps,
  ) {
    final bySpanIndex = <TapGestureRecognizer?>[];
    text.visitChildren((span) {
      bySpanIndex.add(verseTaps[span]);
      return true;
    });
    return bySpanIndex;
  }

  @override
  RenderParagraph createRenderObject(BuildContext context) =>
      _VerseTapParagraph(
        text,
        verseTapsBySpanIndex: _verseTapsBySpanIndex,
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
    (renderObject as _VerseTapParagraph).verseTapsBySpanIndex =
        _verseTapsBySpanIndex;
  }
}

class _VerseTapParagraph extends RenderParagraph {
  _VerseTapParagraph(
    super.text, {
    required this.verseTapsBySpanIndex,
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

  List<TapGestureRecognizer?> verseTapsBySpanIndex;

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final hit = super.hitTestChildren(result, position: position);
    // Flutter adds the text span under the pointer, if any, as the last entry.
    if (!hit) return false;
    if (result.path.last.target case final InlineSpan span) {
      final recognizer = _verseTapFor(span);
      if (recognizer != null) result.add(HitTestEntry(_VerseTap(recognizer)));
    }
    return true;
  }

  TapGestureRecognizer? _verseTapFor(InlineSpan hitSpan) {
    var index = 0;
    TapGestureRecognizer? found;
    text.visitChildren((span) {
      if (identical(span, hitSpan)) {
        if (index < verseTapsBySpanIndex.length) {
          found = verseTapsBySpanIndex[index];
        }
        return false;
      }
      index++;
      return true;
    });
    return found;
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
