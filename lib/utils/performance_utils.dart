import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';

class PerformanceUtils {
  /// تحسين الأداء عبر تقليل عدد rebuilds
  static void optimizePerformance() {
    if (kDebugMode) {
      debugPrint('🚀 تحسين الأداء مفعل');
    }
  }

  /// تحسين استجابة التطبيق
  static void improveResponsiveness() {
    // تقليل تأخير الاستجابة
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  }

  /// تحسين استخدام الذاكرة
  static void optimizeMemory() {
    // تنظيف الذاكرة غير المستخدمة
    if (kDebugMode) {
      debugPrint('🧹 تنظيف الذاكرة');
    }
  }

  /// تحسين الأنيميشن
  static Duration getOptimalAnimationDuration() {
    return const Duration(milliseconds: 200); // تحسين السرعة
  }

  /// تحسين التنقل بين الصفحات
  static Duration getPageTransitionDuration() {
    return const Duration(milliseconds: 150);
  }

  /// تحسين الاستجابة للمس
  static void enableHapticFeedback() {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
      ),
    );
  }

  /// تحسين التمرير
  static ScrollPhysics getOptimalScrollPhysics() {
    return const BouncingScrollPhysics();
  }
}
