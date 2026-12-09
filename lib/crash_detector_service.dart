// ignore_for_file: unused_field, unused_import

import 'dart:async';
import 'dart:math';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

class CrashDetectorService {
  // عتبة قوة الصدمة والحد الأدنى للسرعة
  static const double crashThresholdG = 2.0; // تسارع يفوق 4g
  static const double minDrivingSpeedKmH = 0.0; // سرعة سابقة تفوق 20 كم/س

  StreamSubscription? _accelSub;
  StreamSubscription? _gyroSub;
  StreamSubscription? _posSub;

  double _lastSpeed = 0.0;
  Position? _lastPosition;
  double _lastGyroMagnitude = 0.0;
  bool _isMonitoring = false;

  Function(double impactG, double speed, Position? pos)? onCrashDetected;

  void startMonitoring() {
    _isMonitoring = true;

    // 1. مراقبة الموقع والسرعة عبر GPS
    _posSub =
        Geolocator.getPositionStream(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
          ),
        ).listen((Position position) {
          _lastSpeed = position.speed * 3.6; // تحويل من م/ث إلى كم/س
          _lastPosition = position;
        });

    // 2. مراقبة الجيروسكوب عبر الدالة الحديثة
    _gyroSub = gyroscopeEventStream().listen((GyroscopeEvent event) {
      _lastGyroMagnitude = sqrt(
        event.x * event.x + event.y * event.y + event.z * event.z,
      );
    });

    // 3. مراقبة التسارع عبر الدالة الحديثة
    _accelSub = accelerometerEventStream().listen((AccelerometerEvent event) {
      if (!_isMonitoring) return;

      // حساب التسارع الكلي
      double totalAccelMs2 = sqrt(
        event.x * event.x + event.y * event.y + event.z * event.z,
      );
      double totalAccelG = totalAccelMs2 / 9.80665;

      // شرط كشف الحادث
      if (totalAccelG > crashThresholdG && _lastSpeed >= minDrivingSpeedKmH) {
        _triggerCrashProtocol(totalAccelG);
      }
    });
  }

  void _triggerCrashProtocol(double impactG) {
    _isMonitoring = false;
    if (onCrashDetected != null) {
      onCrashDetected!(impactG, _lastSpeed, _lastPosition);
    }
  }

  // إرسال رسالة الاستغاثة
  // إرسال رسالة الاستغاثة
  Future<void> sendEmergencySms(
    List<String> phoneNumbers,
    Position? position,
  ) async {
    String locationUrl = position != null
        ? "https://maps.google.com/?q=${position.latitude},${position.longitude}"
        : "Координаты не определены";

    String message =
        "[АвтоSOS] Внимание! Зафиксировано ДТП. Мои координаты: $locationUrl";
    String encodedMessage = Uri.encodeComponent(message);

    for (String phone in phoneNumbers) {
      final Uri smsUri = Uri.parse('sms:$phone?body=$encodedMessage');
      try {
        if (await canLaunchUrl(smsUri)) {
          await launchUrl(smsUri);
        }
      } catch (e) {
        // تجاهل الخطأ عند التعذر
      }
    }
  }

  void stopMonitoring() {
    _isMonitoring = false;
    _accelSub?.cancel();
    _gyroSub?.cancel();
    _posSub?.cancel();
  }
}
