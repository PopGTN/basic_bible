part of 'bible_viewer_tab.dart';

extension _BibleTextViewStateAnnotations on _BibleTextViewState {
  void _showVerseDetailsSheet(
    BuildContext context,
    int chapterNumber,
    BibleVerse verse,
  ) {
    final footnotes = _displayFootnotes(verse);
    final references = _structuredReferences(verse);
    final annotationEntries = _annotationEntries(
      footnotes: footnotes,
      references: references,
    );

    // Above the reader font, so the sheet's interface keeps the app font.
    final appContext = ReaderFontScope.outside(context);
    showModalBottomSheet<void>(
      context: appContext,
      isScrollControlled: true,
      showDragHandle: true,
      builder: inReaderScope(appContext, (sheetContext) {
        return _VerseDetailsSheet(
          referenceLabel:
              '${displayBookNameForReference(widget.books, widget.reference.bookId)} $chapterNumber:${verse.number}',
          verse: verse,
          annotationEntries: annotationEntries,
          onReferenceTap: (referenceEntry) =>
              _previewReferenceFromSheet(sheetContext, referenceEntry),
        );
      }),
    );
  }

  Future<void> _previewReferenceFromSheet(
    BuildContext sheetContext,
    _ReferenceTarget target,
  ) async {
    await showModalBottomSheet<void>(
      context: sheetContext,
      isScrollControlled: true,
      showDragHandle: true,
      builder: inReaderScope(sheetContext, (previewContext) {
        return ReferencePreviewSheet(
          referenceLabel: target.label,
          reference: target.range?.start,
          range: target.range,
          preferredTranslationId: ref.read(currentTranslationProvider),
          preferredTranslationName:
              ref
                  .read(availableTranslationsProvider)
                  .asData
                  ?.value
                  .where(
                    (translation) =>
                        translation.id == ref.read(currentTranslationProvider),
                  )
                  .firstOrNull
                  ?.name ??
              AppLocalizations.of(context)!.currentTranslationLabel,
          books: widget.books,
          returnLabel: AppLocalizations.of(context)!.backToDetailsAction,
          onOpenInBible: (previewSheetContext, preview) async {
            await ref
                .read(currentReferenceProvider.notifier)
                .setReference(preview.reference, focus: preview.focus);
            if (previewSheetContext.mounted) {
              Navigator.of(previewSheetContext).pop();
            }
            if (sheetContext.mounted) {
              Navigator.of(sheetContext).pop();
            }
          },
        );
      }),
    );
  }

  List<BibleFootnote> _displayFootnotes(BibleVerse verse) {
    if (verse.footnotes.isNotEmpty) {
      return verse.footnotes;
    }

    return (verse.notes ?? const [])
        .map((note) => BibleFootnote(text: note))
        .toList();
  }

  List<BibleCrossReference> _structuredReferences(BibleVerse verse) {
    if (verse.crossReferences.isNotEmpty) {
      return verse.crossReferences;
    }
    return (verse.references ?? const [])
        .map((reference) => BibleCrossReference(label: reference))
        .toList();
  }

  /// Returns true when the verse has parser-originated footnotes or
  /// cross-references. This is entirely separate from personal user annotations
  /// ([_annotationsForVerse]) and drives the source-content details sheet only.
  bool _hasParserNotes(BibleVerse verse) {
    final hasFootnotes =
        verse.footnotes.isNotEmpty ||
        (verse.notes != null && verse.notes!.isNotEmpty);
    final hasReferences =
        verse.crossReferences.isNotEmpty ||
        (verse.references != null && verse.references!.isNotEmpty);
    return hasFootnotes || hasReferences;
  }

  List<_VerseAnnotationEntry> _annotationEntries({
    required List<BibleFootnote> footnotes,
    required List<BibleCrossReference> references,
  }) {
    final entries = <_VerseAnnotationEntry>[];
    var markerIndex = 0;

    String nextMarker() {
      final value = String.fromCharCode('a'.codeUnitAt(0) + markerIndex);
      markerIndex++;
      return value;
    }

    // The current shared model stores notes and references in separate lists,
    // so this sheet uses a stable generated marker order instead of pretending
    // we still know the original exact source ordering for every format.
    for (final footnote in footnotes) {
      final labelIsRef =
          footnote.label != null && footnote.label!.trim().length > 1;
      entries.add(
        _VerseAnnotationEntry(
          marker: _annotationMarker(footnote, fallback: nextMarker()),
          body: _footnoteBody(footnote),
          originRef: labelIsRef ? footnote.label!.trim() : null,
          bodyText: footnote.bodyText,
          quotedText: footnote.quotedText,
          targets: [
            for (final reference in footnote.references)
              ..._referenceTargets(reference),
          ],
          alwaysShowTargetChips: true,
        ),
      );
    }

    for (final reference in references) {
      final refOrigin = reference.originRef?.trim().isNotEmpty == true
          ? reference.originRef!.trim()
          : null;
      entries.add(
        _VerseAnnotationEntry(
          marker: reference.marker?.trim().isNotEmpty == true
              ? reference.marker!.trim().toLowerCase()
              : nextMarker(),
          body: reference.label,
          originRef: refOrigin,
          bodyText: refOrigin != null ? reference.label : null,
          targets: _referenceTargets(reference),
        ),
      );
    }

    return entries;
  }

  /// Expands one source cross-reference into every passage it names
  /// ("Ps 33:6; 104:30" -> two targets). Previously only the first verse of
  /// the label survived (#35 / #75). An unparseable label still yields one
  /// target so the user sees it, with the preview reporting it unavailable.
  List<_ReferenceTarget> _referenceTargets(BibleCrossReference reference) {
    final ranges = parseReferenceRanges(
      target: reference.target,
      label: reference.label,
    );
    if (ranges.isEmpty) {
      return [_ReferenceTarget(label: reference.label, range: null)];
    }
    if (ranges.length == 1) {
      // Keep the source's own wording when it is a single passage.
      return [_ReferenceTarget(label: reference.label, range: ranges.single)];
    }
    return [
      for (final range in ranges)
        _ReferenceTarget(
          label: range.label(
            displayBookNameForReference(widget.books, range.bookId),
          ),
          range: range,
        ),
    ];
  }

  String _annotationMarker(BibleFootnote footnote, {required String fallback}) {
    // Markers are normalized chapter-wide at load time (#74) and can run past
    // "z" to "aa", so trust any alphanumeric marker as-is: it is exactly what
    // the inline text shows.
    final marker = footnote.marker?.trim();
    if (marker != null && RegExp(r'^[a-z0-9]+$').hasMatch(marker)) {
      return marker;
    }

    final candidates = [marker, footnote.label?.trim()];

    for (final candidate in candidates) {
      if (candidate == null || candidate.isEmpty) continue;
      // Accept any single printable character — covers letters, digits, and
      // common footnote symbols such as * + † ‡ § that USFX uses as callers.
      if (candidate.length == 1) {
        return candidate;
      }
    }

    return fallback;
  }

  // Build the display body for a footnote annotation row.
  // The label field holds the origin-verse reference from <fr> (e.g. "Gen 1:1 — ").
  // Show it as a readable prefix when it is a real reference string rather than
  // a single-character marker, which would already be shown as the marker itself.
  String _footnoteBody(BibleFootnote footnote) {
    final label = footnote.label?.trim();
    final text = footnote.text.trim();
    if (label != null && label.isNotEmpty && label.length > 1) {
      return '$label $text'.trim();
    }
    return text;
  }

  /// The text spans of [verse] for the reader.
  ///
  /// With [paragraph], the spans are recorded there for [_ReaderParagraphText]
  /// instead of carrying recognizers (see there for why): with [recognizer],
  /// each text span is recorded as the verse's (document mode), and each
  /// Strong's-tagged word as a lookup target (long press / right-click).
  /// Tagged words also get mouse-hover callbacks for their tooltip.
  List<InlineSpan> _buildVerseContentSpans(
    BuildContext context,
    String bookId,
    int chapterNumber,
    BibleVerse verse, {
    Color? bodyColor,
    bool isSelectedVerse = false,
    Color? backgroundColor,
    bool applySelectionTint = true,
    TapGestureRecognizer? recognizer,
    _ParagraphSpans? paragraph,
  }) {
    final onParagraph = recognizer != null && paragraph != null;
    TextSpan record(TextSpan span, {ReaderInlineTarget? target}) {
      if (onParagraph) paragraph.verseTaps[span] = recognizer;
      if (target != null) paragraph?.inlineTargets[span] = target;
      return span;
    }

    final spans = _displaySpans(verse);
    final effectiveBackgroundColor = applySelectionTint
        ? _selectionAwareBackground(
            context,
            isSelected: isSelectedVerse,
            baseBackground: backgroundColor,
          )
        : backgroundColor;
    if (spans.isEmpty) {
      return [
        record(
          TextSpan(
            text: verse.text,
            recognizer: onParagraph ? null : recognizer,
            mouseCursor: onParagraph ? SystemMouseCursors.click : null,
            style: TextStyle(
              color: bodyColor,
              backgroundColor: effectiveBackgroundColor,
            ),
          ),
        ),
      ];
    }

    final baseColor = bodyColor ?? Theme.of(context).textTheme.bodyLarge?.color;
    final accentColor = Theme.of(context).colorScheme.secondary;
    final spanStyle = _SpanStyle.watch(ref);
    final bracketTranslatorAdditions = ref.watch(
      bracketTranslatorAdditionsProvider,
    );
    final reference = _verseReference(bookId, chapterNumber, verse);

    final inlineSpans = <InlineSpan>[];

    for (final (index, span) in spans.indexed) {
      final target = StrongsWordTarget.forSpan(reference, span);
      final hover = target == null
          ? null
          : _inlineLookup.handlersFor((
              bookId,
              chapterNumber,
              verse.number,
              index,
            ), target);
      final text = _spanText(
        span,
        bracketTranslatorAdditions: bracketTranslatorAdditions,
      );
      // The space before a tagged word is a plain span of its own: not
      // underlined, and not part of the word's hover or long press.
      final (space, word) = _SpanStyle.splitLeadingSpace(
        text,
        tagged: target != null || _SpanStyle.isTaggedWord(span),
      );
      if (space.isNotEmpty) {
        inlineSpans.add(
          record(
            TextSpan(
              text: space,
              recognizer: onParagraph ? null : recognizer,
              mouseCursor: onParagraph ? SystemMouseCursors.click : null,
              style: TextStyle(backgroundColor: effectiveBackgroundColor),
            ),
          ),
        );
      }
      inlineSpans.add(
        record(
          TextSpan(
            text: word,
            recognizer: onParagraph ? null : recognizer,
            mouseCursor: onParagraph ? SystemMouseCursors.click : null,
            onEnter: hover?.onEnter,
            onExit: hover?.onExit,
            style: spanStyle
                .textStyle(span, base: baseColor, accent: accentColor)
                .copyWith(backgroundColor: effectiveBackgroundColor),
          ),
          target: target,
        ),
      );
      inlineSpans.addAll(
        _buildInlineAnnotationMarkers(
          context,
          span,
          backgroundColor: effectiveBackgroundColor,
        ),
      );
    }

    return inlineSpans;
  }

  List<BibleVerseSpan> _displaySpans(BibleVerse verse) {
    if (verse.spans.isEmpty) return const [];

    final displaySpans = <BibleVerseSpan>[];
    var previousText = '';

    for (final span in verse.spans) {
      var text = span.text.trim();
      if (text.isEmpty) continue;

      final startsNewLine = span.metadata['lineStart'] == 'true';

      // Some source formats split every word into separate rich spans.
      // Reinsert display spacing here so tag-heavy sources like KJV do not
      // collapse into "wordstucktogether" when rendered span-by-span.
      if (startsNewLine) {
        text = '\n$text';
      } else if (needsSpaceBetweenSpans(previousText, text)) {
        text = ' $text';
      }

      displaySpans.add(
        BibleVerseSpan(text: text, kind: span.kind, metadata: span.metadata),
      );
      previousText = startsNewLine ? text.trimLeft() : text;
    }

    return displaySpans;
  }

  String _spanText(
    BibleVerseSpan span, {
    bool bracketTranslatorAdditions = true,
  }) {
    if (span.metadata case {'quoteLevel': final levelText}) {
      final level = int.tryParse(levelText) ?? 0;
      if (level > 1) {
        return '${' ' * ((level - 1) * 2)}${span.text}';
      }
    }
    // Translator additions are words supplied by the translator that are not in
    // the original manuscripts. Wrapping them in brackets is the standard
    // convention used by most printed Bibles (e.g. KJV uses italics, ESV uses
    // brackets).
    if (bracketTranslatorAdditions &&
        span.kind == BibleVerseSpanKind.translatorAddition) {
      return '[${span.text}]';
    }
    return span.text;
  }

  List<InlineSpan> _buildInlineAnnotationMarkers(
    BuildContext context,
    BibleVerseSpan span, {
    Color? backgroundColor,
  }) {
    final markers = <String>[
      ..._splitAnnotationMarkers(span.metadata['footnoteMarkers']),
      ..._splitAnnotationMarkers(span.metadata['referenceMarkers']),
    ];

    if (markers.isEmpty) return const [];

    final color = Theme.of(context).colorScheme.onSurfaceVariant;

    return [
      for (final marker in markers)
        WidgetSpan(
          alignment: PlaceholderAlignment.top,
          // Paint the marker's own box with the verse highlight (#43):
          // the marker is a widget, not a text run, so the span's
          // backgroundColor would otherwise leave it unlit inside a
          // highlighted verse. Null in verse-list mode, where the card
          // behind the text already carries the highlight.
          child: Container(
            color: backgroundColor,
            padding: const EdgeInsets.only(left: 1),
            child: Text(
              marker,
              style: TextStyle(
                fontSize: widget.fontSize * 0.58,
                height: 1,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ),
    ];
  }

  List<String> _splitAnnotationMarkers(String? rawValue) {
    if (rawValue == null || rawValue.isEmpty) return const [];
    return rawValue
        .split('|')
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty)
        .toList();
  }
}
