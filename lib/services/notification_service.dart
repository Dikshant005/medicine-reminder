import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/services.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../models/medicine.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _fln = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    tz.initializeTimeZones();
    try {
      final tzInfo = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(tzInfo.identifier));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('UTC'));
    }

    const AndroidInitializationSettings androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    final DarwinInitializationSettings iosInit = const DarwinInitializationSettings(
      requestAlertPermission: true,
      requestSoundPermission: true,
      requestBadgePermission: true,
    );

    final initSettings = InitializationSettings(android: androidInit, iOS: iosInit);
    await _fln.initialize(initSettings);

    if (Platform.isAndroid) {
      final androidPlugin = _fln.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.requestNotificationsPermission();
    }

    _initialized = true;
  }

  Future<void> scheduleDaily(Medicine medicine, {bool allowExactAlarmPermissionPrompt = true}) async {
  if (!_initialized) await init();
  final id = medicine.id ?? medicine.hashCode;

  final now = DateTime.now();
  DateTime scheduledDate = DateTime(
    now.year,
    now.month,
    now.day,
    medicine.hour,
    medicine.minute,
  );
  if (scheduledDate.isBefore(now)) {
    scheduledDate = scheduledDate.add(const Duration(days: 1));
  }
  final tzScheduled = tz.TZDateTime.from(scheduledDate, tz.local);

  const androidDetails = AndroidNotificationDetails(
    'med_reminder_channel',
    'Medicine Reminders',
    channelDescription: 'Daily medicine reminder notifications',
    importance: Importance.max,
    priority: Priority.high,
  );
  const iosDetails = DarwinNotificationDetails();
  const details = NotificationDetails(android: androidDetails, iOS: iosDetails);

  var scheduleMode = AndroidScheduleMode.exactAllowWhileIdle;


  try {
    await _fln.zonedSchedule(
      id,
      'Time to take ${medicine.name}',
      '${medicine.dose} at ${medicine.timeLabel}',
      tzScheduled,
      details,
      androidScheduleMode: scheduleMode,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  } on PlatformException catch (e) {
    if (Platform.isAndroid && e.code == 'exact_alarms_not_permitted') {
      await _fln.zonedSchedule(
        id,
        'Time to take ${medicine.name}',
        '${medicine.dose} at ${medicine.timeLabel}',
        tzScheduled,
        details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
      return;
    }
    rethrow;
  }
}

  Future<void> cancel(int id) async {
    await _fln.cancel(id);
  }
}
