import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeController extends GetxController {
  static const String _themeKey = 'theme_mode';
  
  // Reactive theme mode
  var themeMode = ThemeMode.system.obs;
  var isDarkMode = false.obs;

  @override
  void onInit() {
    super.onInit();
    _loadThemeMode();
  }

  // Load saved theme mode
  Future<void> _loadThemeMode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedTheme = prefs.getString(_themeKey);
      
      if (savedTheme != null) {
        switch (savedTheme) {
          case 'light':
            themeMode.value = ThemeMode.light;
            isDarkMode.value = false;
            break;
          case 'dark':
            themeMode.value = ThemeMode.dark;
            isDarkMode.value = true;
            break;
          default:
            themeMode.value = ThemeMode.system;
            isDarkMode.value = Get.isPlatformDarkMode;
        }
      } else {
        // Default to system theme
        themeMode.value = ThemeMode.system;
        isDarkMode.value = Get.isPlatformDarkMode;
      }
    } catch (e) {
      debugPrint('خطأ في تحميل نظام الثيم: $e');
    }
  }

  // Toggle theme
  Future<void> toggleTheme(bool isDark) async {
    try {
      isDarkMode.value = isDark;
      themeMode.value = isDark ? ThemeMode.dark : ThemeMode.light;
      
      // Update GetX theme
      Get.changeThemeMode(themeMode.value);
      
      // Save to preferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_themeKey, isDark ? 'dark' : 'light');
      
      debugPrint('تم تغيير الثيم إلى: ${isDark ? 'مظلم' : 'فاتح'}');
      
      // Show feedback
      Get.snackbar(
        'تم التحديث',
        'تم تغيير الثيم إلى الوضع ${isDark ? 'المظلم' : 'الفاتح'}',
        backgroundColor: isDark ? Colors.grey[800] : Colors.grey[200],
        colorText: isDark ? Colors.white : Colors.black,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
        margin: const EdgeInsets.all(16),
        borderRadius: 10,
      );
    } catch (e) {
      debugPrint('خطأ في حفظ نظام الثيم: $e');
    }
  }

  // Set system theme
  Future<void> setSystemTheme() async {
    try {
      themeMode.value = ThemeMode.system;
      isDarkMode.value = Get.isPlatformDarkMode;
      
      Get.changeThemeMode(ThemeMode.system);
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_themeKey, 'system');
      
      debugPrint('تم تعيين الثيم لمتابعة النظام');
    } catch (e) {
      debugPrint('خطأ في تعيين ثيم النظام: $e');
    }
  }

  // Get current theme brightness
  Brightness get currentBrightness {
    switch (themeMode.value) {
      case ThemeMode.light:
        return Brightness.light;
      case ThemeMode.dark:
        return Brightness.dark;
      case ThemeMode.system:
        return Get.isPlatformDarkMode ? Brightness.dark : Brightness.light;
    }
  }

  // Check if current theme is dark
  bool get isCurrentlyDark {
    return currentBrightness == Brightness.dark;
  }
}
