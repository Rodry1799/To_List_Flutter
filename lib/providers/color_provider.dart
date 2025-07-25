import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ColorProvider extends ChangeNotifier {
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

  String _selectedColorName = 'أزرق';

  ColorProvider() {
    _loadColorScheme();
  }

  // Getters
  String get selectedColorName => _selectedColorName;
  List<Color> get selectedGradient => _colorGradients[_selectedColorName]!;
  Color get primaryColor => _primaryColors[_selectedColorName]!;
  Map<String, List<Color>> get colorGradients => _colorGradients;
  Map<String, Color> get primaryColors => _primaryColors;

  // Load saved color scheme
  Future<void> _loadColorScheme() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedColor = prefs.getString(_colorKey);
      if (savedColor != null && _colorGradients.containsKey(savedColor)) {
        _selectedColorName = savedColor;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('خطأ في تحميل نظام الألوان: $e');
    }
  }

  // Change color scheme
  Future<void> changeColorScheme(String colorName) async {
    if (_colorGradients.containsKey(colorName)) {
      _selectedColorName = colorName;
      notifyListeners();
      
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
    return primaryColor;
  }

  // Get gradient for task creation (backward compatibility)
  List<Color> getTaskGradient(String? colorName) {
    if (colorName != null && _colorGradients.containsKey(colorName)) {
      return _colorGradients[colorName]!;
    }
    return selectedGradient;
  }
}
