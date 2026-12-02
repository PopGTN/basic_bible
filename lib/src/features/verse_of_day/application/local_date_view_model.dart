import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A calendar date in the reader's own time zone.
typedef LocalDate = ({int year, int month, int day});

/// How long until the next local midnight, when the date changes.
///
/// Built from the local calendar (not a fixed 24 hours) so it stays right on
/// the days the clocks change.
Duration timeUntilNextLocalDay(DateTime now) =>
    DateTime(now.year, now.month, now.day + 1).difference(now);

LocalDate _today() {
  final now = DateTime.now();
  return (year: now.year, month: now.month, day: now.day);
}

/// Today's local date. It changes by itself at midnight, and when the app
/// comes back to the foreground (timers do not run while it is suspended), so
/// anything that watches it never shows yesterday's verse.
final localDateProvider =
    NotifierProvider.autoDispose<LocalDateNotifier, LocalDate>(
      LocalDateNotifier.new,
    );

class LocalDateNotifier extends Notifier<LocalDate>
    with WidgetsBindingObserver {
  Timer? _timer;

  @override
  LocalDate build() {
    WidgetsBinding.instance.addObserver(this);
    ref.onDispose(() {
      WidgetsBinding.instance.removeObserver(this);
      _timer?.cancel();
    });
    _schedule();
    return _today();
  }

  void _schedule() {
    _timer?.cancel();
    _timer = Timer(
      timeUntilNextLocalDay(DateTime.now()) + const Duration(seconds: 1),
      _refresh,
    );
  }

  void _refresh() {
    final today = _today();
    if (today != state) state = today;
    _schedule();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState lifecycle) {
    if (lifecycle == AppLifecycleState.resumed) _refresh();
  }
}
