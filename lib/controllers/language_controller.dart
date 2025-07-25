import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageController extends GetxController {
  static const String _languageKey = 'app_language';

  // Reactive locale
  var currentLocale = const Locale('ar').obs;
  var currentLanguageName = 'العربية'.obs;

  // Supported languages
  final Map<String, Locale> supportedLanguages = {
    'العربية': const Locale('ar'),
    'English': const Locale('en'),
    'Français': const Locale('fr'),
    'Español': const Locale('es'),
  };

  // Getters for compatibility
  String get currentLanguage => currentLanguageName.value;
  bool get isArabic => currentLocale.value.languageCode == 'ar';
  bool get isEnglish => currentLocale.value.languageCode == 'en';

  @override
  void onInit() {
    super.onInit();
    _loadLanguage();
  }

  // Load saved language
  Future<void> _loadLanguage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedLanguage = prefs.getString(_languageKey);

      if (savedLanguage != null &&
          supportedLanguages.containsKey(savedLanguage)) {
        _updateLanguage(savedLanguage);
      } else {
        // Default to Arabic
        _updateLanguage('العربية');
      }
    } catch (e) {
      debugPrint('خطأ في تحميل اللغة: $e');
    }
  }

  // Change language
  Future<void> changeLanguage(String languageName) async {
    if (supportedLanguages.containsKey(languageName)) {
      _updateLanguage(languageName);

      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_languageKey, languageName);
        debugPrint('تم حفظ اللغة: $languageName');

        // Show success message
        Get.snackbar(
          'تم التحديث',
          'تم تغيير اللغة إلى: $languageName',
          backgroundColor: Get.theme.primaryColor,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 2),
          margin: const EdgeInsets.all(16),
          borderRadius: 10,
        );
      } catch (e) {
        debugPrint('خطأ في حفظ اللغة: $e');
        Get.snackbar(
          'خطأ',
          'فشل في حفظ اللغة المختارة',
          backgroundColor: Colors.red,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    }
  }

  // Update language internally
  void _updateLanguage(String languageName) {
    currentLanguageName.value = languageName;
    currentLocale.value = supportedLanguages[languageName]!;

    // Update GetX locale
    Get.updateLocale(currentLocale.value);
  }

  // Get language code
  String get languageCode => currentLocale.value.languageCode;

  // Check if current language is RTL
  bool get isRTL => currentLocale.value.languageCode == 'ar';

  // Get text direction
  TextDirection get textDirection =>
      isRTL ? TextDirection.rtl : TextDirection.ltr;
}
