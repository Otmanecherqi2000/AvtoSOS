// ignore_for_file: unused_import, deprecated_member_use

import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:sensors_plus/sensors_plus.dart';

const String notificationChannelId = 'auto_sos_foreground';
const int notificationId = 888;

Future<void> initializeBackgroundService() async {
  final service = FlutterBackgroundService();

  const AndroidNotificationChannel channel = AndroidNotificationChannel(
    notificationChannelId,
    'АвтоSOS Защита',
    description: 'Фоновый мониторинг датчиков ДТП',
    importance:
        Importance.low, // لتجنب إزعاج السائق بأصوات متكررة للإشعار الدائم
  );

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >()
      ?.createNotificationChannel(channel);

  await service.configure(
    androidConfiguration: AndroidConfiguration(
      onStart: onStart,
      autoStart: false, // يبدأ عند تفعيل زر الحماية من طرف السائق
      isForegroundMode: true,
      notificationChannelId: notificationChannelId,
      initialNotificationTitle: 'АвтоSOS: Режим защиты активен',
      initialNotificationContent: 'Идет мониторинг датчиков движения...',
      foregroundServiceNotificationId: notificationId,
    ),
    iosConfiguration: IosConfiguration(autoStart: false, onForeground: onStart),
  );
}

// نقطة الدخول المستقلة التي تعمل في الخلفية
@pragma('vm:entry-point')
void onStart(ServiceInstance service) async {
  DartPluginRegistrant.ensureInitialized();

  service.on('stopService').listen((event) {
    service.stopSelf();
  });

  // التصحيح: استخدام userAccelerometerEventStream مع UserAccelerometerEvent
  userAccelerometerEventStream().listen((UserAccelerometerEvent event) {
    double acceleration = event.x.abs() + event.y.abs() + event.z.abs();

    if (acceleration > 35.0) {
      service.invoke('crash_detected', {
        'acceleration': acceleration,
        'timestamp': DateTime.now().toIso8601String(),
      });
    }
  });
}
