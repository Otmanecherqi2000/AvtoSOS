import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/register_screen.dart';
import 'screens/dashboard_screen.dart';
import 'services/background_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeBackgroundService();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  // التحقق من حالة تسجيل الدخول والأرقام المخزنة محلياً
  final prefs = await SharedPreferences.getInstance();
  final bool isLoggedIn = prefs.getBool('is_logged_in') ?? false;
  final List<String> savedContacts =
      prefs.getStringList('emergency_contacts') ?? [];

  runApp(
    AutoSosApp(
      isLoggedIn: isLoggedIn && savedContacts.isNotEmpty,
      contacts: savedContacts,
    ),
  );
}

class AutoSosApp extends StatelessWidget {
  final bool isLoggedIn;
  final List<String> contacts;

  const AutoSosApp({
    super.key,
    required this.isLoggedIn,
    required this.contacts,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'АвтоSOS',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF7F8FA),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFB31217),
          primary: const Color(0xFFB31217),
        ),
      ),
      // إذا كان مسجلاً يفتح Dashboard، وإن لم يكن يفتح شاشة التسجيل
      home: isLoggedIn
          ? DashboardScreen(emergencyContacts: contacts)
          : const RegisterScreen(),
    );
  }
}
