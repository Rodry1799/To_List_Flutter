import 'package:flutter/material.dart';
import 'package:to_list/models/task_model.dart';
import 'package:to_list/l10n/app_localizations.dart';

class SwipeableTaskItem extends StatelessWidget {
  final Task task;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;
  final VoidCallback? onToggleCompletion;
  final VoidCallback? onToggleFavorite;

  const SwipeableTaskItem({
    super.key,
    required this.task,
    this.onTap,
    this.onDelete,
    this.onToggleCompletion,
    this.onToggleFavorite,
  });

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Dismissible(
      key: Key(task.id),
      background: _buildSwipeBackground(
        context,
        alignment: Alignment.centerLeft,
        color: Colors.pink,
        icon: Icons.favorite,
        label: localizations.addToFavorites,
      ),
      secondaryBackground: _buildSwipeBackground(
        context,
        alignment: Alignment.centerRight,
        color: Colors.red,
        icon: Icons.delete,
        label: localizations.swipeLeftToDelete,
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          // السحب لليمين - إضافة للمفضلة
          if (onToggleFavorite != null) {
            onToggleFavorite!();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  task.isFavorite
                      ? localizations.removeFromFavorites
                      : localizations.addToFavorites,
                ),
                duration: const Duration(seconds: 2),
              ),
            );
          }
          return false; // لا نريد حذف العنصر
        } else if (direction == DismissDirection.endToStart) {
          // السحب لليسار - حذف
          return await _showDeleteConfirmation(context);
        }
        return false;
      },
      onDismissed: (direction) {
        if (direction == DismissDirection.endToStart && onDelete != null) {
          onDelete!();
        }
      },
      child: _buildTaskCard(context),
    );
  }

  Widget _buildSwipeBackground(
    BuildContext context, {
    required Alignment alignment,
    required Color color,
    required IconData icon,
    required String label,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Align(
        alignment: alignment,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: Colors.white, size: 28),
              const SizedBox(height: 4),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTaskCard(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          border: task.isFavorite
              ? Border.all(
                  color: Colors.pink.withValues(alpha: 0.3),
                  width: 1.5,
                )
              : null,
          boxShadow: [
            BoxShadow(
              color: task.isFavorite
                  ? Colors.pink.withValues(alpha: 0.1)
                  : Colors.grey.withValues(alpha: 0.1),
              spreadRadius: 1,
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // أيقونة المهمة
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: task.iconColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(task.icon, color: task.iconColor, size: 20),
            ),
            const SizedBox(width: 16),

            // محتوى المهمة
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          task.title,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                decoration: task.isCompleted
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                                color: task.isCompleted
                                    ? Colors.grey[500]
                                    : null,
                              ),
                        ),
                      ),
                      if (task.isFavorite)
                        const Icon(
                          Icons.favorite,
                          color: Colors.pink,
                          size: 16,
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    task.time,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: task.isCompleted ? Colors.grey[400] : null,
                    ),
                  ),
                ],
              ),
            ),

            // زر تبديل حالة الإكمال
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

            // سهم للانتقال إلى التفاصيل
            Icon(Icons.arrow_forward_ios, color: Colors.grey[400], size: 16),
          ],
        ),
      ),
    );
  }

  Future<bool> _showDeleteConfirmation(BuildContext context) async {
    final localizations = AppLocalizations.of(context)!;

    return await showDialog<bool>(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: const Text('تأكيد الحذف'),
              content: Text('هل أنت متأكد من حذف المهمة "${task.title}"؟'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: Text(localizations.cancel),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  style: TextButton.styleFrom(foregroundColor: Colors.red),
                  child: const Text('حذف'),
                ),
              ],
            );
          },
        ) ??
        false;
  }
}
