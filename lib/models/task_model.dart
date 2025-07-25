import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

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
    DateTime? createdAt,
    this.updatedAt,
    this.subtasks = const [],
  }) : id = id ?? const Uuid().v4(),
       createdAt = createdAt ?? DateTime.now();

  // دالة لإنشاء نسخة محدثة من المهمة
  Task copyWith({
    String? title,
    String? description,
    IconData? icon,
    Color? iconColor,
    String? time,
    bool? isCompleted,
    bool? isFavorite,
    DateTime? updatedAt,
    List<SubTask>? subtasks,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      icon: icon ?? this.icon,
      iconColor: iconColor ?? this.iconColor,
      time: time ?? this.time,
      isCompleted: isCompleted ?? this.isCompleted,
      isFavorite: isFavorite ?? this.isFavorite,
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
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'subtasks': subtasks.map((st) => st.toMap()).toList(),
    };
  }

  // إنشاء مهمة من Map
  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      icon: IconData(map['icon'], fontFamily: 'MaterialIcons'),
      iconColor: Color(map['iconColor']),
      time: map['time'],
      isCompleted: map['isCompleted'] ?? false,
      isFavorite: map['isFavorite'] ?? false,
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
