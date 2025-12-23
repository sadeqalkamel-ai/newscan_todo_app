import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:shared_preferences/shared_preferences.dart'; // أضف هذا

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  late FlutterLocalNotificationsPlugin _notificationsPlugin;
  NotificationService._internal();

  Future<void> init() async {
    tz.initializeTimeZones();

    const AndroidInitializationSettings androidInitializationSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings iosInitializationSettings =
        DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );

    const WindowsInitializationSettings windowsInitializationSettings =
        WindowsInitializationSettings(
          appName: 'NewScan Tasks',
          appUserModelId: 'com.newscan.todo',
          guid: '67620cdf-7483-448f-9c28-e9f7fa1fc87e',
        );

    const InitializationSettings initializationSettings =
        InitializationSettings(
          android: androidInitializationSettings,
          iOS: iosInitializationSettings,
          windows: windowsInitializationSettings,
        );

    _notificationsPlugin = FlutterLocalNotificationsPlugin();
    await _notificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        debugPrint('Notification clicked: ${response.payload}');
      },
    );

    await _createNotificationChannels();
  }

  Future<void> _createNotificationChannels() async {
    const AndroidNotificationChannel taskChannel = AndroidNotificationChannel(
      'task_reminder_channel',
      'تذكير المهام',
      description: 'إشعارات تذكير بالمهام',
      importance: Importance.high,
      playSound: true,
    );

    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(taskChannel);
  }

  // دالة للحصول على الصوت المختار - مبسطة
  Future<RawResourceAndroidNotificationSound?> _getSelectedSound() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final soundKey = prefs.getString('notification_sound') ?? 'notification';

      // استخدم RawResourceAndroidNotificationSound فقط
      if (soundKey == 'none') {
        return null; // بدون صوت
      }

      // إذا كنت تريد استخدام صوت مخصص من assets
      // return RawResourceAndroidNotificationSound('notification_sound');

      // استخدم الصوت الافتراضي
      return null; // سيستخدم الصوت الافتراضي
    } catch (e) {
      debugPrint('Error getting sound preference: $e');
      return null;
    }
  }

  Future<void> scheduleTaskReminder({
    required int id,
    required String taskTitle,
    required DateTime reminderTime,
    String? taskDescription,
  }) async {
    final tz.TZDateTime scheduledTZ = tz.TZDateTime.from(
      reminderTime,
      tz.local,
    );
    final vibrationPattern = Int64List.fromList([0, 500, 200, 500]);
    final selectedSound = await _getSelectedSound();

    final platformDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        'task_reminder_channel',
        'تذكير المهام',
        channelDescription: 'إشعارات تذكير بالمهام',
        importance: Importance.high,
        priority: Priority.high,
        playSound: selectedSound != null,
        sound: selectedSound, // قد يكون null
        enableVibration: true,
        vibrationPattern: vibrationPattern,
        timeoutAfter: 60000,
        styleInformation: const BigTextStyleInformation(
          '',
          contentTitle: '⏰ تذكير بالمهمة',
          htmlFormatBigText: true,
          summaryText: 'تطبيق نيوسكان للمهام',
        ),
      ),
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        sound: 'default',
        badgeNumber: 1,
      ),
      windows: const WindowsNotificationDetails(),
    );

    await _notificationsPlugin.zonedSchedule(
      id,
      '⏰ تذكير بالمهمة',
      'مهمة: $taskTitle',
      scheduledTZ,
      platformDetails,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      payload: 'task_reminder_$id',
    );

    debugPrint('تم جدولة إشعار للمهمة: $taskTitle في $scheduledTZ');
  }

  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    final vibrationPattern = Int64List.fromList([0, 500, 200, 500]);
    final selectedSound = await _getSelectedSound();

    final platformDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        'task_reminder_channel',
        'تذكير المهام',
        channelDescription: 'إشعارات تذكير بالمهام',
        importance: Importance.high,
        priority: Priority.high,
        playSound: selectedSound != null,
        sound: selectedSound,
        enableVibration: true,
        vibrationPattern: vibrationPattern,
      ),
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        sound: 'default',
      ),
      windows: const WindowsNotificationDetails(),
    );

    await _notificationsPlugin.show(
      id,
      title,
      body,
      platformDetails,
      payload: payload,
    );
  }

  Future<void> cancelNotification(int id) async {
    await _notificationsPlugin.cancel(id);
    debugPrint('تم إلغاء الإشعار: $id');
  }

  Future<void> cancelAllNotifications() async {
    await _notificationsPlugin.cancelAll();
    debugPrint('تم إلغاء جميع الإشعارات');
  }

  Future<bool> requestNotificationPermission() async {
    final result = await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, badge: true, sound: true);
    return result ?? false;
  }
}
