import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dashboard_screen.dart';

class ContactsScreen extends StatefulWidget {
  const ContactsScreen({super.key});

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  final TextEditingController _contact1Controller = TextEditingController();
  final TextEditingController _contact2Controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadExistingContacts();
  }

  Future<void> _loadExistingContacts() async {
    final prefs = await SharedPreferences.getInstance();
    List<String>? savedContacts = prefs.getStringList('emergency_contacts');
    if (savedContacts != null && savedContacts.isNotEmpty) {
      if (savedContacts.isNotEmpty) _contact1Controller.text = savedContacts[0];
      if (savedContacts.length > 1) _contact2Controller.text = savedContacts[1];
    }
  }

  Future<void> _saveAndContinue() async {
    String c1 = _contact1Controller.text.trim();
    String c2 = _contact2Controller.text.trim();

    if (c1.isEmpty && c2.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Укажите хотя бы один номер экстренной связи / أدخل رقماً واحداً على الأقل',
          ),
          backgroundColor: Color(0xFFB31217),
        ),
      );
      return;
    }

    List<String> contacts = [];
    if (c1.isNotEmpty) contacts.add(c1);
    if (c2.isNotEmpty) contacts.add(c2);

    // حفظ محلي دائم في ذاكرة الهاتف
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('emergency_contacts', contacts);
    await prefs.setBool('is_logged_in', true);

    if (!mounted) return;

    // الانتقال للـ Dashboard مع حذف شاشات التسجيل من شجرة التنقل
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => DashboardScreen(emergencyContacts: contacts),
      ),
      (route) => false,
    );
  }

  @override
  void dispose() {
    _contact1Controller.dispose();
    _contact2Controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        title: const Text(
          'Экстренные контакты',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF2B2D42),
        elevation: 0.5,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              const Text(
                'КОМУ ОТПРАВИТЬ СИГНАЛ?',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2B2D42),
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Эти номера получат координаты и уведомление о ДТП в случае экстренной ситуации.',
                style: TextStyle(fontSize: 12, color: Color(0xFF6C757D)),
              ),
              const SizedBox(height: 24),
              _buildContactInput(
                controller: _contact1Controller,
                label: 'Основной контакт (Контакт 1)',
                hint: '+7 (900) 000-00-00',
                icon: Icons.person_pin,
              ),
              const SizedBox(height: 16),
              _buildContactInput(
                controller: _contact2Controller,
                label: 'Дополнительный контакт (Контакт 2)',
                hint: '+7 (900) 000-00-00',
                icon: Icons.person_outline,
              ),
              const SizedBox(height: 36),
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
                  onPressed: _saveAndContinue,
                  child: const Text(
                    'СОХРАНИТЬ И АКТИВИРОВАТЬ',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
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

  Widget _buildContactInput({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE9ECEF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2B2D42),
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              prefixIcon: Icon(icon, color: const Color(0xFFB31217)),
              hintText: hint,
              hintStyle: const TextStyle(
                fontSize: 13,
                color: Color(0xFFADB5BD),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFE9ECEF)),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
