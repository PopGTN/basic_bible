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
  /// False when notifications are not allowed. With [askPermission] false
  /// it never prompts (for rescheduling the user did not just ask for).
  Future<bool> scheduleDaily(
    TimeOfDay time,
    PrayerReminderText text, {
    bool askPermission = true,
  });

  Future<void> cancel();
}

/// The real scheduler: a repeating local notification. On Android it uses
/// an inexact alarm, which may arrive a few minutes late but needs no
/// exact-alarm permission and lets the system batch wake-ups.
///
/// Rescheduling at every app start is cheap when nothing changed: it then
/// only checks that the reminder is still pending, without loading the
/// time-zone database (a large synchronous parse on the UI isolate).
class LocalPrayerReminderScheduler implements PrayerReminderScheduler {
  LocalPrayerReminderScheduler({
    LocalNotifications? notifications,
    SharedPreferences? prefs,
  }) : _notifications = notifications ?? LocalNotifications.instance,
       _prefs = prefs;

  final LocalNotifications _notifications;
  final SharedPreferences? _prefs;
  bool _timeZonesReady = false;

  /// What was last scheduled: time, time zone and text. When all match and
  /// the system still has the reminder, there is nothing to do.
  static const scheduledKey = 'prayer_reminder_scheduled';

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
  Future<bool> scheduleDaily(
    TimeOfDay time,
    PrayerReminderText text, {
    bool askPermission = true,
  }) async {
    if (!isSupported) return false;
    final plugin = _notifications.plugin;
    if (!await _notifications.ensureReady(openActionName: text.openAction) ||
        (askPermission && !await _notifications.requestPermission())) {
      return false;
    }
    try {
      final zone = await _localTimeZoneName();
      final signature = [
        time.hour,
        time.minute,
        zone,
        text.title,
        text.body,
        text.channelName,
      ].join('|');
      if (!askPermission && await _alreadyScheduled(signature)) return true;
      _setUpTimeZones(zone);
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
      await _prefs?.setString(scheduledKey, signature);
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
      await _prefs?.remove(scheduledKey);
      await _notifications.plugin.cancel(id: _id);
    } catch (error) {
      debugPrint('[PrayerReminder] could not cancel: $error');
    }
  }

  Future<bool> _alreadyScheduled(String signature) async {
    final prefs = _prefs;
    if (prefs == null || prefs.getString(scheduledKey) != signature) {
      return false;
    }
    // The system can drop it (app data cleared, notifications reset).
    final pending = await _notifications.plugin.pendingNotificationRequests();
    return pending.any((request) => request.id == _id);
  }

  /// The device's time zone name, e.g. "America/Toronto"; null if unknown.
  Future<String?> _localTimeZoneName() async {
    try {
      return (await FlutterTimezone.getLocalTimezone()).identifier;
    } catch (error) {
      debugPrint('[PrayerReminder] unknown time zone, using UTC: $error');
      return null;
    }
  }

  /// "Every day at 8:00" must follow the device's time zone, including
  /// daylight-saving changes, so the zone is looked up by name. The zone
  /// can change while the app runs (travel), so it is set every time; only
  /// the database is loaded once.
  void _setUpTimeZones(String? zone) {
    if (!_timeZonesReady) {
      tz_data.initializeTimeZones();
      _timeZonesReady = true;
    }
    if (zone == null) return;
    try {
      tz.setLocalLocation(tz.getLocation(zone));
    } catch (error) {
      debugPrint('[PrayerReminder] unknown time zone $zone: $error');
    }
  }
}

/// The next [time] after [now]: later today, or tomorrow.
tz.TZDateTime nextOccurrence(tz.TZDateTime now, TimeOfDay time) {
  tz.TZDateTime at(int day) => tz.TZDateTime(
    now.location,
    now.year,
    now.month,
    day,
    time.hour,
    time.minute,
  );
  final today = at(now.day);
  // The next calendar day, not 24 hours on: across a daylight-saving change
  // those differ by an hour, and the repeat keeps whatever time this gives.
  return today.isAfter(now) ? today : at(now.day + 1);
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
  /// or app language may have changed). Does nothing when it is off, and
  /// never asks for permission: a prompt at app start would come out of
  /// nowhere for someone who turned notifications off in system settings.
  Future<void> refresh(PrayerReminderText text) async {
    if (!state.enabled) return;
    await _scheduler.scheduleDaily(state.time, text, askPermission: false);
  }
}

final prayerReminderSchedulerProvider = Provider<PrayerReminderScheduler>(
  (ref) =>
      LocalPrayerReminderScheduler(prefs: ref.read(sharedPreferencesProvider)),
);

final prayerReminderProvider =
    StateNotifierProvider<PrayerReminderNotifier, PrayerReminderSettings>(
      (ref) => PrayerReminderNotifier(
        ref.read(sharedPreferencesProvider),
        ref.read(prayerReminderSchedulerProvider),
      ),
    );
