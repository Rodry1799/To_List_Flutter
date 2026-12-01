import 'package:flutter/material.dart';

class AppColors {
  // Base Backgrounds (Rich Dark)
  static const Color background = Color(0xFF0F172A); // Slate 900
  static const Color surface = Color(0xFF1E293B); // Slate 800
  static const Color card = Color(0xFF1E293B); // Slate 800
  static const Color border = Color(0xFF334155); // Slate 700

  // Primary Accents (Vibrant Blue & Purple)
  static const Color primary = Color(0xFF2962FF); // Vibrant Blue
  static const Color primaryDark = Color(0xFF1A237E); // Indigo 900
  static const Color secondary = Color(0xFF7C4DFF); // Deep Purple Accent

  // Functional Colors
  static const Color error = Color(0xFFF44336); // Red
  static const Color success = Color(0xFF00C853); // Green A700
  static const Color warning = Color(0xFFFFAB00); // Amber A700
  static const Color info = Color(0xFF00B0FF); // Light Blue A400

  // Text Colors
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textDisabled = Color(0xFF475569);

  // Gradients
  static const List<Color> primaryGradient = [
    Color(0xFF2962FF), // Vibrant Blue
    Color(0xFF7C4DFF), // Purple
  ];

  static const List<Color> surfaceGradient = [
    Color(0xFF1E293B), // Slate 800
    Color(0xFF0F172A), // Slate 900
  ];
}
