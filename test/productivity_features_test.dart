import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:to_list/controllers/notification_controller.dart';
import 'package:to_list/controllers/pomodoro_controller.dart';
import 'package:to_list/models/task_model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    Get.reset();
  });

  group('PomodoroController Tests', () {
    test('Initial values and formatted time', () {
      final controller = PomodoroController();
      expect(controller.currentMode.value, PomodoroMode.work);
      expect(controller.workDuration.value, 25);
      expect(controller.formattedTime, '25:00');
      expect(controller.progress, 0.0);
      expect(controller.isRunning.value, false);
    });

    test('Switching mode updates remaining time and title', () {
      final controller = PomodoroController();
      controller.switchMode(PomodoroMode.shortBreak);

      expect(controller.currentMode.value, PomodoroMode.shortBreak);
      expect(controller.formattedTime, '05:00');
      expect(controller.modeTitle, 'استراحة قصيرة');

      controller.switchMode(PomodoroMode.longBreak);
      expect(controller.currentMode.value, PomodoroMode.longBreak);
      expect(controller.formattedTime, '15:00');
      expect(controller.modeTitle, 'استراحة طويلة');
    });

    test('Selecting and unselecting task', () {
      final controller = PomodoroController();
      final task = Task(
        title: 'مهمة كتابة كود',
        description: 'تفاصيل المهمة',
        icon: Icons.code,
        iconColor: Colors.blue,
        time: '12:00 PM',
      );

      controller.selectTask(task);
      expect(controller.selectedTask.value?.title, 'مهمة كتابة كود');

      controller.selectTask(null);
      expect(controller.selectedTask.value, isNull);
    });
  });

  group('NotificationController Tests', () {
    test('Sending notification increases count and adds item', () async {
      final notifController = NotificationController();
      final initialCount = notifController.unreadCount.value;

      await notifController.sendNotification(
        title: 'تنبيه اختبار',
        message: 'محتوى رسالة التنبيه',
      );

      expect(notifController.unreadCount.value, initialCount + 1);
      expect(notifController.notifications.any((n) => n.title == 'تنبيه اختبار'), true);
    });
  });

  group('Calendar isSameDay comparison', () {
    test('Tasks grouped accurately by calendar day', () {
      final now = DateTime.now();
      final taskToday = Task(
        title: 'مهمة اليوم',
        description: '',
        icon: Icons.check,
        iconColor: Colors.green,
        time: '10:00 AM',
        createdAt: now,
      );

      final taskYesterday = Task(
        title: 'مهمة الأمس',
        description: '',
        icon: Icons.check,
        iconColor: Colors.green,
        time: '10:00 AM',
        createdAt: now.subtract(const Duration(days: 1)),
      );

      expect(isSameDay(taskToday.createdAt, now), true);
      expect(isSameDay(taskYesterday.createdAt, now), false);
    });
  });
}
