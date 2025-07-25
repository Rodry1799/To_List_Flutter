import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ColorController extends GetxController {
  static const String _colorKey = 'app_color_scheme';

  // Enhanced color palette with gradients
  final Map<String, List<Color>> _colorGradients = {
    'أزرق': [const Color(0xFF667eea), const Color(0xFF764ba2)],
    'أخضر': [const Color(0xFF11998e), const Color(0xFF38ef7d)],
    'وردي': [const Color(0xFFf093fb), const Color(0xFFF5576c)],
    'برتقالي': [const Color(0xFFffecd2), const Color(0xFFfcb69f)],
    'بنفسجي': [const Color(0xFF667eea), const Color(0xFF764ba2)],
    'أحمر': [const Color(0xFFff9a9e), const Color(0xFFfecfef)],
    'أصفر': [const Color(0xFFffeaa7), const Color(0xFFfab1a0)],
    'تركوازي': [const Color(0xFF4facfe), const Color(0xFF00f2fe)],
  };

  // Primary colors for each scheme
  final Map<String, Color> _primaryColors = {
    'أزرق': const Color(0xFF2196F3),
    'أخضر': const Color(0xFF4CAF50),
    'وردي': const Color(0xFFE91E63),
    'برتقالي': const Color(0xFFFF9800),
    'بنفسجي': const Color(0xFF9C27B0),
    'أحمر': const Color(0xFFF44336),
    'أصفر': const Color(0xFFFFC107),
    'تركوازي': const Color(0xFF00BCD4),
  };

  // Reactive variables
  var selectedColorName = 'أزرق'.obs;
  var primaryColor = const Color(0xFF2196F3).obs;
  var selectedGradient = <Color>[
    const Color(0xFF667eea),
    const Color(0xFF764ba2),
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
    await changeColorScheme('أزرق');
  }

  // Get theme data based on current color
  ThemeData getThemeData({bool isDark = false}) {
    final ColorScheme colorScheme = isDark
        ? ColorScheme.dark(
            primary: primaryColor.value,
            secondary: selectedGradient[1],
            surface: const Color(0xFF1E1E1E),
          )
        : ColorScheme.light(
            primary: primaryColor.value,
            secondary: selectedGradient[1],
          );

    return ThemeData(
      brightness: isDark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: isDark
          ? const Color(0xFF121212)
          : const Color(0xFFF5F7FA),
      primaryColor: primaryColor.value,
      colorScheme: colorScheme,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: isDark ? Colors.white : Colors.black),
        titleTextStyle: TextStyle(
          color: isDark ? Colors.white : Colors.black,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
      iconTheme: IconThemeData(
        color: isDark ? Colors.white70 : Colors.black87,
        size: 24.0,
      ),
      unselectedWidgetColor: isDark ? Colors.grey[400] : Colors.grey[600],
      cardColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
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
    );
  }
}
