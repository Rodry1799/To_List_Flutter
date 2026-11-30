import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ColorController extends GetxController {
  static const String _colorKey = 'app_color_scheme';

  // Enhanced color palette with dark gradients
  final Map<String, List<Color>> _colorGradients = {
    'أسود كلاسيكي': [const Color(0xFF2C2C2C), const Color(0xFF1A1A1A)],
    'رمادي داكن': [const Color(0xFF424242), const Color(0xFF212121)],
    'أسود مزرق': [const Color(0xFF263238), const Color(0xFF37474F)],
    'رمادي فحمي': [const Color(0xFF37474F), const Color(0xFF263238)],
    'أسود دافئ': [const Color(0xFF3E2723), const Color(0xFF1B0000)],
    'رمادي بارد': [const Color(0xFF455A64), const Color(0xFF263238)],
    'أسود أنيق': [const Color(0xFF1E1E1E), const Color(0xFF000000)],
    'رمادي معدني': [const Color(0xFF616161), const Color(0xFF424242)],
  };

  // Primary colors for each scheme
  final Map<String, Color> _primaryColors = {
    'أسود كلاسيكي': const Color(0xFF2C2C2C),
    'رمادي داكن': const Color(0xFF424242),
    'أسود مزرق': const Color(0xFF263238),
    'رمادي فحمي': const Color(0xFF37474F),
    'أسود دافئ': const Color(0xFF3E2723),
    'رمادي بارد': const Color(0xFF455A64),
    'أسود أنيق': const Color(0xFF1E1E1E),
    'رمادي معدني': const Color(0xFF616161),
  };

  // Reactive variables
  var selectedColorName = 'أسود كلاسيكي'.obs;
  var primaryColor = const Color(0xFF2C2C2C).obs;
  var selectedGradient = <Color>[
    const Color(0xFF2C2C2C),
    const Color(0xFF1A1A1A),
  ].obs;

  @override
  void onInit() {
    super.onInit();
    _loadColorScheme();
  }

  // Getters
  Map<String, List<Color>> get colorGradients => _colorGradients;
  Map<String, Color> get primaryColors => _primaryColors;

  // Load saved color scheme
  Future<void> _loadColorScheme() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedColor = prefs.getString(_colorKey);
      if (savedColor != null && _colorGradients.containsKey(savedColor)) {
        selectedColorName.value = savedColor;
        primaryColor.value = _primaryColors[savedColor]!;
        selectedGradient.value = _colorGradients[savedColor]!;
      }
    } catch (e) {
      debugPrint('خطأ في تحميل نظام الألوان: $e');
    } finally {
      debugPrint('تم تنفيذ عملية تحميل نظام الألوان.');
    }
  }

  // Change color scheme
  Future<void> changeColorScheme(String colorName) async {
    if (_colorGradients.containsKey(colorName)) {
      selectedColorName.value = colorName;
      primaryColor.value = _primaryColors[colorName]!;
      selectedGradient.value = _colorGradients[colorName]!;

      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_colorKey, colorName);
        debugPrint('تم حفظ نظام الألوان: $colorName');
      } catch (e) {
        debugPrint('خطأ في حفظ نظام الألوان: $e');
      }
    }
  }

  // Get color for task creation (backward compatibility)
  Color getTaskColor(String? colorName) {
    if (colorName != null && _primaryColors.containsKey(colorName)) {
      return _primaryColors[colorName]!;
    }
    return primaryColor.value;
  }

  // Get gradient for task creation (backward compatibility)
  List<Color> getTaskGradient(String? colorName) {
    if (colorName != null && _colorGradients.containsKey(colorName)) {
      return _colorGradients[colorName]!;
    }
    return selectedGradient;
  }

  // Reset to default color
  Future<void> resetToDefault() async {
    await changeColorScheme('أسود كلاسيكي');
  }

  // Get theme data based on current color
  ThemeData getThemeData({bool isDark = false}) {
    // Force dark theme with black/grey colors
    final ColorScheme colorScheme = ColorScheme.dark(
      primary: primaryColor.value,
      secondary: selectedGradient[1],
      surface: const Color(0xFF1A1A1A),
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: Colors.white,
      brightness: Brightness.dark,
    );

    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF000000),
      primaryColor: primaryColor.value,
      colorScheme: colorScheme,
      appBarTheme: AppBarTheme(
        backgroundColor: const Color(0xFF1A1A1A),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
        ),
      ),
      iconTheme: const IconThemeData(color: Colors.white70, size: 24.0),
      unselectedWidgetColor: Colors.grey[400],
      cardColor: const Color(0xFF1A1A1A),
      dividerColor: Colors.grey[800],
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: Colors.white),
        bodyMedium: TextStyle(color: Colors.white),
        titleLarge: TextStyle(color: Colors.white),
        titleMedium: TextStyle(color: Colors.white),
        titleSmall: TextStyle(color: Colors.white),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor.value,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primaryColor.value,
        foregroundColor: Colors.white,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: primaryColor.value,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF2A2A2A),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[600]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[600]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: primaryColor.value),
        ),
        labelStyle: const TextStyle(color: Colors.white70),
        hintStyle: TextStyle(color: Colors.grey[500]),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Color(0xFF1A1A1A),
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.grey,
      ),
    );
  }
}
