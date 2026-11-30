import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:to_list/controllers/task_controller.dart';
import 'package:to_list/l10n/app_localizations.dart';
import 'package:to_list/models/task_model.dart';
import 'package:to_list/widgets/animated_empty_state.dart';
import 'tasks/task_details_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final taskController = Get.find<TaskController>();

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.favorites),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Obx(() {
        if (taskController.isLoading.value && taskController.tasks.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        final favoriteTasks = taskController.favoriteTasks;
        if (favoriteTasks.isEmpty) {
          return AnimatedEmptyState(
            icon: Icons.favorite_border,
            title: 'لا توجد مهام مفضلة',
            subtitle:
                'اسحب المهام لليمين لإضافتها للمفضلة\nأو اضغط على أيقونة القلب ❤️',
            iconColor: Colors.pink,
            buttonText: 'إضافة مهمة جديدة',
            onButtonPressed: () {
              Navigator.pushNamed(context, '/create_task');
            },
          );
        }

        return RefreshIndicator(
          onRefresh: taskController.loadTasks,
          child: ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: favoriteTasks.length,
            itemBuilder: (context, index) {
              final task = favoriteTasks[index];
              return FavoriteTaskItem(
                task: task,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => TaskDetailsScreen(task: task),
                  ),
                ),
                onToggleFavorite: () =>
                    taskController.toggleTaskFavorite(task.id),
                onToggleCompletion: () =>
                    taskController.toggleTaskCompletion(task.id),
              );
            },
          ),
        );
      }),
    );
  }
}

class FavoriteTaskItem extends StatelessWidget {
  final Task task;
  final VoidCallback? onTap;
  final VoidCallback? onToggleFavorite;
  final VoidCallback? onToggleCompletion;

  const FavoriteTaskItem({
    super.key,
    required this.task,
    this.onTap,
    this.onToggleFavorite,
    this.onToggleCompletion,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.pink.withValues(alpha: 0.2), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.pink.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: task.iconColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(task.icon, color: task.iconColor, size: 20),
        ),
        title: Text(
          task.title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            decoration: task.isCompleted
                ? TextDecoration.lineThrough
                : TextDecoration.none,
            color: task.isCompleted ? Colors.grey[500] : null,
          ),
        ),
        subtitle: Text(
          task.time,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: task.isCompleted ? Colors.grey[400] : null,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              onPressed: onToggleCompletion,
              icon: Icon(
                task.isCompleted
                    ? Icons.check_circle
                    : Icons.radio_button_unchecked,
                color: task.isCompleted ? Colors.green : Colors.grey[400],
              ),
              tooltip: task.isCompleted ? 'إلغاء الإكمال' : 'تم الإكمال',
            ),
            IconButton(
              onPressed: onToggleFavorite,
              icon: const Icon(Icons.favorite, color: Colors.pink),
              tooltip: 'إزالة من المفضلة',
            ),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}
