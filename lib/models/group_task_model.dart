import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

enum GroupTaskStatus { pending, inProgress, completed, cancelled }

enum TaskPriority { low, medium, high, urgent }

class GroupTask {
  final String id;
  final String title;
  final String description;
  final String chatId; // معرف الدردشة التي تنتمي إليها المهمة
  final String createdBy; // معرف منشئ المهمة
  final List<String> assignedTo; // معرفات المستخدمين المكلفين
  final GroupTaskStatus status;
  final TaskPriority priority;
  final DateTime createdAt;
  final DateTime? dueDate;
  final DateTime? completedAt;
  final IconData icon;
  final Color iconColor;
  final List<String> attachments; // مسارات الملفات المرفقة
  final Map<String, TaskProgress> memberProgress; // تقدم كل عضو
  final List<TaskComment> comments; // تعليقات المهمة
  final bool isActive;

  GroupTask({
    String? id,
    required this.title,
    required this.description,
    required this.chatId,
    required this.createdBy,
    required this.assignedTo,
    this.status = GroupTaskStatus.pending,
    this.priority = TaskPriority.medium,
    DateTime? createdAt,
    this.dueDate,
    this.completedAt,
    this.icon = Icons.task_alt,
    this.iconColor = Colors.blue,
    this.attachments = const [],
    this.memberProgress = const {},
    this.comments = const [],
    this.isActive = true,
  }) : id = id ?? const Uuid().v4(),
       createdAt = createdAt ?? DateTime.now();

  GroupTask copyWith({
    String? title,
    String? description,
    String? chatId,
    String? createdBy,
    List<String>? assignedTo,
    GroupTaskStatus? status,
    TaskPriority? priority,
    DateTime? dueDate,
    DateTime? completedAt,
    IconData? icon,
    Color? iconColor,
    List<String>? attachments,
    Map<String, TaskProgress>? memberProgress,
    List<TaskComment>? comments,
    bool? isActive,
  }) {
    return GroupTask(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      chatId: chatId ?? this.chatId,
      createdBy: createdBy ?? this.createdBy,
      assignedTo: assignedTo ?? this.assignedTo,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      createdAt: createdAt,
      dueDate: dueDate ?? this.dueDate,
      completedAt: completedAt ?? this.completedAt,
      icon: icon ?? this.icon,
      iconColor: iconColor ?? this.iconColor,
      attachments: attachments ?? this.attachments,
      memberProgress: memberProgress ?? this.memberProgress,
      comments: comments ?? this.comments,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'chatId': chatId,
      'createdBy': createdBy,
      'assignedTo': assignedTo,
      'status': status.toString(),
      'priority': priority.toString(),
      'createdAt': createdAt.millisecondsSinceEpoch,
      'dueDate': dueDate?.millisecondsSinceEpoch,
      'completedAt': completedAt?.millisecondsSinceEpoch,
      'icon': icon.codePoint,
      'iconColor': iconColor.toARGB32(),
      'attachments': attachments,
      'memberProgress': memberProgress.map(
        (key, value) => MapEntry(key, value.toMap()),
      ),
      'comments': comments.map((comment) => comment.toMap()).toList(),
      'isActive': isActive,
    };
  }

  factory GroupTask.fromMap(Map<String, dynamic> map) {
    return GroupTask(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      chatId: map['chatId'] ?? '',
      createdBy: map['createdBy'] ?? '',
      assignedTo: List<String>.from(map['assignedTo'] ?? []),
      status: GroupTaskStatus.values.firstWhere(
        (e) => e.toString() == map['status'],
        orElse: () => GroupTaskStatus.pending,
      ),
      priority: TaskPriority.values.firstWhere(
        (e) => e.toString() == map['priority'],
        orElse: () => TaskPriority.medium,
      ),
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
      dueDate: map['dueDate'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['dueDate'])
          : null,
      completedAt: map['completedAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['completedAt'])
          : null,
      icon: IconData(
        map['icon'] ?? Icons.task_alt.codePoint,
        fontFamily: 'MaterialIcons',
      ),
      iconColor: Color(map['iconColor'] ?? Colors.blue.toARGB32()),
      attachments: List<String>.from(map['attachments'] ?? []),
      memberProgress: Map<String, TaskProgress>.from(
        (map['memberProgress'] ?? {}).map(
          (key, value) => MapEntry(key, TaskProgress.fromMap(value)),
        ),
      ),
      comments: List<TaskComment>.from(
        (map['comments'] ?? []).map((comment) => TaskComment.fromMap(comment)),
      ),
      isActive: map['isActive'] ?? true,
    );
  }

  String toJson() => json.encode(toMap());

  factory GroupTask.fromJson(String source) =>
      GroupTask.fromMap(json.decode(source));

  // حساب النسبة المئوية للإنجاز
  double get completionPercentage {
    if (memberProgress.isEmpty) return 0.0;

    double totalProgress = memberProgress.values
        .map((progress) => progress.percentage)
        .reduce((a, b) => a + b);

    return totalProgress / memberProgress.length;
  }

  // التحقق من إكمال المهمة
  bool get isCompleted => status == GroupTaskStatus.completed;

  // التحقق من تأخر المهمة
  bool get isOverdue {
    if (dueDate == null || isCompleted) return false;
    return DateTime.now().isAfter(dueDate!);
  }

  @override
  String toString() {
    return 'GroupTask(id: $id, title: $title, status: $status, assignedTo: $assignedTo)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is GroupTask && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

class TaskProgress {
  final String userId;
  final double percentage; // من 0.0 إلى 100.0
  final String? note;
  final DateTime lastUpdated;

  TaskProgress({
    required this.userId,
    required this.percentage,
    this.note,
    DateTime? lastUpdated,
  }) : lastUpdated = lastUpdated ?? DateTime.now();

  TaskProgress copyWith({
    String? userId,
    double? percentage,
    String? note,
    DateTime? lastUpdated,
  }) {
    return TaskProgress(
      userId: userId ?? this.userId,
      percentage: percentage ?? this.percentage,
      note: note ?? this.note,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'percentage': percentage,
      'note': note,
      'lastUpdated': lastUpdated.millisecondsSinceEpoch,
    };
  }

  factory TaskProgress.fromMap(Map<String, dynamic> map) {
    return TaskProgress(
      userId: map['userId'] ?? '',
      percentage: (map['percentage'] ?? 0.0).toDouble(),
      note: map['note'],
      lastUpdated: DateTime.fromMillisecondsSinceEpoch(map['lastUpdated'] ?? 0),
    );
  }

  String toJson() => json.encode(toMap());

  factory TaskProgress.fromJson(String source) =>
      TaskProgress.fromMap(json.decode(source));
}

class TaskComment {
  final String id;
  final String userId;
  final String content;
  final DateTime timestamp;
  final bool isEdited;
  final DateTime? editedAt;

  TaskComment({
    String? id,
    required this.userId,
    required this.content,
    DateTime? timestamp,
    this.isEdited = false,
    this.editedAt,
  }) : id = id ?? const Uuid().v4(),
       timestamp = timestamp ?? DateTime.now();

  TaskComment copyWith({
    String? userId,
    String? content,
    DateTime? timestamp,
    bool? isEdited,
    DateTime? editedAt,
  }) {
    return TaskComment(
      id: id,
      userId: userId ?? this.userId,
      content: content ?? this.content,
      timestamp: timestamp ?? this.timestamp,
      isEdited: isEdited ?? this.isEdited,
      editedAt: editedAt ?? this.editedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'content': content,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'isEdited': isEdited,
      'editedAt': editedAt?.millisecondsSinceEpoch,
    };
  }

  factory TaskComment.fromMap(Map<String, dynamic> map) {
    return TaskComment(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      content: map['content'] ?? '',
      timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp'] ?? 0),
      isEdited: map['isEdited'] ?? false,
      editedAt: map['editedAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['editedAt'])
          : null,
    );
  }

  String toJson() => json.encode(toMap());

  factory TaskComment.fromJson(String source) =>
      TaskComment.fromMap(json.decode(source));
}
