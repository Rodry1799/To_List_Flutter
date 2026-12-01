import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:to_list/models/task_model.dart';
import 'package:to_list/controllers/task_controller.dart';
import 'package:to_list/controllers/auth_controller.dart';
import 'package:to_list/l10n/app_localizations.dart';
import 'package:to_list/screens/tasks/enhanced_create_task.dart';
import 'package:to_list/screens/tasks/task_details_screen.dart';
import 'package:to_list/widgets/swipeable_task_item.dart';
import 'package:to_list/widgets/animated_empty_state.dart';
import 'package:to_list/controllers/color_controller.dart';
import 'package:to_list/utils/app_colors.dart';

class UpcomingTasksScreen extends StatefulWidget {
  const UpcomingTasksScreen({super.key});

  @override
  State<UpcomingTasksScreen> createState() => _UpcomingTasksScreenState();
}

class _UpcomingTasksScreenState extends State<UpcomingTasksScreen> {
  final TaskController _taskController = Get.find<TaskController>();
  String _selectedFilter = 'all';

  @override
  void initState() {
    super.initState();
    _taskController.loadTasks();
  }

  List<Task> _getFilteredTasks(List<Task> allTasks) {
    List<Task> filtered = List<Task>.from(allTasks);

    switch (_selectedFilter) {
      case 'pending':
        filtered = filtered.where((task) => !task.isCompleted).toList();
        break;
      case 'completed':
        filtered = filtered.where((task) => task.isCompleted).toList();
        break;
      case 'favorites':
        filtered = filtered.where((task) => task.isFavorite).toList();
        break;
    }

    filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return filtered;
  }

  Future<void> _toggleTaskCompletion(String taskId) async {
    await _taskController.toggleTaskCompletion(taskId);
  }

  Future<void> _toggleTaskFavorite(String taskId) async {
    await _taskController.toggleTaskFavorite(taskId);
  }

  Future<void> _deleteTask(String taskId) async {
    final success = await _taskController.deleteTask(taskId);
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم حذف المهمة بنجاح'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Obx(() {
        if (_taskController.isLoading.value && _taskController.tasks.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }
        final allTasks = _taskController.tasks.toList();
        final filteredTasks = _getFilteredTasks(allTasks);
        final authController = Get.find<AuthController>();
        return RefreshIndicator(
          onRefresh: _taskController.loadTasks,
          color: AppColors.primary,
          backgroundColor: AppColors.surface,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Welcome Section
                _buildWelcomeSection(authController, allTasks),

                const SizedBox(height: 20),

                // Date Section
                _buildDateSection(),

                const SizedBox(height: 20),

                // Filter Section
                _buildFilterSection(localizations),

                const SizedBox(height: 20),

                // Tasks Section
                _buildTasksSection(localizations, filteredTasks),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildWelcomeSection(
    AuthController authController,
    List<Task> allTasks,
  ) {
    final now = DateTime.now();
    final timeOfDay = now.hour < 12 ? 'صباح الخير' : 'مساء الخير';
    final displayName =
        authController.currentUser.value?.fullName ??
        (authController.userName.value.isNotEmpty
            ? authController.userName.value
            : 'مستخدم');
    final pendingCount = allTasks.where((t) => !t.isCompleted).length;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: AppColors.primaryGradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  timeOfDay,
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 4),
                Text(
                  displayName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'لديك $pendingCount مهمة معلقة من أصل ${allTasks.length}',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.task_alt_rounded, color: Colors.white, size: 28),
          ),
        ],
      ),
    );
  }

  Widget _buildDateSection() {
    final now = DateTime.now();
    final formatter = DateFormat('EEEE, dd MMM yyyy', 'ar');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'اليوم',
          style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 4),
        Text(
          formatter.format(now),
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildFilterSection(AppLocalizations localizations) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'تصفية المهام',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildFilterChip('all', 'الكل', Icons.list_rounded),
              const SizedBox(width: 8),
              _buildFilterChip('pending', 'معلقة', Icons.pending_actions_rounded),
              const SizedBox(width: 8),
              _buildFilterChip('completed', 'مكتملة', Icons.check_circle_rounded),
              const SizedBox(width: 8),
              _buildFilterChip('favorites', 'المفضلة', Icons.favorite_rounded),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChip(String value, String label, IconData icon) {
    final isSelected = _selectedFilter == value;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedFilter = value;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          gradient: isSelected
              ? const LinearGradient(colors: AppColors.primaryGradient)
              : null,
          color: isSelected ? null : AppColors.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? AppColors.primary
                : AppColors.border.withValues(alpha: 0.7),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected ? Colors.white : AppColors.textSecondary,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : AppColors.textSecondary,
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTasksSection(
    AppLocalizations localizations,
    List<Task> filteredTasks,
  ) {
    if (filteredTasks.isEmpty) {
      return _buildEmptyState();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'المهام (${filteredTasks.length})',
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const EnhancedCreateTaskScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('إضافة مهمة'),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primary,
                textStyle: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ...filteredTasks.map(
          (task) => SwipeableTaskItem(
            task: task,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => TaskDetailsScreen(task: task),
              ),
            ),
            onDelete: () => _deleteTask(task.id),
            onToggleCompletion: () => _toggleTaskCompletion(task.id),
            onToggleFavorite: () => _toggleTaskFavorite(task.id),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    final colorController = Get.find<ColorController>();
    String message;
    String subtitle;
    IconData icon;
    Color iconColor;

    switch (_selectedFilter) {
      case 'pending':
        message = 'لا توجد مهام معلقة';
        subtitle = 'جميع مهامك مكتملة!\nأحسنت العمل 🎉';
        icon = Icons.check_circle_outline;
        iconColor = Colors.green;
        break;
      case 'completed':
        message = 'لا توجد مهام مكتملة';
        subtitle = 'ابدأ بإنجاز مهامك\nلترى إنجازاتك هنا';
        icon = Icons.pending_outlined;
        iconColor = Colors.orange;
        break;
      case 'favorites':
        message = 'لا توجد مهام مفضلة';
        subtitle = 'اسحب المهام لليمين\nلإضافتها للمفضلة ⭐';
        icon = Icons.favorite_border;
        iconColor = Colors.pink;
        break;
      default:
        message = 'لا توجد مهام';
        subtitle = 'ابدأ بإضافة مهمة جديدة\nلتنظيم يومك بفعالية';
        icon = Icons.assignment_outlined;
        iconColor = colorController.primaryColor.value;
    }

    return AnimatedEmptyState(
      icon: icon,
      title: message,
      subtitle: subtitle,
      iconColor: iconColor,
      buttonText: 'إضافة مهمة جديدة',
      onButtonPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const EnhancedCreateTaskScreen(),
          ),
        );
      },
    );
  }
}
