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

  List<InlineSpan> _buildVerseContentSpans(
    BuildContext context,
    BibleVerse verse, {
    Color? bodyColor,
    bool isSelectedVerse = false,
    Color? backgroundColor,
    bool applySelectionTint = true,
    TapGestureRecognizer? recognizer,
    Map<InlineSpan, TapGestureRecognizer>? tapsHandledByParagraph,
  }) {
    // With [tapsHandledByParagraph], the verse's text spans don't carry
    // [recognizer] themselves: they are recorded in the map and the paragraph
    // (_DocumentParagraphText) hands their taps to it. See there for why.
    final onParagraph = recognizer != null && tapsHandledByParagraph != null;
    TextSpan tappable(TextSpan span) {
      if (onParagraph) tapsHandledByParagraph[span] = recognizer;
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
        tappable(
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
    final secondaryColor = Theme.of(context).colorScheme.secondary;
    final boldDivineName = ref.watch(boldDivineNameProvider);
    final boldWordsOfJesus = ref.watch(boldWordsOfJesusProvider);
    final underlineProperNames = ref.watch(underlineProperNamesProvider);
    final underlineWordMetadata = ref.watch(underlineWordMetadataProvider);
    final bracketTranslatorAdditions = ref.watch(
      bracketTranslatorAdditionsProvider,
    );
    final useSourceBoldStyling = ref.watch(useSourceBoldStylingProvider);

    final inlineSpans = <InlineSpan>[];

    for (final span in spans) {
      inlineSpans.add(
        tappable(
          TextSpan(
            text: _spanText(
              span,
              bracketTranslatorAdditions: bracketTranslatorAdditions,
            ),
            recognizer: onParagraph ? null : recognizer,
            mouseCursor: onParagraph ? SystemMouseCursors.click : null,
            style: TextStyle(
              color: _spanColor(
                span.kind,
                baseColor,
                secondaryColor,
                styleWordMetadata: underlineWordMetadata,
              ),
              fontStyle: _spanFontStyle(span.kind),
              fontWeight: _spanFontWeight(
                span.kind,
                boldDivineName: boldDivineName,
                boldWordsOfJesus: boldWordsOfJesus,
                useSourceBoldStyling: useSourceBoldStyling,
                styleWordMetadata: underlineWordMetadata,
              ),
              decoration: _spanDecoration(
                span.kind,
                underlineProperNames: underlineProperNames,
                underlineWordMetadata: underlineWordMetadata,
              ),
              backgroundColor: effectiveBackgroundColor,
            ),
          ),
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

  Color? _spanColor(
    BibleVerseSpanKind kind,
    Color? baseColor,
    Color secondaryColor, {
    bool styleWordMetadata = false,
  }) {
    // Carry the dimming alpha from baseColor so verse-focus fading applies
    // uniformly to all span kinds, including red-letter and word spans.
    final alpha = baseColor?.a ?? 1.0;
    switch (kind) {
      case BibleVerseSpanKind.wordsOfJesus:
        return Colors.red.shade700.withValues(alpha: alpha);
      // Strong's-tagged words: accent colour only with "Highlight Strong's Words".
      case BibleVerseSpanKind.word:
        return styleWordMetadata
            ? secondaryColor.withValues(alpha: alpha)
            : baseColor;
      default:
        return baseColor;
    }
  }

  FontStyle _spanFontStyle(BibleVerseSpanKind kind) {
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

  FontWeight _spanFontWeight(
    BibleVerseSpanKind kind, {
    bool boldDivineName = false,
    bool boldWordsOfJesus = false,
    bool useSourceBoldStyling = true,
    bool styleWordMetadata = false,
  }) {
    switch (kind) {
      case BibleVerseSpanKind.wordsOfJesus:
        return boldWordsOfJesus ? FontWeight.w600 : FontWeight.normal;
      case BibleVerseSpanKind.divineNameTag:
        return boldDivineName ? FontWeight.w700 : FontWeight.normal;
      case BibleVerseSpanKind.acrosticHeading:
      case BibleVerseSpanKind.bold:
      case BibleVerseSpanKind.keyword:
        return useSourceBoldStyling ? FontWeight.w700 : FontWeight.normal;
      case BibleVerseSpanKind.word:
        return styleWordMetadata ? FontWeight.w500 : FontWeight.normal;
      default:
        return FontWeight.normal;
    }
  }

  TextDecoration? _spanDecoration(
    BibleVerseSpanKind kind, {
    bool underlineProperNames = true,
    bool underlineWordMetadata = false,
  }) {
    switch (kind) {
      case BibleVerseSpanKind.word:
        return underlineWordMetadata ? TextDecoration.underline : null;
      case BibleVerseSpanKind.properName:
        return underlineProperNames ? TextDecoration.underline : null;
      default:
        return null;
    }
  }
}
