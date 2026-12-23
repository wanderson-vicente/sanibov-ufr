import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../core/constants.dart';
import '../core/date_utils.dart';
import '../domain/models/alerta.dart';

abstract class LocalNotificationService {
  bool get permissionGranted;
  String get currentTimezone;

  Future<void> initialize({String timezoneName = AppConstants.defaultTimezone});
  Future<void> setTimezone(String timezoneName);
  Future<bool> requestPermission();
  Future<void> scheduleAlert(Alerta alerta);
  Future<void> cancelAlert(int alertId);
  Future<void> cancelAll();
  Future<void> rescheduleAll(List<Alerta> alerts);
}

class FlutterLocalNotificationService implements LocalNotificationService {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  bool _permissionGranted = true;
  String _timezone = AppConstants.defaultTimezone;

  @override
  bool get permissionGranted => _permissionGranted;

  @override
  String get currentTimezone => _timezone;

  @override
  Future<void> initialize({
    String timezoneName = AppConstants.defaultTimezone,
  }) async {
    tz_data.initializeTimeZones();
    await setTimezone(timezoneName);

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const settings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
    );

    try {
      await _plugin.initialize(settings: settings);
      _initialized = true;
    } catch (_) {
      _initialized = false;
    }
  }

  @override
  Future<void> setTimezone(String timezoneName) async {
    try {
      tz.setLocalLocation(tz.getLocation(timezoneName));
      _timezone = timezoneName;
    } catch (_) {
      tz.setLocalLocation(tz.getLocation(AppConstants.defaultTimezone));
      _timezone = AppConstants.defaultTimezone;
    }
  }

  @override
  Future<bool> requestPermission() async {
    if (!_initialized) return false;
    try {
      if (Platform.isAndroid) {
        final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        final granted = await androidPlugin?.requestNotificationsPermission();
        _permissionGranted = granted ?? true;
        return _permissionGranted;
      }
      if (Platform.isIOS) {
        final iosPlugin = _plugin.resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();
        final granted = await iosPlugin?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
        _permissionGranted = granted ?? false;
        return _permissionGranted;
      }
      return true;
    } catch (_) {
      _permissionGranted = false;
      return false;
    }
  }

  @override
  Future<void> scheduleAlert(Alerta alerta) async {
    if (!_initialized || alerta.id == null) return;
    if (alerta.status != 'pendente') {
      await cancelAlert(alerta.id!);
      return;
    }

    final parsedDate = AppDateUtils.parseIsoDate(alerta.dataDisparo);
    if (parsedDate == null) return;

    final scheduled = tz.TZDateTime(
      tz.local,
      parsedDate.year,
      parsedDate.month,
      parsedDate.day,
      8, // 08:00 local time
    );

    final now = tz.TZDateTime.now(tz.local);
    if (!scheduled.isAfter(now)) return;

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'sanibov_alerts',
        'Alertas Sanitários',
        channelDescription:
            'Lembretes locais de vacinação, declaração e tratamentos.',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );

    try {
      await _plugin.zonedSchedule(
        id: alerta.id!,
        title: alerta.titulo,
        body: alerta.mensagem,
        scheduledDate: scheduled,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } catch (_) {
      // Safe fallback when exact alarms or notifications are denied by OS.
    }
  }

  @override
  Future<void> cancelAlert(int alertId) async {
    if (!_initialized) return;
    try {
      await _plugin.cancel(id: alertId);
    } catch (_) {}
  }

  @override
  Future<void> cancelAll() async {
    if (!_initialized) return;
    try {
      await _plugin.cancelAll();
    } catch (_) {}
  }

  @override
  Future<void> rescheduleAll(List<Alerta> alerts) async {
    if (!_initialized) return;
    await cancelAll();
    for (final alerta in alerts) {
      await scheduleAlert(alerta);
    }
  }
}

class NoopNotificationService implements LocalNotificationService {
  String _timezone = AppConstants.defaultTimezone;

  @override
  bool get permissionGranted => true;

  @override
  String get currentTimezone => _timezone;

  @override
  Future<void> initialize({
    String timezoneName = AppConstants.defaultTimezone,
  }) async {
    _timezone = timezoneName;
  }

  @override
  Future<void> setTimezone(String timezoneName) async {
    _timezone = timezoneName;
  }

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<void> scheduleAlert(Alerta alerta) async {}

  @override
  Future<void> cancelAlert(int alertId) async {}

  @override
  Future<void> cancelAll() async {}

  @override
  Future<void> rescheduleAll(List<Alerta> alerts) async {}
}
