import 'dart:async';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:to_list/controllers/notification_controller.dart';
import 'package:to_list/models/task_model.dart';

enum PomodoroMode { work, shortBreak, longBreak }

class PomodoroController extends GetxController {
  // Settings in minutes
  var workDuration = 25.obs;
  var shortBreakDuration = 5.obs;
  var longBreakDuration = 15.obs;

  var currentMode = PomodoroMode.work.obs;
  var remainingSeconds = (25 * 60).obs;
  var isRunning = false.obs;
  var completedSessions = 0.obs;

  // Selected task to focus on
  var selectedTask = Rxn<Task>();

  Timer? _timer;

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }

  int get totalSecondsForCurrentMode {
    switch (currentMode.value) {
      case PomodoroMode.work:
        return workDuration.value * 60;
      case PomodoroMode.shortBreak:
        return shortBreakDuration.value * 60;
      case PomodoroMode.longBreak:
        return longBreakDuration.value * 60;
    }
  }

  double get progress {
    final total = totalSecondsForCurrentMode;
    if (total == 0) return 0;
    return (total - remainingSeconds.value) / total;
  }

  String get formattedTime {
    final minutes = (remainingSeconds.value ~/ 60).toString().padLeft(2, '0');
    final seconds = (remainingSeconds.value % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  String get modeTitle {
    switch (currentMode.value) {
      case PomodoroMode.work:
        return 'جلسة تركيز';
      case PomodoroMode.shortBreak:
        return 'استراحة قصيرة';
      case PomodoroMode.longBreak:
        return 'استراحة طويلة';
    }
  }

  void startTimer() {
    if (isRunning.value) return;
    isRunning.value = true;
    HapticFeedback.lightImpact();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (remainingSeconds.value > 0) {
        remainingSeconds.value--;
      } else {
        _onTimeCompleted();
      }
    });
  }

  void pauseTimer() {
    _timer?.cancel();
    isRunning.value = false;
    HapticFeedback.lightImpact();
  }

  void resetTimer() {
    _timer?.cancel();
    isRunning.value = false;
    remainingSeconds.value = totalSecondsForCurrentMode;
    HapticFeedback.mediumImpact();
  }

  void switchMode(PomodoroMode mode) {
    _timer?.cancel();
    isRunning.value = false;
    currentMode.value = mode;
    remainingSeconds.value = totalSecondsForCurrentMode;
  }

  void _onTimeCompleted() {
    _timer?.cancel();
    isRunning.value = false;
    HapticFeedback.heavyImpact();

    final notificationController = Get.find<NotificationController>();

    if (currentMode.value == PomodoroMode.work) {
      completedSessions.value++;
      final taskName = selectedTask.value != null
          ? ' لمهمة "${selectedTask.value!.title}"'
          : '';

      notificationController.sendNotification(
        title: '🎉 أحسنت! انتهت جلسة التركيز',
        message: 'تم إكمال جلسة بومودورو بنجاح$taskName. حان وقت الاستراحة ☕',
        type: NotificationType.success,
      );

      // كل 4 جلسات عمل تأتي استراحة طويلة
      if (completedSessions.value % 4 == 0) {
        switchMode(PomodoroMode.longBreak);
      } else {
        switchMode(PomodoroMode.shortBreak);
      }
    } else {
      notificationController.sendNotification(
        title: '⏰ انتهت فترة الاستراحة!',
        message: 'هل أنت مستعد لبدء جولة تركيز جديدة ومواصلة الإنتاجية؟',
        type: NotificationType.reminder,
      );
      switchMode(PomodoroMode.work);
    }
  }

  void selectTask(Task? task) {
    selectedTask.value = task;
  }
}
