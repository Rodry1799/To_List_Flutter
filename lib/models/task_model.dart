import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:to_list/utils/icon_helper.dart';

class SubTask {
  final String id;
  final String title;
  bool isCompleted;

  SubTask({String? id, required this.title, this.isCompleted = false})
    : id = id ?? const Uuid().v4();

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'isCompleted': isCompleted,
  };

  factory SubTask.fromMap(Map<String, dynamic> map) {
    return SubTask(
      id: map['id'],
      title: map['title'],
      isCompleted: map['isCompleted'],
    );
  }
}

class Task {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final Color iconColor;
  final String time;
  final bool isCompleted;
  final bool isFavorite;
  final double progress;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final List<SubTask> subtasks;

  Task({
    String? id,
    required this.title,
    required this.description,
    required this.icon,
    required this.iconColor,
    required this.time,
    this.isCompleted = false,
    this.isFavorite = false,
    double? progress,
    DateTime? createdAt,
    this.updatedAt,
    this.subtasks = const [],
  }) : id = id ?? const Uuid().v4(),
       progress = (progress ?? (isCompleted ? 100.0 : 0.0)).clamp(0.0, 100.0),
       createdAt = createdAt ?? DateTime.now();

  /// نسبة التقدم الفعلية للمهمة (من 0 إلى 100)
  double get effectiveProgress {
    if (isCompleted) return 100.0;
    if (progress > 0) return progress.clamp(0.0, 100.0);
    if (subtasks.isNotEmpty) {
      final completed = subtasks.where((s) => s.isCompleted).length;
      return (completed / subtasks.length) * 100.0;
    }
    return 0.0;
  }

  // دالة لإنشاء نسخة محدثة من المهمة
  Task copyWith({
    String? title,
    String? description,
    IconData? icon,
    Color? iconColor,
    String? time,
    bool? isCompleted,
    bool? isFavorite,
    double? progress,
    DateTime? updatedAt,
    List<SubTask>? subtasks,
  }) {
    final nextCompleted = isCompleted ?? this.isCompleted;
    return Task(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      icon: icon ?? this.icon,
      iconColor: iconColor ?? this.iconColor,
      time: time ?? this.time,
      isCompleted: nextCompleted,
      isFavorite: isFavorite ?? this.isFavorite,
      progress: progress ?? (isCompleted != null ? (nextCompleted ? 100.0 : 0.0) : this.progress),
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      subtasks: subtasks ?? this.subtasks,
    );
  }

  // تحويل المهمة إلى Map للتخزين
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'icon': icon.codePoint,
      'iconColor': iconColor.toARGB32(),
      'time': time,
      'isCompleted': isCompleted,
      'isFavorite': isFavorite,
      'progress': progress,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'subtasks': subtasks.map((st) => st.toMap()).toList(),
    };
  }

  // إنشاء مهمة من Map
  factory Task.fromMap(Map<String, dynamic> map) {
    final completed = map['isCompleted'] ?? false;
    return Task(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      icon: IconHelper.fromCodePoint(map['icon'] as int?),
      iconColor: Color(map['iconColor']),
      time: map['time'],
      isCompleted: completed,
      isFavorite: map['isFavorite'] ?? false,
      progress: (map['progress'] as num?)?.toDouble() ?? (completed ? 100.0 : 0.0),
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: map['updatedAt'] != null
          ? DateTime.parse(map['updatedAt'])
          : null,
      subtasks: map['subtasks'] != null
          ? (map['subtasks'] as List).map((st) => SubTask.fromMap(st)).toList()
          : [],
    );
  }
}
