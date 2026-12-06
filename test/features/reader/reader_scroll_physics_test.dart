// Guards the "end of the chapter bounces and hides under the tab bar" fix.
//
// The reader's viewport changes height while the user scrolls: the app bar
// and tab bar collapse on the way down and return at the end. These tests
// resize a list's viewport the same way and check the end of the text stays
// in view (ReaderScrollPhysics) and the bars are asked for the right thing
// (readerChromeRequestFor).

import 'package:basic_bible/src/features/reader/presentation/reader_view/reader_scroll_behavior.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _itemCount = 50;
const _itemExtent = 100.0;
const _barsShown = 470.0; // viewport with the app bar and tab bar visible
const _barsHidden = 600.0; // viewport with both collapsed

class _Harness {
  final controller = ScrollController();
  final viewportHeight = ValueNotifier<double>(_barsHidden);
  final requests = <ReaderChromeRequest>[];

  ScrollPosition get position => controller.position;
  double get overshoot => position.pixels - position.maxScrollExtent;

  Widget build({ScrollPhysics? physics = const ReaderScrollPhysics()}) {
    return MaterialApp(
      home: Align(
        alignment: Alignment.topCenter,
        child: ValueListenableBuilder<double>(
          valueListenable: viewportHeight,
          builder: (context, height, _) => SizedBox(
            height: height,
            child: NotificationListener<ScrollNotification>(
              onNotification: (notification) {
                final request = readerChromeRequestFor(notification);
                if (request != null) requests.add(request);
                return false;
              },
              child: ListView.builder(
                controller: controller,
                physics: physics,
                itemCount: _itemCount,
                itemExtent: _itemExtent,
                itemBuilder: (context, index) => Text('Item $index'),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void dispose() {
    controller.dispose();
    viewportHeight.dispose();
  }
}

void main() {
  testWidgets(
    'the end stays in view when the bars return at the end',
    (tester) async {
      final harness = _Harness();
      addTearDown(harness.dispose);
      await tester.pumpWidget(harness.build());

      harness.controller.jumpTo(harness.position.maxScrollExtent);
      await tester.pump();

      // Bars animate back in: the viewport shrinks a little each frame.
      for (var h = _barsHidden; h >= _barsShown; h -= 10) {
        harness.viewportHeight.value = h;
        await tester.pump(const Duration(milliseconds: 16));
        expect(harness.overshoot, 0, reason: 'left the end at height $h');
      }

      final lastItem = tester.getRect(find.text('Item ${_itemCount - 1}'));
      expect(lastItem.top, lessThan(_barsShown));
      expect(
        harness.position.maxScrollExtent,
        _itemCount * _itemExtent - _barsShown,
      );
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
  );

  testWidgets('without it, the returning bars cover the end (the old bug)', (
    tester,
  ) async {
    final harness = _Harness();
    addTearDown(harness.dispose);
    await tester.pumpWidget(harness.build(physics: null));

    harness.controller.jumpTo(harness.position.maxScrollExtent);
    await tester.pump();
    harness.viewportHeight.value = _barsShown;
    await tester.pump();

    // Documents why the physics exists: Flutter keeps the top fixed, so the
    // last lines end up below the shrunken viewport.
    expect(harness.overshoot, lessThan(-100));
  });

  testWidgets(
    'a fast fling to the end while the bars collapse does not bounce back',
    (tester) async {
      final harness = _Harness();
      addTearDown(harness.dispose);
      await tester.pumpWidget(harness.build());

      harness.viewportHeight.value = _barsShown;
      await tester.pump();
      harness.controller.jumpTo(harness.position.maxScrollExtent - 300);
      await tester.pump();

      await tester.fling(
        find.byType(ListView),
        const Offset(0, -200),
        3000,
      );

      // Bars collapse during the fling: the viewport grows each frame.
      var worstOvershoot = 0.0;
      for (var h = _barsShown; h <= _barsHidden; h += 10) {
        harness.viewportHeight.value = h;
        await tester.pump(const Duration(milliseconds: 16));
        if (harness.overshoot > worstOvershoot) {
          worstOvershoot = harness.overshoot;
        }
      }
      await tester.pumpAndSettle();

      expect(worstOvershoot, 0, reason: 'went past the end and sprang back');
      expect(harness.overshoot, 0, reason: 'should come to rest at the end');
    },
    // iOS bounces at the end by design; Android must not.
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets('scrolling up just after the bars return keeps them shown', (
    tester,
  ) async {
    final harness = _Harness();
    addTearDown(harness.dispose);
    await tester.pumpWidget(harness.build());

    harness.controller.jumpTo(harness.position.maxScrollExtent);
    await tester.pump();
    // The physics moves the position silently to hold the end in view.
    harness.viewportHeight.value = _barsShown;
    await tester.pump();
    harness.requests.clear();

    await tester.drag(find.byType(ListView), const Offset(0, 40));
    await tester.pumpAndSettle();

    // Comparing positions between notifications read the silent move as
    // scrolling down and hid the bars again.
    expect(harness.requests, isNotEmpty);
    expect(harness.requests, everyElement(ReaderChromeRequest.show));
  });

  testWidgets('scrolling down mid-chapter asks to hide the bars', (
    tester,
  ) async {
    final harness = _Harness();
    addTearDown(harness.dispose);
    await tester.pumpWidget(harness.build());

    await tester.drag(find.byType(ListView), const Offset(0, -200));
    await tester.pumpAndSettle();

    expect(harness.requests, contains(ReaderChromeRequest.hide));
    expect(harness.requests.last, ReaderChromeRequest.hide);
  });
}
