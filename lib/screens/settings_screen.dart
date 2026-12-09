// ignore_for_file: deprecated_member_use, unused_import, duplicate_import, use_build_context_synchronously

import 'package:flutter/material.dart';
import 'register_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'register_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _selectedLang = 'Русский';
  String _sensitivity = 'Средняя'; // منخفضة / متوسطة / عالية
  int _timerSeconds = 20;
  bool _autoSms = true;

  void _logOut() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Выход из аккаунта / Log Out'),
        content: const Text('Вы уверены, что хотите выйти из приложения?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Отмена', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFB31217),
            ),
            onPressed: () async {
              // مسح حالة تسجيل الدخول من الذاكرة
              final prefs = await SharedPreferences.getInstance();
              await prefs.setBool('is_logged_in', false);

              if (!mounted) return;
              Navigator.pop(ctx);
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const RegisterScreen()),
                (route) => false,
              );
            },
            child: const Text('Выйти', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        title: const Text(
          'История и Настройки',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0.5,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // سجل الرحلات السابق
            const Text(
              'ИСТОРИЯ ПОЕЗДОК / TRIP HISTORY',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Color(0xFF6C757D),
              ),
            ),
            const SizedBox(height: 10),
            _buildHistoryCard(
              icon: Icons.check_circle_outline,
              iconColor: const Color(0xFF2E7D32),
              title: 'Поездка завершена (Безопасно)',
              subtitle:
                  'Маршрут: Центр ➔ Дом | 14.2 км\nМакс. скорость: 68 км/ч | Время: 22 мин',
            ),
            const SizedBox(height: 10),
            _buildHistoryCard(
              icon: Icons.warning_amber_rounded,
              iconColor: const Color(0xFFB31217),
              title: 'Зафиксировано резкое торможение',
              subtitle:
                  'Ускорение: 2.1g\n(Ложное срабатывание отменено пользователем)',
            ),
            const SizedBox(height: 24),

            // قسم إعدادات النظام
            const Text(
              'НАСТРОЙКИ СИСТЕМЫ / SETTINGS',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Color(0xFF6C757D),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE9ECEF)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // لغة التطبيق
                  const Text(
                    'Язык интерфейса / Language:',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _buildChoiceChip(
                        'Русский',
                        _selectedLang == 'Русский',
                        (val) => setState(() => _selectedLang = 'Русский'),
                      ),
                      const SizedBox(width: 8),
                      _buildChoiceChip(
                        'English',
                        _selectedLang == 'English',
                        (val) => setState(() => _selectedLang = 'English'),
                      ),
                    ],
                  ),
                  const Divider(height: 28),

                  // حساسية المستشعرات
                  const Text(
                    'Чувствительность датчиков (ДТП):',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _buildChoiceChip(
                        'Низкая',
                        _sensitivity == 'Низкая',
                        (val) => setState(() => _sensitivity = 'Низкая'),
                      ),
                      const SizedBox(width: 6),
                      _buildChoiceChip(
                        'Средняя',
                        _sensitivity == 'Средняя',
                        (val) => setState(() => _sensitivity = 'Средняя'),
                      ),
                      const SizedBox(width: 6),
                      _buildChoiceChip(
                        'Высокая',
                        _sensitivity == 'Высокая',
                        (val) => setState(() => _sensitivity = 'Высокая'),
                      ),
                    ],
                  ),
                  const Divider(height: 28),

                  // وقت المؤقت التنازلي
                  const Text(
                    'Время таймера отмены:',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _buildChoiceChip(
                        '15 сек',
                        _timerSeconds == 15,
                        (val) => setState(() => _timerSeconds = 15),
                      ),
                      const SizedBox(width: 8),
                      _buildChoiceChip(
                        '20 сек',
                        _timerSeconds == 20,
                        (val) => setState(() => _timerSeconds = 20),
                      ),
                      const SizedBox(width: 8),
                      _buildChoiceChip(
                        '30 сек',
                        _timerSeconds == 30,
                        (val) => setState(() => _timerSeconds = 30),
                      ),
                    ],
                  ),
                  const Divider(height: 28),

                  // تفعيل الـ SMS التلقائي
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Автоматическая отправка SMS',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: const Text(
                      'Отправлять координаты контактам при ДТП',
                      style: TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                    value: _autoSms,
                    activeColor: const Color(0xFFB31217),
                    onChanged: (val) => setState(() => _autoSms = val),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // زر حفظ التغييرات
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFB31217),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Настройки успешно сохранены! / تم الحفظ بنجاح',
                      ),
                    ),
                  );
                },
                child: const Text(
                  'СОХРАНИТЬ ИЗМЕНЕНИЯ',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // زر تسجيل الخروج Log Out
            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFFE53935)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
                onPressed: _logOut,
                icon: const Icon(
                  Icons.logout,
                  color: Color(0xFFE53935),
                  size: 18,
                ),
                label: const Text(
                  'ВЫЙТИ ИЗ АККАУНТА (LOG OUT)',
                  style: TextStyle(
                    color: Color(0xFFE53935),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE9ECEF)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF6C757D),
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChoiceChip(
    String label,
    bool isSelected,
    Function(bool) onSelected,
  ) {
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: onSelected,
      selectedColor: const Color(0xFFB31217),
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : Colors.black87,
        fontSize: 12,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      side: BorderSide(
        color: isSelected ? const Color(0xFFB31217) : const Color(0xFFE0E0E0),
      ),
    );
  }
}
