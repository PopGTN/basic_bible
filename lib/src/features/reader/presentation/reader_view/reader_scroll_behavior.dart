import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// How close to the end of the text still counts as "at the end".
///
/// Absorbs layout rounding; it is not meant to catch a reader who stopped a
/// few pixels short on purpose.
const double _endTolerance = 1.0;

/// Scroll physics for the reader: keeps the end of the text in place when the
/// reader's viewport changes height under it.
///
/// The reader's viewport resizes while the user scrolls. Scrolling down
/// collapses the app bar and tab bar, giving the text more room; reaching the
/// end brings them back, taking that room away again. Flutter keeps the *top*
/// of the content fixed across a resize, which is wrong at the bottom edge:
///
///  * **Bars return at the end.** The viewport shrinks but the scroll offset
///    stays, so the last lines slide under the returning tab bar and the
///    reader has to scroll down again (which hides the bars again).
///  * **Bars collapse during a fast fling near the end.** The maximum offset
///    shrinks under a still-moving position. [RangeMaintainingScrollPhysics]
///    deliberately leaves an animating position alone, so it ends up past the
///    end and springs back: the visible bounce.
///
/// This physics fixes only that edge. A position at the end stays at the end
/// (an overscroll keeps its depth), and a resize can no longer push an
/// in-range position past the end. Everything else (drag, fling, the platform
/// edge effect) comes from the platform physics it is applied on top of, so
/// the reader scrolls exactly as before.
class ReaderScrollPhysics extends ScrollPhysics {
  const ReaderScrollPhysics({super.parent});

  @override
  ReaderScrollPhysics applyTo(ScrollPhysics? ancestor) =>
      ReaderScrollPhysics(parent: buildParent(ancestor));

  @override
  double adjustPositionForNewDimensions({
    required ScrollMetrics oldPosition,
    required ScrollMetrics newPosition,
    required bool isScrolling,
    required double velocity,
  }) {
    final adjusted = super.adjustPositionForNewDimensions(
      oldPosition: oldPosition,
      newPosition: newPosition,
      isScrolling: isScrolling,
      velocity: velocity,
    );

    final oldMax = oldPosition.maxScrollExtent;
    final newMax = newPosition.maxScrollExtent;
    // Infinite extents (lists still estimating their length) and unchanged
    // extents are not this physics' concern.
    if (!oldMax.isFinite || !newMax.isFinite || oldMax == newMax) {
      return adjusted;
    }

    if (oldPosition.pixels >= oldMax - _endTolerance) {
      // At the end before the resize: stay at the end after it.
      return newMax + math.max(0.0, oldPosition.pixels - oldMax);
    }
    // In range before the resize: the resize alone must not carry it past
    // the end, where the platform physics would spring it back.
    return math.min(adjusted, newMax);
  }
}

/// What the reader's scrolling asks of the collapsible app bar and tab bar.
enum ReaderChromeRequest { show, hide }

/// Decides from one scroll notification whether the bars should show or hide,
/// or null to leave them alone.
///
/// Scrolling down hides them; scrolling up, or arriving at the end of the
/// text, shows them.
///
/// Uses the notification's own [ScrollUpdateNotification.scrollDelta] rather
/// than comparing positions between notifications: [ReaderScrollPhysics]
/// moves the position without a notification when the bars resize the
/// viewport, and a position diff would read that correction as the reader
/// scrolling (hiding the bars it just showed).
ReaderChromeRequest? readerChromeRequestFor(ScrollNotification notification) {
  final metrics = notification.metrics;
  // Ignore horizontal scrollers nested in the text (wide tables and the like).
  if (metrics.axis != Axis.vertical) return null;

  final atEnd =
      metrics.hasContentDimensions &&
      metrics.pixels >= metrics.maxScrollExtent - _endTolerance;

  if (notification is ScrollUpdateNotification) {
    final delta = notification.scrollDelta ?? 0;
    if (delta.abs() < 1) return null;
    // A large single-step move is a programmatic reposition (chapter
    // navigation, a continuous-list key reset), not the reader's finger:
    // toggling here would hide the bars when the user taps next chapter.
    if (delta.abs() > 400) return null;
    return delta < 0 || atEnd
        ? ReaderChromeRequest.show
        : ReaderChromeRequest.hide;
  }

  // A fling can come to rest at the end without a last update that reaches
  // it (the physics stops it there during a resize), so settle the bars when
  // the scroll ends too.
  if (notification is ScrollEndNotification && atEnd) {
    return ReaderChromeRequest.show;
  }
  return null;
}
