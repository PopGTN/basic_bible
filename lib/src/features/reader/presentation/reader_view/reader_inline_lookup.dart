import 'dart:async';
import 'dart:math' as math;

import 'package:basic_bible/src/features/reader/models/reader_inline_target.dart';
import 'package:basic_bible/src/features/reader/presentation/reader_view/reader_font_scope.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart'
    show
        BrowserContextMenu,
        PointerEnterEventListener,
        PointerExitEventListener;

/// Opens the sheet for [target]. [longPress] is true when a long press (not
/// a right-click) asked for it, for haptic feedback.
typedef ReaderInlineTargetOpener =
    void Function(ReaderInlineTarget target, {required bool longPress});

/// The tooltip currently shown (or about to be): its target and the pointer
/// position it appeared at, in global coordinates.
@immutable
class ReaderInlineHover {
  const ReaderInlineHover(this.target, this.globalPosition);

  final ReaderInlineTarget target;
  final Offset globalPosition;
}

/// Looking things up inside verse text: the hover tooltip and the sheet a
/// long press or right-click opens, for every kind of [ReaderInlineTarget].
///
/// One per reader (each split-view pane has its own), owned by the reader's
/// state. The gestures are wired by the reader's paragraphs:
/// - Mouse hover: text spans call [hoverEnter] / [hoverExit] through
///   [handlersFor], whose callbacks stay the same object across rebuilds.
///   (A text span's `onEnter`/`onExit` are part of its equality, so new
///   closures on every build would relayout every paragraph whenever a verse
///   is selected.)
/// - Long press and right-click: the paragraph's render object calls [open].
///
/// None of these use dragging, which stays free for scrolling and for a
/// future drag-to-select of verse text. To give long press to something else
/// later (such as text selection), change the paragraph's recognizers; the
/// tooltip and the sheets don't need to change.
class ReaderInlineLookup {
  ReaderInlineLookup({
    required this.onOpen,
    this.onPrepare,
    this.showDelay = const Duration(milliseconds: 400),
    this.hideDelay = const Duration(milliseconds: 120),
  });

  final ReaderInlineTargetOpener onOpen;

  /// Called when the mouse comes to a target, before its tooltip shows, so
  /// what the tooltip needs (such as the Strong's dictionary, loaded on
  /// first use) can start loading during [showDelay].
  final ValueChanged<ReaderInlineTarget>? onPrepare;

  /// How long the mouse rests on a target before its tooltip appears.
  final Duration showDelay;

  /// How long the tooltip waits after the mouse leaves its target, so moving
  /// across the space between two words doesn't make it flicker.
  final Duration hideDelay;

  final ValueNotifier<ReaderInlineHover?> _shown = ValueNotifier(null);
  final Map<Object, ReaderInlineHoverHandlers> _handlers = {};
  final _BrowserMenuGuard _browserMenu = _BrowserMenuGuard();
  ReaderInlineHover? _pending;
  Timer? _showTimer;
  Timer? _hideTimer;

  /// The tooltip to show, or null.
  ValueListenable<ReaderInlineHover?> get shown => _shown;

  /// Most hover callbacks kept. Continuous scrolling can render the whole
  /// Bible in one session (the KJV has ~790,000 tagged words); the least
  /// recently built are dropped, and a paragraph still on screen whose
  /// callbacks were dropped just gets new ones on its next build.
  static const int maxHandlers = 8000;

  /// Hover callbacks for the target known as [key] (unique within the
  /// reader, e.g. book, chapter, verse and span index). The same callbacks
  /// come back for the same key; [target] is updated in place.
  ReaderInlineHoverHandlers handlersFor(Object key, ReaderInlineTarget target) {
    // Re-inserted on every use, so the map's order is least recently used
    // first.
    final handlers = _handlers.remove(key) ?? ReaderInlineHoverHandlers._(this);
    _handlers[key] = handlers..target = target;
    if (_handlers.length > maxHandlers) {
      _handlers.remove(_handlers.keys.first);
    }
    return handlers;
  }

  /// Forgets the hover callbacks, e.g. when the reader shows other text.
  void resetHandlers() => _handlers.clear();

  void hoverEnter(ReaderInlineTarget target, Offset globalPosition) {
    _browserMenu.enter(target);
    _hideTimer?.cancel();
    final shown = _shown.value;
    if (shown != null) {
      // A tooltip is already up: follow the mouse to the next word at once.
      if (shown.target != target) {
        _shown.value = ReaderInlineHover(target, globalPosition);
      }
      return;
    }
    _showTimer?.cancel();
    onPrepare?.call(target);
    _pending = ReaderInlineHover(target, globalPosition);
    _showTimer = Timer(showDelay, () {
      _shown.value = _pending;
      _pending = null;
    });
  }

  void hoverExit(ReaderInlineTarget target) {
    _browserMenu.exit(target);
    if (_pending?.target == target) {
      _showTimer?.cancel();
      _pending = null;
    }
    if (_shown.value?.target == target) {
      _hideTimer?.cancel();
      _hideTimer = Timer(hideDelay, hide);
    }
  }

  /// Hides the tooltip and cancels one about to appear.
  void hide() {
    _showTimer?.cancel();
    _hideTimer?.cancel();
    _pending = null;
    _shown.value = null;
  }

  /// Opens [target]'s sheet (long press or right-click).
  void open(ReaderInlineTarget target, {required bool longPress}) {
    hide();
    onOpen(target, longPress: longPress);
  }

  void dispose() {
    _showTimer?.cancel();
    _hideTimer?.cancel();
    _handlers.clear();
    _browserMenu.dispose();
    _shown.dispose();
  }
}

/// On the web, a right-click also opens the browser's own menu. It is turned
/// off while the mouse is over a target, so right-clicking a word opens only
/// its sheet, and back on everywhere else.
class _BrowserMenuGuard {
  ReaderInlineTarget? _hovered;
  bool _disabled = false;

  void enter(ReaderInlineTarget target) {
    _hovered = target;
    if (kIsWeb && !_disabled) {
      _disabled = true;
      unawaited(BrowserContextMenu.disableContextMenu().catchError((_) {}));
    }
  }

  void exit(ReaderInlineTarget target) {
    if (_hovered != target) return;
    _hovered = null;
    // Moving to the next word exits this one first: wait a turn before
    // turning the menu back on.
    scheduleMicrotask(() {
      if (_hovered == null) _enable();
    });
  }

  void _enable() {
    if (!_disabled) return;
    _disabled = false;
    unawaited(BrowserContextMenu.enableContextMenu().catchError((_) {}));
  }

  void dispose() {
    _hovered = null;
    _enable();
  }
}

/// Stable `onEnter`/`onExit` callbacks for one target (see
/// [ReaderInlineLookup.handlersFor]).
class ReaderInlineHoverHandlers {
  ReaderInlineHoverHandlers._(ReaderInlineLookup lookup) {
    onEnter = (event) => lookup.hoverEnter(target, event.position);
    onExit = (_) => lookup.hoverExit(target);
  }

  late ReaderInlineTarget target;
  late final PointerEnterEventListener onEnter;
  late final PointerExitEventListener onExit;
}

/// Builds the content of the tooltip for [target].
typedef ReaderInlineTooltipBuilder =
    Widget Function(BuildContext context, ReaderInlineTarget target);

/// Shows [lookup]'s tooltip above [child], next to the mouse.
///
/// The tooltip is drawn in the nearest [Overlay] but built here, so it sees
/// this reader's providers (the right pane in split view) and theme. It
/// ignores the pointer, so it never takes the hover away from the word under
/// it, and it uses the app font, not the reader font.
class ReaderInlineTooltipLayer extends StatefulWidget {
  const ReaderInlineTooltipLayer({
    super.key,
    required this.lookup,
    required this.tooltipBuilder,
    required this.child,
  });

  final ReaderInlineLookup lookup;
  final ReaderInlineTooltipBuilder tooltipBuilder;
  final Widget child;

  @override
  State<ReaderInlineTooltipLayer> createState() =>
      _ReaderInlineTooltipLayerState();
}

class _ReaderInlineTooltipLayerState extends State<ReaderInlineTooltipLayer> {
  final OverlayPortalController _portal = OverlayPortalController();

  @override
  void initState() {
    super.initState();
    widget.lookup.shown.addListener(_syncPortal);
  }

  @override
  void didUpdateWidget(covariant ReaderInlineTooltipLayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.lookup != widget.lookup) {
      oldWidget.lookup.shown.removeListener(_syncPortal);
      widget.lookup.shown.addListener(_syncPortal);
      _syncPortal();
    }
  }

  @override
  void dispose() {
    widget.lookup.shown.removeListener(_syncPortal);
    super.dispose();
  }

  void _syncPortal() {
    // The tooltip can be hidden from a scroll notification, which may arrive
    // during layout; showing or hiding the portal then must wait a frame.
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) _syncPortal();
      });
      return;
    }
    if (!mounted) return;
    if (widget.lookup.shown.value == null) {
      _portal.hide();
    } else {
      _portal.show();
    }
  }

  @override
  Widget build(BuildContext context) {
    return OverlayPortal(
      controller: _portal,
      overlayChildBuilder: _buildTooltip,
      child: widget.child,
    );
  }

  Widget _buildTooltip(BuildContext overlayContext) {
    return ValueListenableBuilder<ReaderInlineHover?>(
      valueListenable: widget.lookup.shown,
      builder: (context, hover, _) {
        if (hover == null) return const SizedBox.shrink();
        final overlayBox =
            Overlay.maybeOf(this.context)?.context.findRenderObject()
                as RenderBox?;
        final anchor = overlayBox != null && overlayBox.hasSize
            ? overlayBox.globalToLocal(hover.globalPosition)
            : hover.globalPosition;
        final theme = ReaderFontScope.appTheme(this.context);
        return Positioned.fill(
          child: IgnorePointer(
            child: CustomSingleChildLayout(
              delegate: _TooltipLayout(anchor),
              child: Theme(
                data: theme,
                child: DefaultTextStyle(
                  style: theme.textTheme.bodyMedium ?? const TextStyle(),
                  child: _TooltipCard(
                    child: widget.tooltipBuilder(context, hover.target),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TooltipCard extends StatelessWidget {
  const _TooltipCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surfaceContainerHigh,
      elevation: 6,
      shadowColor: Colors.black54,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
        child: child,
      ),
    );
  }
}

/// Puts the tooltip under the mouse (above it when there is no room
/// below), kept inside the overlay.
class _TooltipLayout extends SingleChildLayoutDelegate {
  const _TooltipLayout(this.anchor);

  final Offset anchor;

  static const double _maxWidth = 340;
  static const double _margin = 8;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final maxWidth = math.max(
      0.0,
      math.min(_maxWidth, constraints.maxWidth - 2 * _margin),
    );
    return BoxConstraints(
      maxWidth: maxWidth,
      maxHeight: math.max(0.0, constraints.maxHeight - 2 * _margin),
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) => positionDependentBox(
    size: size,
    childSize: childSize,
    target: anchor,
    preferBelow: true,
    verticalOffset: 22,
    margin: _margin,
  );

  @override
  bool shouldRelayout(_TooltipLayout oldDelegate) =>
      oldDelegate.anchor != anchor;
}
