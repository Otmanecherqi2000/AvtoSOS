// ignore_for_file: dead_code, deprecated_member_use, unused_field

import 'dart:async';
import 'package:auto_sos/screens/sos_sent_screen.dart';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:geolocator/geolocator.dart';
import 'package:vibration/vibration.dart';
import '../crash_detector_service.dart';

class CrashAlertScreen extends StatefulWidget {
  final double impactG;
  final Position? position;
  final List<String> emergencyContacts;

  const CrashAlertScreen({
    super.key,
    required this.impactG,
    required this.position,
    required this.emergencyContacts,
  });

  @override
  State<CrashAlertScreen> createState() => _CrashAlertScreenState();
}

class _CrashAlertScreenState extends State<CrashAlertScreen> {
  int _secondsLeft = 20;
  Timer? _timer;
  final CrashDetectorService _service = CrashDetectorService();
  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _startAlarm();
    _startCountdown();
  }

  // تشغيل صفارة الإنذار والاهتزاز
  void _startAlarm() async {
    // ضبط الصوت ليعمل كمنبه متكرر
    await _audioPlayer.setReleaseMode(ReleaseMode.loop);

    // تشغيل نغمة صفارة إنذار طوارئ
    await _audioPlayer.play(
      UrlSource('https://actions.google.com/sounds/v1/alarms/alarm_clock.ogg'),
    );

    // الاهتزاز
    if (await Vibration.hasVibrator()) {
      Vibration.vibrate(pattern: [500, 1000, 500, 1000], repeat: 0);
    }
  }

  void _stopAlarm() {
    _audioPlayer.stop();
    Vibration.cancel();
  }

  void _startCountdown() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsLeft > 1) {
        setState(() => _secondsLeft--);
      } else {
        _timer?.cancel();
        _sendHelpAndFinish();
      }
    });
  }

  void _sendHelpAndFinish() async {
    _timer?.cancel();
    _stopAlarm(); // إيقاف الصوت عند الإرسال

    await _service.sendEmergencySms(widget.emergencyContacts, widget.position);
    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => SosSentScreen(
          position: widget.position,
          emergencyContacts: widget.emergencyContacts,
        ),
      ),
    );
  }

  void _cancelAlert() {
    _timer?.cancel();
    _stopAlarm(); // إيقاف الصوت فوراً عند تأكيد السلامة
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _stopAlarm();
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'ОБНАРУЖЕНО СТОЛКНОВЕНИЕ!\nCRASH DETECTED!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFFB31217),
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 30),
              Container(
                width: 170,
                height: 170,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFE53935), width: 7),
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.red.withOpacity(0.2),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$_secondsLeft',
                        style: const TextStyle(
                          fontSize: 54,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFB31217),
                        ),
                      ),
                      const Text(
                        'СЕКУНД / SEC',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 30),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE2E4E8)),
                ),
                child: Column(
                  children: [
                    Text(
                      widget.impactG > 0
                          ? 'Сила удара: ${widget.impactG.toStringAsFixed(1)}g'
                          : 'Ручной вызов SOS (Тест)',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      widget.position != null
                          ? 'Координаты: ${widget.position!.latitude.toStringAsFixed(4)}, ${widget.position!.longitude.toStringAsFixed(4)}'
                          : 'Определение координат...',
                      style: const TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              // زر أنا بخير وإيقاف الرنين
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2E7D32),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26),
                    ),
                  ),
                  onPressed: _cancelAlert,
                  icon: const Icon(
                    Icons.check_circle_outline,
                    color: Colors.white,
                  ),
                  label: const Text(
                    'Я В ПОРЯДКЕ / I AM OK',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              // زر الإرسال الفوري
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFB31217),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26),
                    ),
                  ),
                  onPressed: _sendHelpAndFinish,
                  child: const Text(
                    'ОТПРАВИТЬ SOS СЕЙЧАС',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
