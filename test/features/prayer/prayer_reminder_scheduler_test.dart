// The real scheduler, against mocked plugin channels: rescheduling at app
// start must be a cheap no-op when nothing changed, and redo the work when
// the time, the time zone or the text did.

import 'package:basic_bible/src/features/prayer/application/prayer_reminder.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _text = (
  title: 'Time to pray',
  body: 'Your prayer list is waiting.',
  channelName: 'Prayer reminder',
  openAction: 'Open',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // The app registers this through the plugin system; tests must do it.
  setUpAll(AndroidFlutterLocalNotificationsPlugin.registerWith);

  late List<String> calls;
  late List<int> pending;
  late String zone;

  setUp(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    calls = [];
    pending = [];
    zone = 'America/Toronto';
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      const MethodChannel('dexterous.com/flutter/local_notifications'),
      (call) async {
        calls.add(call.method);
        switch (call.method) {
          case 'zonedSchedule':
            pending = [7001];
          case 'cancel':
            pending = [];
          case 'pendingNotificationRequests':
            return [
              for (final id in pending) {'id': id, 'title': '', 'body': ''},
            ];
        }
        return true;
      },
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('flutter_timezone'),
      (_) async => zone,
    );
  });

  tearDown(() => debugDefaultTargetPlatformOverride = null);

  Future<LocalPrayerReminderScheduler> scheduler() async {
    SharedPreferences.setMockInitialValues({});
    return LocalPrayerReminderScheduler(
      prefs: await SharedPreferences.getInstance(),
    );
  }

  int schedules() => calls.where((c) => c == 'zonedSchedule').length;
  const eight = TimeOfDay(hour: 8, minute: 0);

  test('an unchanged reminder is not scheduled again at start', () async {
    final reminder = await scheduler();
    expect(await reminder.scheduleDaily(eight, _text), isTrue);
    expect(schedules(), 1);

    expect(
      await reminder.scheduleDaily(eight, _text, askPermission: false),
      isTrue,
    );
    expect(schedules(), 1);
  });

  test('a new time, time zone or text schedules it again', () async {
    final reminder = await scheduler();
    await reminder.scheduleDaily(eight, _text);

    await reminder.scheduleDaily(
      const TimeOfDay(hour: 9, minute: 0),
      _text,
      askPermission: false,
    );
    expect(schedules(), 2);

    zone = 'Europe/London';
    await reminder.scheduleDaily(
      const TimeOfDay(hour: 9, minute: 0),
      _text,
      askPermission: false,
    );
    expect(schedules(), 3);

    await reminder.scheduleDaily(const TimeOfDay(hour: 9, minute: 0), (
      title: 'Zeit zum Beten',
      body: _text.body,
      channelName: _text.channelName,
      openAction: _text.openAction,
    ), askPermission: false);
    expect(schedules(), 4);
  });

  test('schedules again if the system dropped the reminder', () async {
    final reminder = await scheduler();
    await reminder.scheduleDaily(eight, _text);
    pending = [];
    await reminder.scheduleDaily(eight, _text, askPermission: false);
    expect(schedules(), 2);
  });

  test('turning it off forgets what was scheduled', () async {
    final reminder = await scheduler();
    await reminder.scheduleDaily(eight, _text);
    await reminder.cancel();
    // Even if the system still listed it, a cancelled reminder is redone.
    pending = [7001];
    await reminder.scheduleDaily(eight, _text, askPermission: false);
    expect(schedules(), 2);
  });
}
