// Reproduces the reader's bar auto-hide chain in continuous mode:
// ScrollablePositionedList → NotificationListener → readerChromeRequestFor,
// the same decision the shell's _handleScrollNotification makes.
//
// Guards the fix for "bars never auto-hide in continuous mode" and
// documents ScrollablePositionedList's notification/metrics behavior.

import 'package:basic_bible/src/features/reader/presentation/reader_view/reader_scroll_behavior.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

/// Stands in for the home screen's bars: records the requests the reader
/// makes and, like the home screen, ignores a request for the state the bars
/// are already in.
class _ChromeToggleProbe {
  bool isHiding = false;
  final List<bool> toggles = []; // recorded show=true / hide=false changes
  final List<ReaderChromeRequest> requests = [];

  void handle(ScrollNotification notification) {
    final request = readerChromeRequestFor(notification);
    if (request == null) return;
    requests.add(request);
    final hide = request == ReaderChromeRequest.hide;
    if (hide == isHiding) return;
    toggles.add(!hide);
    isHiding = hide;
  }
}

Widget _harness(_ChromeToggleProbe probe, {int initialScrollIndex = 0}) {
  return MaterialApp(
    home: Scaffold(
      body: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          probe.handle(notification);
          return false;
        },
        child: ScrollablePositionedList.builder(
          physics: const ReaderScrollPhysics(),
          initialScrollIndex: initialScrollIndex,
          initialAlignment: 0.02,
          itemCount: 1189,
          itemBuilder: (context, index) =>
              SizedBox(height: 600, child: Text('Chapter $index')),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('dragging down hides the bars, dragging up shows them again', (
    tester,
  ) async {
    final probe = _ChromeToggleProbe();
    await tester.pumpWidget(_harness(probe));

    // Drag content up 200px (= user scrolling down the page).
    await tester.drag(
      find.byType(ScrollablePositionedList),
      const Offset(0, -200),
    );
    await tester.pumpAndSettle();

    expect(
      probe.toggles,
      isNotEmpty,
      reason:
          'scroll notifications never reached the chrome handler — '
          'requests seen: ${probe.requests}',
    );
    expect(probe.toggles.first, isFalse, reason: 'first toggle should hide');
    expect(probe.isHiding, isTrue);

    // Drag content down (= user scrolling up) → bars come back.
    await tester.drag(
      find.byType(ScrollablePositionedList),
      const Offset(0, 200),
    );
    await tester.pumpAndSettle();

    expect(probe.toggles.last, isTrue, reason: 'scrolling up should show');
    expect(probe.isHiding, isFalse);
  });

  testWidgets('auto-hide also works when anchored mid-Bible (after a jump)', (
    tester,
  ) async {
    // After chapter navigation SPL re-anchors: pixels are relative to the
    // anchored item, so content before it lives at negative offsets. The
    // delta-based logic must still work in that coordinate space.
    final probe = _ChromeToggleProbe();
    await tester.pumpWidget(_harness(probe, initialScrollIndex: 600));

    await tester.drag(
      find.byType(ScrollablePositionedList),
      const Offset(0, -200),
    );
    await tester.pumpAndSettle();
    expect(
      probe.toggles,
      isNotEmpty,
      reason: 'no toggles mid-Bible — requests seen: ${probe.requests}',
    );
    expect(probe.toggles.first, isFalse);

    await tester.drag(
      find.byType(ScrollablePositionedList),
      const Offset(0, 200),
    );
    await tester.pumpAndSettle();
    expect(probe.isHiding, isFalse);
  });
}
