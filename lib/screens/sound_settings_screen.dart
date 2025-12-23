import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/notification_service.dart';

class SoundSettingsScreen extends StatefulWidget {
  const SoundSettingsScreen({super.key});

  @override
  State<SoundSettingsScreen> createState() => _SoundSettingsScreenState();
}

class _SoundSettingsScreenState extends State<SoundSettingsScreen> {
  String? _selectedSound;

  // قائمة النغمات مع أيقونات وألوان منسجمة مع تطبيقك
  final List<Map<String, dynamic>> _systemSounds = [
    {
      'name': 'الإشعارات الافتراضية',
      'key': 'notification',
      'icon': Icons.notifications,
      'color': Colors.blue, // أزرق - لون تطبيقك الأساسي
      'description': 'نغمة إشعارات النظام الافتراضية',
    },
    {
      'name': 'المنبه',
      'key': 'alarm',
      'icon': Icons.alarm,
      'color': Colors.orange, // برتقالي - للمنبه
      'description': 'نغمة المنبه الرئيسية',
    },
    {
      'name': 'نغمة الرنين',
      'key': 'ringtone',
      'icon': Icons.phone,
      'color': Colors.green, // أخضر - للرنين
      'description': 'نغمة رنين الهاتف',
    },
    {
      'name': 'بدون صوت',
      'key': 'none',
      'icon': Icons.volume_off,
      'color': Colors.grey, // رمادي - للصمت
      'description': 'إشعارات صامتة (فقط اهتزاز)',
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadSelectedSound();
  }

  Future<void> _loadSelectedSound() async {
    final prefs = await SharedPreferences.getInstance();
    _selectedSound = prefs.getString('notification_sound') ?? 'notification';
    setState(() {});
  }

  Future<void> _selectSound(String soundKey) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('notification_sound', soundKey);

    setState(() {
      _selectedSound = soundKey;
    });

    // اختبار النغمة تلقائياً عند التغيير
    if (soundKey != 'none') {
      await _testSound();
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('تم تغيير نغمة الإشعارات'),
        backgroundColor: Theme.of(context).primaryColor,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _testSound() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final soundKey = prefs.getString('notification_sound') ?? 'notification';

      // إذا كانت النغمة "بدون صوت"، لا ترسل إشعاراً
      if (soundKey == 'none') {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('النغمة الحالية صامتة'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }

      // إرسال إشعار اختباري
      await NotificationService().showNotification(
        id: DateTime.now().millisecondsSinceEpoch % 100000,
        title: 'اختبار النغمة',
        body: 'هذا اختبار للنغمة المختارة',
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('تم إرسال إشعار اختباري'),
          backgroundColor: _getCurrentSoundColor(),
        ),
      );
    } catch (e) {
      debugPrint('Error testing sound: $e');
    }
  }

  String _getCurrentSoundName() {
    if (_selectedSound == null) return 'الإشعارات الافتراضية';

    for (final sound in _systemSounds) {
      if (sound['key'] == _selectedSound) {
        return sound['name'];
      }
    }

    return 'الإشعارات الافتراضية';
  }

  Color _getCurrentSoundColor() {
    if (_selectedSound == null) return Colors.blue;

    for (final sound in _systemSounds) {
      if (sound['key'] == _selectedSound) {
        return sound['color'];
      }
    }

    return Colors.blue;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إعدادات نغمة الإشعارات'),
        centerTitle: true,
        backgroundColor: Theme.of(context).primaryColor,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).primaryColor.withOpacity(0.1),
              Theme.of(context).scaffoldBackgroundColor,
            ],
          ),
        ),
        child: Column(
          children: [
            // بطاقة الصوت الحالي - بتصميم مميز
            Container(
              margin: const EdgeInsets.all(20),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // أيقونة التطبيق مع النغمة
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: _getCurrentSoundColor().withOpacity(0.2),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _getCurrentSoundColor(),
                        width: 3,
                      ),
                    ),
                    child: Icon(
                      Icons.notifications_active,
                      size: 40,
                      color: _getCurrentSoundColor(),
                    ),
                  ),

                  const SizedBox(height: 20),

                  Text(
                    'النغمة الحالية',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[600],
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    _getCurrentSoundName(),
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: _getCurrentSoundColor(),
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    'ستستخدم هذه النغمة لكل إشعارات المهام',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                  ),
                ],
              ),
            ),

            // قائمة النغمات
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                itemCount: _systemSounds.length,
                itemBuilder: (context, index) {
                  final sound = _systemSounds[index];
                  final isSelected = _selectedSound == sound['key'];

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(15),
                      color: isSelected
                          ? sound['color'].withOpacity(0.15)
                          : Colors.white,
                      border: Border.all(
                        color: isSelected ? sound['color'] : Colors.grey[200]!,
                        width: isSelected ? 2 : 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 5,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                      leading: Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: sound['color'].withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          sound['icon'] as IconData,
                          color: sound['color'],
                          size: 24,
                        ),
                      ),
                      title: Text(
                        sound['name'],
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: isSelected ? sound['color'] : Colors.black87,
                        ),
                      ),
                      subtitle: Text(
                        sound['description'],
                        style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                      ),
                      trailing: isSelected
                          ? Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: sound['color'],
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.check,
                                color: Colors.white,
                                size: 16,
                              ),
                            )
                          : null,
                      onTap: () => _selectSound(sound['key'] as String),
                    ),
                  );
                },
              ),
            ),

            // أزرار التحكم
            Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // زر الاختبار
                  ElevatedButton.icon(
                    icon: const Icon(Icons.music_note),
                    label: const Text('اختبار النغمة الحالية'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _getCurrentSoundColor(),
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () async {
                      if (_selectedSound == 'none') {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text('النغمة الحالية صامتة'),
                            backgroundColor: Colors.orange,
                          ),
                        );
                      } else {
                        await _testSound();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text('تم إرسال إشعار اختباري'),
                            backgroundColor: _getCurrentSoundColor(),
                          ),
                        );
                      }
                    },
                  ),

                  const SizedBox(height: 12),

                  // زر العودة
                  OutlinedButton.icon(
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('العودة للإعدادات'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      side: BorderSide(color: Theme.of(context).primaryColor),
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
