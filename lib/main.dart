import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';
import 'package:to_list/screens/tasks/enhanced_create_task.dart';
import 'package:to_list/screens/test_icons_screen.dart';
import 'package:to_list/screens/setting/color_picker_screen.dart';

import 'package:to_list/controllers/color_controller.dart';
import 'package:to_list/controllers/theme_controller.dart';
import 'package:to_list/controllers/language_controller.dart';
import 'package:to_list/controllers/auth_controller.dart';
import 'package:to_list/controllers/notification_controller.dart';
import 'package:to_list/controllers/pomodoro_controller.dart';
import 'package:to_list/controllers/profile_controller.dart';
import 'package:to_list/controllers/task_controller.dart';
import 'package:to_list/database/database_helper.dart';
import 'package:to_list/l10n/app_localizations.dart';
import 'package:to_list/screens/auth/splash_screen.dart';
import 'package:to_list/utils/performance_utils.dart';

void main() async {
  // Ensure Flutter binding is initialized
  WidgetsFlutterBinding.ensureInitialized();

  // تحميل متغيرات البيئة بأمان (دون كشف أي مفاتيح)
  try {
    await dotenv.load(fileName: '.env');
  } catch (e) {
    debugPrint('تعذر تحميل ملف .env: ${e.runtimeType}');
  }

  // تهيئة قاعدة البيانات المحلية والترحيل إن وجد
  DatabaseHelper.ensureInitialized();
  await DatabaseHelper.instance.database;

  // تهيئة Controllers قبل تشغيل التطبيق
  Get.lazyPut<ColorController>(() => ColorController(), fenix: true);
  Get.lazyPut<ThemeController>(() => ThemeController(), fenix: true);
  Get.lazyPut<LanguageController>(() => LanguageController(), fenix: true);
  Get.lazyPut<AuthController>(() => AuthController(), fenix: true);
  Get.put<NotificationController>(NotificationController());
  Get.lazyPut<ProfileController>(() => ProfileController(), fenix: true);
  Get.lazyPut<TaskController>(() => TaskController(), fenix: true);
  Get.lazyPut<PomodoroController>(() => PomodoroController(), fenix: true);

  // تحسين الأداء والسرعة
  PerformanceUtils.optimizePerformance();
  PerformanceUtils.improveResponsiveness();
  PerformanceUtils.enableHapticFeedback();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,

      // GetX theme management
      theme: Get.find<ColorController>().getThemeData(isDark: false),
      darkTheme: Get.find<ColorController>().getThemeData(isDark: true),
      themeMode: Get.find<ThemeController>().themeMode.value,

      // GetX localization
      locale: Get.find<LanguageController>().currentLocale.value,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,

      // Home screen
      home: const SplashScreen(),

      // GetX navigation
      getPages: [
        GetPage(name: '/home', page: () => const SplashScreen()),
        GetPage(
          name: '/create_task',
          page: () => const EnhancedCreateTaskScreen(),
        ),
        GetPage(name: '/test_icons', page: () => const TestIconsScreen()),
        GetPage(name: '/color_picker', page: () => const ColorPickerScreen()),
      ],
    );
  }
}
