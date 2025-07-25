import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import 'package:to_list/models/task_model.dart';
import 'package:to_list/services/auth_service.dart';

class TaskService {
  static const String _tasksKeyPrefix = 'tasks_user_';
  static TaskService? _instance;
  final AuthService _authService = AuthService.instance;

  TaskService._internal();

  static TaskService get instance {
    _instance ??= TaskService._internal();
    return _instance!;
  }

  // الحصول على مفتاح المهام للمستخدم الحالي
  Future<String?> _getCurrentUserTasksKey() async {
    final currentUser = await _authService.getCurrentUser();
    if (currentUser == null) {
      debugPrint('لا يوجد مستخدم مسجل الدخول');
      return null;
    }
    return '$_tasksKeyPrefix${currentUser.id}';
  }

  // إنشاء مهمة جديدة (Create)
  Future<bool> createTask(Task task) async {
    try {
      final tasksKey = await _getCurrentUserTasksKey();
      if (tasksKey == null) return false;

      final prefs = await SharedPreferences.getInstance();
      final tasks = await getAllTasks();
      tasks.add(task);

      final tasksJson = tasks.map((task) => task.toMap()).toList();
      await prefs.setString(tasksKey, jsonEncode(tasksJson));
      return true;
    } catch (e) {
      debugPrint('خطأ في إنشاء المهمة: $e');
      return false;
    }
  }

  // قراءة جميع المهام (Read)
  Future<List<Task>> getAllTasks() async {
    try {
      final tasksKey = await _getCurrentUserTasksKey();
      if (tasksKey == null) return [];

      final prefs = await SharedPreferences.getInstance();
      final tasksString = prefs.getString(tasksKey);

      if (tasksString == null) {
        return [];
      }

      final tasksJson = jsonDecode(tasksString) as List;
      return tasksJson.map((taskMap) => Task.fromMap(taskMap)).toList();
    } catch (e) {
      debugPrint('خطأ في قراءة المهام: $e');
      return [];
    }
  }

  // قراءة مهمة واحدة بالمعرف (Read)
  Future<Task?> getTaskById(String id) async {
    try {
      final tasks = await getAllTasks();
      return tasks.firstWhere((task) => task.id == id);
    } catch (e) {
      debugPrint('خطأ في العثور على المهمة: $e');
      return null;
    }
  }

  // تحديث مهمة موجودة (Update)
  Future<bool> updateTask(Task updatedTask) async {
    try {
      final tasksKey = await _getCurrentUserTasksKey();
      if (tasksKey == null) return false;

      final prefs = await SharedPreferences.getInstance();
      final tasks = await getAllTasks();

      final index = tasks.indexWhere((task) => task.id == updatedTask.id);
      if (index == -1) {
        return false; // المهمة غير موجودة
      }

      tasks[index] = updatedTask;

      final tasksJson = tasks.map((task) => task.toMap()).toList();
      await prefs.setString(tasksKey, jsonEncode(tasksJson));
      return true;
    } catch (e) {
      debugPrint('خطأ في تحديث المهمة: $e');
      return false;
    }
  }

  // حذف مهمة (Delete)
  Future<bool> deleteTask(String taskId) async {
    try {
      final tasksKey = await _getCurrentUserTasksKey();
      if (tasksKey == null) return false;

      final prefs = await SharedPreferences.getInstance();
      final tasks = await getAllTasks();

      final initialLength = tasks.length;
      tasks.removeWhere((task) => task.id == taskId);

      if (tasks.length == initialLength) {
        return false; // المهمة غير موجودة
      }

      final tasksJson = tasks.map((task) => task.toMap()).toList();
      await prefs.setString(tasksKey, jsonEncode(tasksJson));
      return true;
    } catch (e) {
      debugPrint('خطأ في حذف المهمة: $e');
      return false;
    }
  }

  // تبديل حالة إكمال المهمة
  Future<bool> toggleTaskCompletion(String taskId) async {
    try {
      final task = await getTaskById(taskId);
      if (task == null) return false;

      final updatedTask = task.copyWith(
        isCompleted: !task.isCompleted,
        updatedAt: DateTime.now(),
      );

      return await updateTask(updatedTask);
    } catch (e) {
      debugPrint('خطأ في تبديل حالة المهمة: $e');
      return false;
    }
  }

  // البحث في المهام
  Future<List<Task>> searchTasks(String query) async {
    try {
      final tasks = await getAllTasks();
      if (query.isEmpty) return tasks;

      return tasks.where((task) {
        return task.title.toLowerCase().contains(query.toLowerCase()) ||
            task.description.toLowerCase().contains(query.toLowerCase());
      }).toList();
    } catch (e) {
      debugPrint('خطأ في البحث: $e');
      return [];
    }
  }

  // الحصول على المهام المكتملة
  Future<List<Task>> getCompletedTasks() async {
    final tasks = await getAllTasks();
    return tasks.where((task) => task.isCompleted).toList();
  }

  // الحصول على المهام غير المكتملة
  Future<List<Task>> getPendingTasks() async {
    final tasks = await getAllTasks();
    return tasks.where((task) => !task.isCompleted).toList();
  }

  // الحصول على المهام المفضلة
  Future<List<Task>> getFavoriteTasks() async {
    final tasks = await getAllTasks();
    final favoriteTasks = tasks.where((task) => task.isFavorite).toList();
    debugPrint('إجمالي المهام: ${tasks.length}');
    debugPrint('المهام المفضلة: ${favoriteTasks.length}');
    return favoriteTasks;
  }

  // تبديل حالة المفضلة للمهمة
  Future<bool> toggleTaskFavorite(String taskId) async {
    try {
      final task = await getTaskById(taskId);
      if (task == null) {
        debugPrint('المهمة غير موجودة: $taskId');
        return false;
      }

      debugPrint(
        'تبديل المفضلة للمهمة: ${task.title} من ${task.isFavorite} إلى ${!task.isFavorite}',
      );

      final updatedTask = task.copyWith(
        isFavorite: !task.isFavorite,
        updatedAt: DateTime.now(),
      );

      final result = await updateTask(updatedTask);
      debugPrint('نتيجة التحديث: $result');
      return result;
    } catch (e) {
      debugPrint('خطأ في تبديل حالة المفضلة: $e');
      return false;
    }
  }

  // مسح جميع المهام
  Future<bool> clearAllTasks() async {
    try {
      final tasksKey = await _getCurrentUserTasksKey();
      if (tasksKey == null) return false;

      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(tasksKey);
      return true;
    } catch (e) {
      debugPrint('خطأ في مسح المهام: $e');
      return false;
    }
  }
}
