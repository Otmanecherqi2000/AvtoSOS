// ignore_for_file: deprecated_member_use, use_build_context_synchronously

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:geolocator/geolocator.dart';
import '../crash_alert_screen.dart';
import 'settings_screen.dart';

class DashboardScreen extends StatefulWidget {
  final List<String> emergencyContacts;

  const DashboardScreen({super.key, required this.emergencyContacts});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _isProtectionActive = false;
  double _currentSpeed = 0.0;
  String _gpsStatus = 'Поиск GPS...';
  StreamSubscription<Position>? _positionStream;
  StreamSubscription? _crashSubscription;

  @override
  void initState() {
    super.initState();
    _initGpsTracker();
    _listenToBackgroundCrash();
  }

  // 1. الاستماع لإشارة الحادث القادمة من خدمة الخلفية
  void _listenToBackgroundCrash() {
    _crashSubscription = FlutterBackgroundService().on('crash_detected').listen(
      (event) async {
        if (!mounted) return;

        // قراءة قوة الصدمة المرسلة من الخلفية (أو قيمة افتراضية 3.5g)
        double impact = 3.5;
        if (event != null && event['acceleration'] != null) {
          impact = (event['acceleration'] as num).toDouble() / 9.8;
        }

        // الحصول على آخر موقع معروف أو الموقع الحالي
        Position? currentPos = await Geolocator.getLastKnownPosition();
        currentPos ??= await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
        );

        if (!mounted) return;

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CrashAlertScreen(
              emergencyContacts: widget.emergencyContacts,
              position: currentPos,
              impactG: impact,
            ),
          ),
        );
      },
    );
  }

  // 2. متابعة السرعة الحية عبر GPS
  void _initGpsTracker() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always) {
      setState(() => _gpsStatus = 'GPS Активен');

      _positionStream =
          Geolocator.getPositionStream(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.high,
              distanceFilter: 2,
            ),
          ).listen((Position position) {
            if (mounted) {
              setState(() {
                // تحويل السرعة من m/s إلى km/h
                _currentSpeed = position.speed > 0
                    ? (position.speed * 3.6)
                    : 0.0;
              });
            }
          });
    } else {
      setState(() => _gpsStatus = 'Нет доступа к GPS');
    }
  }

  // 3. تشغيل أو إيقاف خدمة الخلفية عند الضغط على الزر الرئيسي
  void _toggleProtection() async {
    final service = FlutterBackgroundService();

    if (_isProtectionActive) {
      // إيقاف الخدمة في الخلفية وإزالة الإشعار
      service.invoke('stopService');
      setState(() {
        _isProtectionActive = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Мониторинг безопасности остановлен / تم إيقاف المراقبة',
          ),
          backgroundColor: Color(0xFF6C757D),
        ),
      );
    } else {
      // تشغيل خدمة الخلفية وإظهار الإشعار الدائم
      await service.startService();
      setState(() {
        _isProtectionActive = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Режим защиты запущен в фоновом режиме / الحماية تعمل في الخلفية',
          ),
          backgroundColor: Color(0xFF2E7D32),
        ),
      );
    }
  }

  // 4. زر تجربة محاكاة الحادث يدوياً للتأكد
  void _simulateCrashTest() async {
    // جلب الموقع الحالي أو موقع افتراضي للتجربة السريعة
    Position? currentPos = await Geolocator.getLastKnownPosition();
    try {
      currentPos ??= await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.low,
      ).timeout(const Duration(seconds: 2));
    } catch (_) {
      // موقع احتياطي في حال تأخر الـ GPS أثناء الاختبار
      currentPos = Position(
        longitude: 45.0,
        latitude: 53.2,
        timestamp: DateTime.now(),
        accuracy: 10.0,
        altitude: 150.0,
        altitudeAccuracy: 1.0,
        heading: 0.0,
        headingAccuracy: 1.0,
        speed: 0.0,
        speedAccuracy: 1.0,
      );
    }

    if (!mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CrashAlertScreen(
          emergencyContacts: widget.emergencyContacts,
          position: currentPos,
          impactG: 4.2, // قيمة تجريبية قوية للصدمة في وضع التيست
        ),
      ),
    );
  }

  @override
  void dispose() {
    _positionStream?.cancel();
    _crashSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        title: const Text(
          'АвтоSOS Мониторинг',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF2B2D42),
        elevation: 0.5,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
          child: Column(
            children: [
              // كارت حالة النظام والـ GPS
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE9ECEF)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.satellite_alt_rounded,
                          color: _gpsStatus == 'GPS Активен'
                              ? const Color(0xFF2E7D32)
                              : Colors.orange,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _gpsStatus,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2B2D42),
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _isProtectionActive
                            ? const Color(0xFFE8F5E9)
                            : const Color(0xFFFFEBEE),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _isProtectionActive ? 'АКТИВЕН' : 'ОСТАНОВЛЕН',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: _isProtectionActive
                              ? const Color(0xFF2E7D32)
                              : const Color(0xFFB31217),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // عداد السرعة الدائري
              Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  border: Border.all(
                    color: _isProtectionActive
                        ? const Color(0xFFB31217)
                        : const Color(0xFFCED4DA),
                    width: 6,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color:
                          (_isProtectionActive
                                  ? const Color(0xFFB31217)
                                  : Colors.black)
                              .withOpacity(0.08),
                      blurRadius: 20,
                      spreadRadius: 4,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _currentSpeed.toStringAsFixed(0),
                      style: const TextStyle(
                        fontSize: 54,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2B2D42),
                      ),
                    ),
                    const Text(
                      'КМ / Ч',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF6C757D),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              Text(
                _isProtectionActive
                    ? 'Фоновый мониторинг включен\n(Приложение можно свернуть)'
                    : 'Нажмите «СТАРТ ПОЕЗДКИ» для активации',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: _isProtectionActive
                      ? const Color(0xFF2E7D32)
                      : const Color(0xFF6C757D),
                  fontWeight: FontWeight.w600,
                ),
              ),

              const Spacer(),

              // زر التشغيل والإيقاف الرئيسي
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isProtectionActive
                        ? const Color(0xFF2B2D42)
                        : const Color(0xFFB31217),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(27),
                    ),
                    elevation: 2,
                  ),
                  onPressed: _toggleProtection,
                  icon: Icon(
                    _isProtectionActive
                        ? Icons.stop_rounded
                        : Icons.play_arrow_rounded,
                    color: Colors.white,
                  ),
                  label: Text(
                    _isProtectionActive ? 'ЗАВЕРШИТЬ ПОЕЗДКУ' : 'СТАРТ ПОЕЗДКИ',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // زر محاكاة الحادث للاختبار السريع
              SizedBox(
                width: double.infinity,
                height: 44,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFFB31217)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22),
                    ),
                  ),
                  onPressed: _simulateCrashTest,
                  icon: const Icon(
                    Icons.warning_amber_rounded,
                    color: Color(0xFFB31217),
                    size: 18,
                  ),
                  label: const Text(
                    'ТЕСТ: СИМУЛЯЦИЯ ДТП (SOS)',
                    style: TextStyle(
                      color: Color(0xFFB31217),
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}
