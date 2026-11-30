import 'package:flutter/material.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:to_list/database/database_helper.dart';
import 'package:to_list/models/task_model.dart';
import 'package:to_list/services/auth_service.dart';

class TaskService {
  static TaskService? _instance;
  final AuthService _authService = AuthService.instance;
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  TaskService._internal();

  static TaskService get instance {
    _instance ??= TaskService._internal();
    return _instance!;
  }

  /// الحصول على معرف المستخدم الحالي
  Future<String?> _getCurrentUserId() async {
    final currentUser = await _authService.getCurrentUser();
    if (currentUser == null) {
      debugPrint('لا يوجد مستخدم مسجل الدخول');
      return null;
    }
    return currentUser.id;
  }

  /// جلب المهام الفرعية لمجموعة من المهام دفعة واحدة لتجنب N+1 queries
  Future<Map<String, List<SubTask>>> _getSubtasksForTasks(
    Database db,
    List<String> taskIds,
  ) async {
    if (taskIds.isEmpty) return {};
    final placeholders = List.filled(taskIds.length, '?').join(',');
    final rows = await db.query(
      'subtasks',
      where: 'task_id IN ($placeholders)',
      whereArgs: taskIds,
    );

    final Map<String, List<SubTask>> result = {};
    for (final row in rows) {
      final taskId = row['task_id'] as String;
      result.putIfAbsent(taskId, () => []).add(
            DatabaseHelper.subtaskFromDbMap(row),
          );
    }
    return result;
  }

  Future<List<Task>> _hydrateTasks(
    Database db,
    List<Map<String, dynamic>> taskRows,
  ) async {
    if (taskRows.isEmpty) return [];
    final taskIds = taskRows.map((r) => r['id'] as String).toList();
    final subtasksMap = await _getSubtasksForTasks(db, taskIds);

    return taskRows.map((row) {
      final id = row['id'] as String;
      return DatabaseHelper.taskFromDbMap(
        row,
        subtasks: subtasksMap[id] ?? const [],
      );
    }).toList();
  }

  // إنشاء مهمة جديدة (Create)
  Future<bool> createTask(Task task) async {
    try {
      final userId = await _getCurrentUserId();
      if (userId == null) return false;

      final db = await _dbHelper.database;
      await db.transaction((txn) async {
        await txn.insert(
          'tasks',
          DatabaseHelper.taskToDbMap(task, userId),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
        for (final sub in task.subtasks) {
          await txn.insert(
            'subtasks',
            DatabaseHelper.subtaskToDbMap(sub, task.id),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      });
      return true;
    } catch (e) {
      debugPrint('خطأ في إنشاء المهمة: $e');
      return false;
    }
  }

  // قراءة جميع المهام (Read)
  Future<List<Task>> getAllTasks() async {
    try {
      final userId = await _getCurrentUserId();
      if (userId == null) return [];

      final db = await _dbHelper.database;
      final rows = await db.query(
        'tasks',
        where: 'user_id = ?',
        whereArgs: [userId],
        orderBy: 'created_at ASC',
      );
      return await _hydrateTasks(db, rows);
    } catch (e) {
      debugPrint('خطأ في قراءة المهام: $e');
      return [];
    }
  }

  // قراءة مهمة واحدة بالمعرف (Read)
  Future<Task?> getTaskById(String id) async {
    try {
      final userId = await _getCurrentUserId();
      if (userId == null) return null;

      final db = await _dbHelper.database;
      final rows = await db.query(
        'tasks',
        where: 'id = ? AND user_id = ?',
        whereArgs: [id, userId],
        limit: 1,
      );
      if (rows.isEmpty) return null;
      final hydrated = await _hydrateTasks(db, rows);
      return hydrated.first;
    } catch (e) {
      debugPrint('خطأ في العثور على المهمة: $e');
      return null;
    }
  }

  // تحديث مهمة موجودة (Update)
  Future<bool> updateTask(Task updatedTask) async {
    try {
      final userId = await _getCurrentUserId();
      if (userId == null) return false;

      final db = await _dbHelper.database;
      return await db.transaction((txn) async {
        final updatedCount = await txn.update(
          'tasks',
          DatabaseHelper.taskToDbMap(updatedTask, userId),
          where: 'id = ? AND user_id = ?',
          whereArgs: [updatedTask.id, userId],
        );

        if (updatedCount == 0) {
          return false;
        }

        // استبدال المهام الفرعية
        await txn.delete(
          'subtasks',
          where: 'task_id = ?',
          whereArgs: [updatedTask.id],
        );
        for (final sub in updatedTask.subtasks) {
          await txn.insert(
            'subtasks',
            DatabaseHelper.subtaskToDbMap(sub, updatedTask.id),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
        return true;
      });
    } catch (e) {
      debugPrint('خطأ في تحديث المهمة: $e');
      return false;
    }
  }

  // حذف مهمة (Delete)
  Future<bool> deleteTask(String taskId) async {
    try {
      final userId = await _getCurrentUserId();
      if (userId == null) return false;

      final db = await _dbHelper.database;
      final deletedCount = await db.delete(
        'tasks',
        where: 'id = ? AND user_id = ?',
        whereArgs: [taskId, userId],
      );
      return deletedCount > 0;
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

  // البحث في المهام عبر SQL
  Future<List<Task>> searchTasks(String query) async {
    try {
      if (query.isEmpty) return await getAllTasks();

      final userId = await _getCurrentUserId();
      if (userId == null) return [];

      final db = await _dbHelper.database;
      final pattern = '%$query%';
      final rows = await db.query(
        'tasks',
        where: 'user_id = ? AND (title LIKE ? OR description LIKE ?)',
        whereArgs: [userId, pattern, pattern],
        orderBy: 'created_at ASC',
      );
      return await _hydrateTasks(db, rows);
    } catch (e) {
      debugPrint('خطأ في البحث: $e');
      return [];
    }
  }

  // الحصول على المهام المكتملة
  Future<List<Task>> getCompletedTasks() async {
    try {
      final userId = await _getCurrentUserId();
      if (userId == null) return [];

      final db = await _dbHelper.database;
      final rows = await db.query(
        'tasks',
        where: 'user_id = ? AND is_completed = 1',
        whereArgs: [userId],
        orderBy: 'created_at ASC',
      );
      return await _hydrateTasks(db, rows);
    } catch (e) {
      debugPrint('خطأ في جلب المهام المكتملة: $e');
      return [];
    }
  }

  // الحصول على المهام غير المكتملة
  Future<List<Task>> getPendingTasks() async {
    try {
      final userId = await _getCurrentUserId();
      if (userId == null) return [];

      final db = await _dbHelper.database;
      final rows = await db.query(
        'tasks',
        where: 'user_id = ? AND is_completed = 0',
        whereArgs: [userId],
        orderBy: 'created_at ASC',
      );
      return await _hydrateTasks(db, rows);
    } catch (e) {
      debugPrint('خطأ في جلب المهام غير المكتملة: $e');
      return [];
    }
  }

  // الحصول على المهام المفضلة
  Future<List<Task>> getFavoriteTasks() async {
    try {
      final userId = await _getCurrentUserId();
      if (userId == null) return [];

      final db = await _dbHelper.database;
      final rows = await db.query(
        'tasks',
        where: 'user_id = ? AND is_favorite = 1',
        whereArgs: [userId],
        orderBy: 'created_at ASC',
      );
      return await _hydrateTasks(db, rows);
    } catch (e) {
      debugPrint('خطأ في جلب المهام المفضلة: $e');
      return [];
    }
  }

  // تبديل حالة المفضلة للمهمة
  Future<bool> toggleTaskFavorite(String taskId) async {
    try {
      final task = await getTaskById(taskId);
      if (task == null) {
        debugPrint('المهمة غير موجودة: $taskId');
        return false;
      }

      final updatedTask = task.copyWith(
        isFavorite: !task.isFavorite,
        updatedAt: DateTime.now(),
      );

      return await updateTask(updatedTask);
    } catch (e) {
      debugPrint('خطأ في تبديل حالة المفضلة: $e');
      return false;
    }
  }

  // مسح جميع المهام للمستخدم الحالي
  Future<bool> clearAllTasks() async {
    try {
      final userId = await _getCurrentUserId();
      if (userId == null) return false;

      final db = await _dbHelper.database;
      await db.delete(
        'tasks',
        where: 'user_id = ?',
        whereArgs: [userId],
      );
      return true;
    } catch (e) {
      debugPrint('خطأ في مسح المهام: $e');
      return false;
    }
  }
}
