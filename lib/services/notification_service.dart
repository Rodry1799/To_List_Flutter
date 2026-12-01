import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  static NotificationService get instance => _instance;

  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      tz.initializeTimeZones();

      const AndroidInitializationSettings androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');

      const DarwinInitializationSettings iosSettings =
          DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      const LinuxInitializationSettings linuxSettings =
          LinuxInitializationSettings(
        defaultActionName: 'Open notification',
      );

      const InitializationSettings settings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
        linux: linuxSettings,
      );

      // Windows and Web may not support local notifications natively
      if (!kIsWeb && !Platform.isWindows) {
        await _notificationsPlugin.initialize(
          settings,
          onDidReceiveNotificationResponse: (NotificationResponse response) {
            debugPrint('Notification clicked: ${response.payload}');
          },
        );

        // إنشاء قناة إشعارات خاصة لأندرويد
        final androidPlugin = _notificationsPlugin
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>();
        if (androidPlugin != null) {
          await androidPlugin.createNotificationChannel(
            const AndroidNotificationChannel(
              'to_list_channel',
              'تنبيهات المهام',
              description: 'إشعارات تذكير المهام ومؤقت التركيز',
              importance: Importance.max,
              sound: RawResourceAndroidNotificationSound('notification'),
              enableVibration: true,
            ),
          );
          await androidPlugin.requestNotificationsPermission();
        }
      }

      _isInitialized = true;
      debugPrint('تمت تهيئة نظام الإشعارات بنجاح');
    } catch (e) {
      debugPrint('تنبيه: تعذر تهيئة الإشعارات في هذه البيئة: $e');
    }
  }

  /// إرسال إشعار فوري (مثل اكتمال بومودورو أو إضافة مهمة)
  Future<void> showInstantNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    if (!_isInitialized) await initialize();

    try {
      if (kIsWeb || Platform.isWindows) {
        debugPrint('[Notification Windows/Web] $title: $body');
        return;
      }

      const AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
        'to_list_channel',
        'تنبيهات المهام',
        channelDescription: 'إشعارات تذكير المهام ومؤقت التركيز',
        importance: Importance.max,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
      );

      const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      const NotificationDetails details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _notificationsPlugin.show(
        id,
        title,
        body,
        details,
        payload: payload,
      );
    } catch (e) {
      debugPrint('خطأ في إرسال الإشعار الفوري: $e');
    }
  }

  /// جدولة إشعار في تاريخ ووقت محدد (تذكير بالمهمة)
  Future<void> scheduleTaskReminder({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    String? payload,
  }) async {
    if (!_isInitialized) await initialize();

    try {
      if (kIsWeb || Platform.isWindows) {
        debugPrint('[Scheduled Reminder Windows/Web] at $scheduledDate: $title');
        return;
      }

      if (scheduledDate.isBefore(DateTime.now())) {
        debugPrint('تاريخ التذكير في الماضي، تم تجاهل الجدولة.');
        return;
      }

      final tz.TZDateTime tzScheduledDate =
          tz.TZDateTime.from(scheduledDate, tz.local);

      const AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
        'to_list_channel',
        'تنبيهات المهام',
        channelDescription: 'إشعارات تذكير المهام ومؤقت التركيز',
        importance: Importance.max,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
      );

      const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      const NotificationDetails details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _notificationsPlugin.zonedSchedule(
        id,
        title,
        body,
        tzScheduledDate,
        details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        payload: payload,
      );
      debugPrint('تمت جدولة التذكير بنجاح: $scheduledDate');
    } catch (e) {
      debugPrint('خطأ في جدولة التذكير: $e');
    }
  }

  /// إلغاء إشعار معين
  Future<void> cancelNotification(int id) async {
    try {
      if (!kIsWeb && !Platform.isWindows) {
        await _notificationsPlugin.cancel(id);
      }
    } catch (e) {
      debugPrint('خطأ في إلغاء الإشعار: $e');
    }
  }

  /// إلغاء جميع الإشعارات المجدولة
  Future<void> cancelAllNotifications() async {
    try {
      if (!kIsWeb && !Platform.isWindows) {
        await _notificationsPlugin.cancelAll();
      }
    } catch (e) {
      debugPrint('خطأ في إلغاء كل الإشعارات: $e');
    }
  }
}
