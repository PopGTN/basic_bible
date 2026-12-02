import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show TimeOfDay;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:basic_bible/src/services/local_notifications.dart';
import 'package:basic_bible/src/services/shared_preferences_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_10y.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Payload of the reminder notification; tapping it opens the prayer list.
const prayerReminderPayload = 'prayer-reminder';

/// The text of the reminder, in the app's language at scheduling time.
typedef PrayerReminderText = ({
  String title,
  String body,
  String channelName,
  String openAction,
});

/// Puts the daily reminder on the system's schedule. Behind an interface so
/// the settings can be tested without the platform plugin.
abstract interface class PrayerReminderScheduler {
  /// Whether this platform can schedule it (Android, iOS, macOS).
  bool get isSupported;

  /// Schedules the reminder every day at [time], replacing any earlier one.
  /// False when notifications are not allowed.
  Future<bool> scheduleDaily(TimeOfDay time, PrayerReminderText text);

  Future<void> cancel();
}

/// The real scheduler: a repeating local notification. On Android it uses
/// an inexact alarm, which may arrive a few minutes late but needs no
/// exact-alarm permission and lets the system batch wake-ups.
class LocalPrayerReminderScheduler implements PrayerReminderScheduler {
  LocalPrayerReminderScheduler([LocalNotifications? notifications])
    : _notifications = notifications ?? LocalNotifications.instance;

  final LocalNotifications _notifications;
  bool _timeZonesReady = false;

  static const _id = 7001;
  static const _channelId = 'prayer_reminder';

  @override
  bool get isSupported =>
      !kIsWeb &&
      const {
        TargetPlatform.android,
        TargetPlatform.iOS,
        TargetPlatform.macOS,
      }.contains(defaultTargetPlatform);

  @override
  Future<bool> scheduleDaily(TimeOfDay time, PrayerReminderText text) async {
    if (!isSupported) return false;
    final plugin = _notifications.plugin;
    if (!await _notifications.ensureReady(openActionName: text.openAction) ||
        !await _notifications.requestPermission()) {
      return false;
    }
    try {
      await _setUpTimeZones();
      await plugin.zonedSchedule(
        id: _id,
        scheduledDate: nextOccurrence(tz.TZDateTime.now(tz.local), time),
        title: text.title,
        body: text.body,
        payload: prayerReminderPayload,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            text.channelName,
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
          ),
          iOS: const DarwinNotificationDetails(),
          macOS: const DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
      return true;
    } catch (error) {
      debugPrint('[PrayerReminder] could not schedule: $error');
      return false;
    }
  }

  @override
  Future<void> cancel() async {
    if (!isSupported) return;
    try {
      await _notifications.plugin.cancel(id: _id);
    } catch (error) {
      debugPrint('[PrayerReminder] could not cancel: $error');
    }
  }

  /// "Every day at 8:00" must follow the device's time zone, including
  /// daylight-saving changes, so the zone is looked up by name.
  Future<void> _setUpTimeZones() async {
    if (_timeZonesReady) return;
    tz_data.initializeTimeZones();
    try {
      final local = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(local.identifier));
    } catch (error) {
      debugPrint('[PrayerReminder] unknown time zone, using UTC: $error');
    }
    _timeZonesReady = true;
  }
}

/// The next [time] after [now]: later today, or tomorrow.
tz.TZDateTime nextOccurrence(tz.TZDateTime now, TimeOfDay time) {
  var next = tz.TZDateTime(
    now.location,
    now.year,
    now.month,
    now.day,
    time.hour,
    time.minute,
  );
  if (!next.isAfter(now)) next = next.add(const Duration(days: 1));
  return next;
}

/// The reminder as the user set it. Per device: a reminder belongs to the
/// phone you pray with, not to every device on the account.
@immutable
class PrayerReminderSettings {
  const PrayerReminderSettings({required this.enabled, required this.time});

  static const defaultTime = TimeOfDay(hour: 8, minute: 0);

  final bool enabled;
  final TimeOfDay time;
}

class PrayerReminderNotifier extends StateNotifier<PrayerReminderSettings> {
  PrayerReminderNotifier(this._prefs, this._scheduler) : super(_read(_prefs));

  static const enabledKey = 'prayer_reminder_enabled';
  static const timeKey = 'prayer_reminder_minutes';

  final SharedPreferences _prefs;
  final PrayerReminderScheduler _scheduler;

  bool get isSupported => _scheduler.isSupported;

  static PrayerReminderSettings _read(SharedPreferences prefs) {
    final minutes = prefs.getInt(timeKey);
    return PrayerReminderSettings(
      enabled: prefs.getBool(enabledKey) ?? false,
      time: minutes == null || minutes < 0 || minutes >= 24 * 60
          ? PrayerReminderSettings.defaultTime
          : TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
    );
  }

  /// Turns the reminder on at [time] (or the current time). False, and the
  /// reminder stays off, when notifications are not allowed.
  Future<bool> enable(PrayerReminderText text, {TimeOfDay? time}) async {
    final at = time ?? state.time;
    if (!await _scheduler.scheduleDaily(at, text)) return false;
    state = PrayerReminderSettings(enabled: true, time: at);
    await _prefs.setBool(enabledKey, true);
    await _prefs.setInt(timeKey, at.hour * 60 + at.minute);
    return true;
  }

  Future<void> disable() async {
    await _scheduler.cancel();
    state = PrayerReminderSettings(enabled: false, time: state.time);
    await _prefs.setBool(enabledKey, false);
  }

  /// Schedules the saved reminder again, e.g. at app start (the time zone
  /// or app language may have changed). Does nothing when it is off.
  Future<void> refresh(PrayerReminderText text) async {
    if (!state.enabled) return;
    await _scheduler.scheduleDaily(state.time, text);
  }
}

final prayerReminderSchedulerProvider = Provider<PrayerReminderScheduler>(
  (ref) => LocalPrayerReminderScheduler(),
);

final prayerReminderProvider =
    StateNotifierProvider<PrayerReminderNotifier, PrayerReminderSettings>(
      (ref) => PrayerReminderNotifier(
        ref.read(sharedPreferencesProvider),
        ref.read(prayerReminderSchedulerProvider),
      ),
    );
