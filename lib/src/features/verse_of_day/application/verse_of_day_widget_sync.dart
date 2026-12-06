import 'dart:async';

import 'package:basic_bible/src/features/reader/application/view_models/reader_session_view_models.dart';
import 'package:basic_bible/src/features/verse_of_day/application/local_date_view_model.dart';
import 'package:basic_bible/src/features/verse_of_day/application/verse_of_day_view_model.dart';
import 'package:basic_bible/src/features/verse_of_day/data/verse_of_day_widget_payload.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';

/// Names shared with the native widget code. Change them on both sides.
abstract final class VerseOfDayWidgetIds {
  /// Key of the JSON payload in the widget's shared storage.
  static const payloadKey = 'verse_of_day_payload';

  /// Android `AppWidgetProvider` class (see `AndroidManifest.xml`).
  static const androidProvider =
      'ca.joshuamc.basic_bible.VerseOfDayWidgetProvider';

  /// iOS WidgetKit `kind` (see `ios/VerseOfDayWidget/`).
  static const iOSKind = 'VerseOfDayWidget';

  /// iOS App Group shared by the app and the widget extension.
  static const iOSAppGroup = 'group.ca.joshuamc.basic_bible';
}

/// The few calls the sync needs from the platform, so tests need no plugin.
abstract interface class VerseOfDayWidgetStore {
  Future<String?> readPayload();
  Future<void> writePayload(String payload);
  Future<void> refreshWidget();
}

class HomeWidgetVerseOfDayStore implements VerseOfDayWidgetStore {
  bool _appGroupSet = false;

  Future<void> _ensureAppGroup() async {
    if (_appGroupSet || defaultTargetPlatform != TargetPlatform.iOS) return;
    await HomeWidget.setAppGroupId(VerseOfDayWidgetIds.iOSAppGroup);
    _appGroupSet = true;
  }

  @override
  Future<String?> readPayload() async {
    await _ensureAppGroup();
    return HomeWidget.getWidgetData<String>(VerseOfDayWidgetIds.payloadKey);
  }

  @override
  Future<void> writePayload(String payload) async {
    await _ensureAppGroup();
    await HomeWidget.saveWidgetData<String>(
      VerseOfDayWidgetIds.payloadKey,
      payload,
    );
  }

  @override
  Future<void> refreshWidget() => HomeWidget.updateWidget(
    qualifiedAndroidName: VerseOfDayWidgetIds.androidProvider,
    iOSName: VerseOfDayWidgetIds.iOSKind,
  );
}

/// Loads the verse for one local date, or null if it cannot be shown.
typedef VerseLoader = Future<VerseOfDay?> Function(LocalDate date);

/// Writes the next [days] days of verses for the home-screen widget.
class VerseOfDayWidgetSync {
  VerseOfDayWidgetSync({
    required VerseOfDayWidgetStore store,
    required VerseLoader loadVerse,
    this.days = 7,
  }) : _store = store,
       _loadVerse = loadVerse;

  final VerseOfDayWidgetStore _store;
  final VerseLoader _loadVerse;

  /// How many days ahead the widget can roll over without the app. A week
  /// covers someone who does not open the app for a while; it costs one
  /// chapter read per day (about 3 ms each on the bundled KJV).
  final int days;

  /// Returns true if the widget was given new data. Never throws: the widget
  /// is a nice-to-have and must not disturb the app.
  Future<bool> sync(LocalDate today) async {
    try {
      final verses = <WidgetVerse>[];
      for (var offset = 0; offset < days; offset++) {
        // DateTime handles month/year ends and leap years.
        final day = DateTime(today.year, today.month, today.day + offset);
        final date = (year: day.year, month: day.month, day: day.day);
        final verse = await _loadVerse(date);
        if (verse == null) continue;
        verses.add(
          WidgetVerse(
            year: date.year,
            month: date.month,
            day: date.day,
            text: verse.text,
            reference: verse.referenceLabel,
            translation: verse.translationId.toUpperCase(),
          ),
        );
      }
      if (verses.isEmpty) return false;

      final payload = encodeWidgetPayload(verses);
      if (payload == await _store.readPayload()) return false;
      await _store.writePayload(payload);
      await _store.refreshWidget();
      return true;
    } catch (error, stack) {
      debugPrint('Verse of the Day widget: sync failed: $error\n$stack');
      return false;
    }
  }
}

/// Only Android has the widget wired up; iOS needs the Xcode steps in
/// `docs/verse_of_day_widget.md` first. Web and desktop have no such widget.
bool get verseOfDayWidgetSupported =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

final verseOfDayWidgetStoreProvider = Provider<VerseOfDayWidgetStore>(
  (ref) => HomeWidgetVerseOfDayStore(),
);

/// Keeps the home-screen widget current: re-syncs when the date, the reader's
/// translation or the verse list changes. Watch it once from the app root.
///
/// Waits [startupDelay] before the first sync so it never competes with the
/// app's first frames, and coalesces bursts of changes into one sync.
final verseOfDayWidgetUpdaterProvider = Provider.autoDispose<void>((ref) {
  if (!verseOfDayWidgetSupported) return;

  final today = ref.watch(localDateProvider);
  final translationId = ref.watch(currentTranslationProvider);
  // Rebuild (and so re-sync) when a downloaded list replaces the cached one.
  ref.watch(verseOfDayScheduleProvider);

  final sync = VerseOfDayWidgetSync(
    store: ref.watch(verseOfDayWidgetStoreProvider),
    loadVerse: (date) async {
      // A listener keeps the auto-disposing verse provider alive until its
      // future completes; a plain read would let it be disposed mid-load.
      final subscription = ref.listen(
        verseOfDayProvider((
          translationId: translationId,
          year: date.year,
          month: date.month,
          day: date.day,
        )).future,
        (_, _) {},
      );
      try {
        return await subscription.read();
      } finally {
        subscription.close();
      }
    },
  );
  final timer = Timer(verseOfDayWidgetStartupDelay, () => sync.sync(today));
  ref.onDispose(timer.cancel);
}, dependencies: [currentTranslationProvider]);

/// Long enough to stay clear of start-up work, short enough that the widget is
/// right within seconds of opening the app.
const Duration verseOfDayWidgetStartupDelay = Duration(seconds: 3);
