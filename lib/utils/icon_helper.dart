import 'package:flutter/material.dart';

/// يحوّل رمز الأيقونة المحفوظ (codePoint) إلى كائن IconData ثابت
/// لضمان عمل tree-shaking لأيقونات Material في نسخ Release.
class IconHelper {
  static const List<IconData> _knownIcons = [
    Icons.task_alt,
    Icons.task_alt_rounded,
    Icons.code,
    Icons.sports_soccer,
    Icons.work,
    Icons.business,
    Icons.book,
    Icons.school,
    Icons.cast_for_education,
    Icons.local_library,
    Icons.quiz,
    Icons.shopping_cart,
    Icons.fitness_center,
    Icons.directions_run,
    Icons.self_improvement,
    Icons.spa,
    Icons.local_hospital,
    Icons.restaurant,
    Icons.restaurant_menu,
    Icons.flight,
    Icons.music_note,
    Icons.palette,
    Icons.videocam,
    Icons.email,
    Icons.assignment,
    Icons.assignment_turned_in,
    Icons.calendar_today,
    Icons.calendar_today_rounded,
    Icons.access_time,
    Icons.access_time_rounded,
    Icons.nightlight_round,
    Icons.home,
    Icons.star,
    Icons.favorite,
    Icons.chat_bubble_outline_rounded,
    Icons.check_circle,
    Icons.check_circle_rounded,
    Icons.description,
    Icons.trending_up,
  ];

  static final Map<int, IconData> _byCodePoint = {
    for (final icon in _knownIcons) icon.codePoint: icon,
  };

  static IconData fromCodePoint(
    int? codePoint, {
    IconData fallback = Icons.task_alt,
  }) {
    if (codePoint == null) return fallback;
    return _byCodePoint[codePoint] ?? fallback;
  }
}
