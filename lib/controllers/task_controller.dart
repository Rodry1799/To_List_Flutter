import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:to_list/models/task_model.dart';
import 'package:to_list/services/task_service.dart';

class TaskController extends GetxController {
  final TaskService _taskService = TaskService.instance;

  final RxList<Task> tasks = <Task>[].obs;
  final RxBool isLoading = false.obs;

  List<Task> get favoriteTasks =>
      tasks.where((task) => task.isFavorite).toList();

  List<Task> get completedTasks =>
      tasks.where((task) => task.isCompleted).toList();

  List<Task> get pendingTasks =>
      tasks.where((task) => !task.isCompleted).toList();

  @override
  void onInit() {
    super.onInit();
    loadTasks();
  }

  Future<void> loadTasks() async {
    try {
      isLoading.value = true;
      final loaded = await _taskService.getAllTasks();
      tasks.assignAll(loaded);
    } catch (e) {
      debugPrint('خطأ في تحميل المهام: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> createTask(Task task) async {
    final success = await _taskService.createTask(task);
    if (success) {
      tasks.add(task);
    }
    return success;
  }

  Future<bool> updateTask(Task updatedTask) async {
    final success = await _taskService.updateTask(updatedTask);
    if (success) {
      final index = tasks.indexWhere((t) => t.id == updatedTask.id);
      if (index != -1) {
        tasks[index] = updatedTask;
      } else {
        await loadTasks();
      }
    }
    return success;
  }

  Future<bool> deleteTask(String taskId) async {
    final success = await _taskService.deleteTask(taskId);
    if (success) {
      tasks.removeWhere((t) => t.id == taskId);
    }
    return success;
  }

  Future<bool> toggleTaskCompletion(String taskId) async {
    final success = await _taskService.toggleTaskCompletion(taskId);
    if (success) {
      final index = tasks.indexWhere((t) => t.id == taskId);
      if (index != -1) {
        final current = tasks[index];
        tasks[index] = current.copyWith(
          isCompleted: !current.isCompleted,
          updatedAt: DateTime.now(),
        );
      } else {
        await loadTasks();
      }
    }
    return success;
  }

  Future<bool> toggleTaskFavorite(String taskId) async {
    final success = await _taskService.toggleTaskFavorite(taskId);
    if (success) {
      final index = tasks.indexWhere((t) => t.id == taskId);
      if (index != -1) {
        final current = tasks[index];
        tasks[index] = current.copyWith(
          isFavorite: !current.isFavorite,
          updatedAt: DateTime.now(),
        );
      } else {
        await loadTasks();
      }
    }
    return success;
  }

  Future<bool> clearAllTasks() async {
    final success = await _taskService.clearAllTasks();
    if (success) {
      tasks.clear();
    }
    return success;
  }
}
