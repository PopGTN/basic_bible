import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// The system notification plugin, set up once for every feature that
/// shows notifications (translation downloads, the prayer reminder).
///
/// Setup never asks for permission; [requestPermission] does that, when a
/// feature first needs it, so the app never prompts at start.
class LocalNotifications {
  LocalNotifications._();

  static final LocalNotifications instance = LocalNotifications._();

  final FlutterLocalNotificationsPlugin plugin =
      FlutterLocalNotificationsPlugin();

  Future<bool>? _ready;
  final _taps = StreamController<String>.broadcast();

  /// Payloads of notifications the user tapped while the app was running.
  Stream<String> get taps => _taps.stream;

  /// Initialises the plugin once. Never throws: an unavailable plugin (web,
  /// tests) just means no notifications. [openActionName] labels the
  /// default action on Linux.
  Future<bool> ensureReady({
    required String openActionName,
  }) => _ready ??= () async {
    if (kIsWeb) return false;
    try {
      const darwin = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      await plugin.initialize(
        settings: InitializationSettings(
          android: const AndroidInitializationSettings('@mipmap/launcher_icon'),
          iOS: darwin,
          macOS: darwin,
          linux: LinuxInitializationSettings(defaultActionName: openActionName),
          windows: WindowsInitializationSettings(
            appName: 'Basic Bible',
            appUserModelId: 'ca.joshuamc.basic_bible',
            guid: '6f1d0a35-6b1f-4d43-9f3e-2a7c0b5d9e41',
          ),
        ),
        onDidReceiveNotificationResponse: (response) {
          final payload = response.payload;
          if (payload != null) _taps.add(payload);
        },
      );
      return true;
    } catch (error) {
      debugPrint('[LocalNotifications] unavailable: $error');
      return false;
    }
  }();

  /// Asks for permission to show notifications (Android 13+, Apple). True
  /// when granted, or when the platform needs no permission.
  Future<bool> requestPermission() async {
    try {
      final android = plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (android != null) {
        return await android.requestNotificationsPermission() ?? true;
      }
      final ios = plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      if (ios != null) {
        return await ios.requestPermissions(alert: true, sound: true) ?? false;
      }
      final macos = plugin
          .resolvePlatformSpecificImplementation<
            MacOSFlutterLocalNotificationsPlugin
          >();
      if (macos != null) {
        return await macos.requestPermissions(alert: true, sound: true) ??
            false;
      }
      return true;
    } catch (error) {
      debugPrint('[LocalNotifications] permission request failed: $error');
      return false;
    }
  }

  /// The payload of the notification that launched the app, if any.
  Future<String?> launchPayload() async {
    try {
      final details = await plugin.getNotificationAppLaunchDetails();
      return details?.didNotificationLaunchApp == true
          ? details!.notificationResponse?.payload
          : null;
    } catch (_) {
      return null;
    }
  }
}
