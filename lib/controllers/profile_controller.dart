import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:to_list/services/task_service.dart';

class ProfileController extends GetxController {
  final TaskService _taskService = TaskService.instance;

  // إحصائيات المستخدم
  var completedTasksCount = 0.obs;
  var pendingTasksCount = 0.obs;
  var totalTasksCount = 0.obs;
  var achievementsCount = 0.obs;

  // معلومات إضافية
  var joinDate = DateTime.now().obs;
  var lastLoginDate = DateTime.now().obs;
  var profileCompletionPercentage = 75.obs;

  @override
  void onInit() {
    super.onInit();
    loadUserStats();
  }

  // تحميل إحصائيات المستخدم
  Future<void> loadUserStats() async {
    try {
      final tasks = await _taskService.getAllTasks();

      // حساب المهام المكتملة
      completedTasksCount.value = tasks
          .where((task) => task.isCompleted)
          .length;

      // حساب المهام المعلقة
      pendingTasksCount.value = tasks.where((task) => !task.isCompleted).length;

      // إجمالي المهام
      totalTasksCount.value = tasks.length;

      // حساب الإنجازات (المهام المكتملة مع المهام الفرعية)
      achievementsCount.value = _calculateAchievements(tasks);
    } catch (e) {
      debugPrint('خطأ في تحميل إحصائيات المستخدم: $e');
    }
  }

  // حساب الإنجازات بطريقة أكثر تفصيلاً
  int _calculateAchievements(List<dynamic> tasks) {
    int achievements = 0;

    for (var task in tasks) {
      if (task.isCompleted) {
        achievements++;

        // إضافة نقاط إضافية للمهام التي لها مهام فرعية مكتملة
        if (task.subtasks.isNotEmpty) {
          final completedSubtasks = task.subtasks
              .where((st) => st.isCompleted)
              .length;
          if (completedSubtasks == task.subtasks.length) {
            achievements++; // نقطة إضافية لإكمال جميع المهام الفرعية
          }
        }

        // إضافة نقطة إضافية للمهام المفضلة المكتملة
        if (task.isFavorite) {
          achievements++;
        }
      }
    }

    return achievements;
  }

  // حساب نسبة الإنجاز
  double get completionRate {
    if (totalTasksCount.value == 0) return 0.0;
    return (completedTasksCount.value / totalTasksCount.value) * 100;
  }

  // حساب متوسط المهام المكتملة يومياً
  double get averageTasksPerDay {
    final daysSinceJoin = DateTime.now().difference(joinDate.value).inDays;
    if (daysSinceJoin == 0) return completedTasksCount.value.toDouble();
    return completedTasksCount.value / daysSinceJoin;
  }

  // تحديث تاريخ آخر تسجيل دخول
  void updateLastLogin() {
    lastLoginDate.value = DateTime.now();
  }

  // تحديث نسبة اكتمال الملف الشخصي
  void updateProfileCompletion() {
    // حساب نسبة الاكتمال بناءً على المعلومات المتوفرة
    int completedFields = 0;
    int totalFields = 5; // اسم، إيميل، صورة، تاريخ الميلاد، رقم الهاتف

    // يمكن تحسين هذا بناءً على البيانات الفعلية
    completedFields = 3; // افتراضي

    profileCompletionPercentage.value = ((completedFields / totalFields) * 100)
        .round();
  }

  // الحصول على رسالة تحفيزية بناءً على الأداء
  String get motivationalMessage {
    final rate = completionRate;
    final achievements = achievementsCount.value;

    if (rate >= 90) {
      final messages = [
        'ممتاز! أنت منجز حقيقي! 🌟',
        'أداء استثنائي! واصل التميز! ⭐',
        'رائع! أنت مثال للإنتاجية! 🏆',
      ];
      return messages[achievements % messages.length];
    } else if (rate >= 70) {
      final messages = [
        'أداء رائع! استمر في التقدم! 💪',
        'تقدم ممتاز! أنت على الطريق الصحيح! 📈',
        'عمل جيد! قريب من الهدف! 🎯',
      ];
      return messages[achievements % messages.length];
    } else if (rate >= 50) {
      final messages = [
        'أداء جيد، يمكنك تحسينه أكثر! 📈',
        'نصف الطريق مقطوع! استمر! 🚶‍♂️',
        'تقدم ملحوظ! لا تتوقف الآن! ⚡',
      ];
      return messages[achievements % messages.length];
    } else if (rate >= 30) {
      final messages = [
        'ابدأ بخطوات صغيرة نحو أهدافك! 🎯',
        'كل خطوة تقربك من النجاح! 👣',
        'البداية الجيدة نصف النجاح! 🌱',
      ];
      return messages[achievements % messages.length];
    } else {
      final messages = [
        'كل بداية صعبة، لكن النجاح قادم! 🚀',
        'الرحلة تبدأ بخطوة واحدة! 🌟',
        'أنت أقوى مما تعتقد! 💪',
        'اليوم هو بداية جديدة! ☀️',
      ];
      return messages[DateTime.now().day % messages.length];
    }
  }

  // الحصول على لون الأداء
  String get performanceLevel {
    final rate = completionRate;

    if (rate >= 80) return 'ممتاز';
    if (rate >= 60) return 'جيد جداً';
    if (rate >= 40) return 'جيد';
    if (rate >= 20) return 'مقبول';
    return 'يحتاج تحسين';
  }

  // الحصول على إحصائيات إضافية
  Map<String, int> get detailedStats {
    return {
      'المهام المكتملة': completedTasksCount.value,
      'المهام المعلقة': pendingTasksCount.value,
      'إجمالي المهام': totalTasksCount.value,
      'نقاط الإنجاز': achievementsCount.value,
      'معدل الإنجاز': completionRate.round(),
    };
  }

  // الحصول على نصائح للتحسين
  List<String> get improvementTips {
    final rate = completionRate;
    final tips = <String>[];

    if (rate < 50) {
      tips.addAll([
        'ابدأ بمهام صغيرة وسهلة',
        'حدد أولوياتك بوضوح',
        'استخدم تقنية البومودورو',
      ]);
    } else if (rate < 80) {
      tips.addAll([
        'نظم وقتك بشكل أفضل',
        'قسم المهام الكبيرة إلى أجزاء صغيرة',
        'احتفل بإنجازاتك الصغيرة',
      ]);
    } else {
      tips.addAll([
        'أنت تؤدي بشكل ممتاز!',
        'شارك خبرتك مع الآخرين',
        'ضع أهدافاً أكثر تحدياً',
      ]);
    }

    return tips;
  }
}
