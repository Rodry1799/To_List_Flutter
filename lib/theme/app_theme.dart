import 'package:flutter/material.dart';

class MyThemes {
  // دالة لإنشاء ثيم ديناميكي بناءً على اللون المختار
  static ThemeData createTheme({
    required Color primaryColor,
    required List<Color> gradient,
    bool isDark = false,
  }) {
    final ColorScheme colorScheme = isDark
        ? ColorScheme.dark(
            primary: primaryColor,
            secondary: gradient[1],
            surface: const Color(0xFF1E1E1E),
          )
        : ColorScheme.light(primary: primaryColor, secondary: gradient[1]);

    return ThemeData(
      brightness: isDark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: isDark
          ? const Color(0xFF121212)
          : const Color(0xFFF5F7FA),
      primaryColor: primaryColor,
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
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: primaryColor),
    );
  }

  // الثيم الافتراضي (للتوافق مع الكود القديم)
  static final lightTheme = ThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: const Color(0xFFF5F7FA),
    primaryColor: const Color(0xFF2196F3),
    colorScheme: const ColorScheme.light(
      primary: Color(0xFF2196F3),
      secondary: Colors.blueAccent,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      iconTheme: IconThemeData(color: Colors.black),
      titleTextStyle: TextStyle(
        color: Colors.black,
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
    ),
    iconTheme: const IconThemeData(color: Colors.black87, size: 24.0),
    unselectedWidgetColor: Colors.grey[600],
  );

  static final darkTheme = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: const Color(0xFF121212),
    primaryColor: const Color(0xFF4FC3F7), // A lighter blue for dark mode
    colorScheme: const ColorScheme.dark(
      primary: Color(0xFF4FC3F7),
      secondary: Colors.lightBlueAccent,
      surface: Color(0xFF1E1E1E), // Slightly lighter than background
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      iconTheme: IconThemeData(color: Colors.white),
      titleTextStyle: TextStyle(
        color: Colors.white,
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
    ),
    iconTheme: const IconThemeData(color: Colors.white70, size: 24.0),
    unselectedWidgetColor: Colors.grey[400],
    cardColor: const Color(0xFF1E1E1E),
  );
}
