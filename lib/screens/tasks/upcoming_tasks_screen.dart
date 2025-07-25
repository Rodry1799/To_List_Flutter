import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:to_list/models/task_model.dart';
import 'package:to_list/services/task_service.dart';
import 'package:to_list/controllers/auth_controller.dart';
import 'package:to_list/l10n/app_localizations.dart';
import 'package:to_list/screens/tasks/enhanced_create_task.dart';
import 'package:to_list/screens/tasks/task_details_screen.dart';
import 'package:to_list/widgets/swipeable_task_item.dart';
import 'package:to_list/widgets/animated_empty_state.dart';
import 'package:to_list/controllers/color_controller.dart';

class UpcomingTasksScreen extends StatefulWidget {
  const UpcomingTasksScreen({super.key});

  @override
  State<UpcomingTasksScreen> createState() => _UpcomingTasksScreenState();
}

class _UpcomingTasksScreenState extends State<UpcomingTasksScreen> {
  final TaskService _taskService = TaskService.instance;
  List<Task> _allTasks = [];
  List<Task> _filteredTasks = [];
  bool _isLoading = true;
  String _selectedFilter = 'all';

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final tasks = await _taskService.getAllTasks();
      setState(() {
        _allTasks = tasks;
        _filterTasks();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('خطأ في تحميل المهام: $e')));
      }
    }
  }

  void _filterTasks() {
    List<Task> filtered = _allTasks;

    // Filter by completion status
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

    // Sort by creation date (newest first)
    filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    setState(() {
      _filteredTasks = filtered;
    });
  }

  Future<void> _toggleTaskCompletion(String taskId) async {
    final success = await _taskService.toggleTaskCompletion(taskId);
    if (success) {
      await _loadTasks();
    }
  }

  Future<void> _toggleTaskFavorite(String taskId) async {
    final success = await _taskService.toggleTaskFavorite(taskId);
    if (success) {
      await _loadTasks();
    }
  }

  Future<void> _deleteTask(String taskId) async {
    final success = await _taskService.deleteTask(taskId);
    if (success) {
      await _loadTasks();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم حذف المهمة بنجاح'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.tasks),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const EnhancedCreateTaskScreen(),
                ),
              ).then((_) => _loadTasks());
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadTasks,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Obx(() {
                  final authController = Get.find<AuthController>();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Welcome Section
                      _buildWelcomeSection(authController),

                      const SizedBox(height: 24),

                      // Date Section
                      _buildDateSection(),

                      const SizedBox(height: 24),

                      // Filter Section
                      _buildFilterSection(localizations),

                      const SizedBox(height: 20),

                      // Tasks Section
                      _buildTasksSection(localizations),
                    ],
                  );
                }),
              ),
            ),
    );
  }

  Widget _buildWelcomeSection(AuthController authController) {
    final now = DateTime.now();
    final timeOfDay = now.hour < 12
        ? 'صباح الخير'
        : now.hour < 17
        ? 'مساء الخير'
        : 'مساء الخير';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Colors.blue, Colors.blueAccent],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  timeOfDay,
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const SizedBox(height: 4),
                Text(
                  authController.userName.value.isNotEmpty
                      ? authController.userName.value
                      : 'مستخدم',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'لديك ${_filteredTasks.where((t) => !t.isCompleted).length} مهمة معلقة',
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.task_alt, color: Colors.white, size: 30),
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
        Text('اليوم', style: TextStyle(fontSize: 14, color: Colors.grey[600])),
        const SizedBox(height: 4),
        Text(
          formatter.format(now),
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildFilterSection(AppLocalizations localizations) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'تصفية المهام',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildFilterChip('all', 'الكل', Icons.list),
              const SizedBox(width: 8),
              _buildFilterChip('pending', 'معلقة', Icons.pending),
              const SizedBox(width: 8),
              _buildFilterChip('completed', 'مكتملة', Icons.check_circle),
              const SizedBox(width: 8),
              _buildFilterChip('favorites', 'المفضلة', Icons.favorite),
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
          _filterTasks();
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue : Colors.grey[100],
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? Colors.blue : Colors.grey[300]!,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected ? Colors.white : Colors.grey[600],
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.grey[700],
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTasksSection(AppLocalizations localizations) {
    if (_filteredTasks.isEmpty) {
      return _buildEmptyState();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'المهام (${_filteredTasks.length})',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            TextButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const EnhancedCreateTaskScreen(),
                  ),
                ).then((_) => _loadTasks());
              },
              icon: const Icon(Icons.add, size: 16),
              label: const Text('إضافة مهمة'),
              style: TextButton.styleFrom(
                foregroundColor: Colors.blue,
                textStyle: const TextStyle(fontSize: 12),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ..._filteredTasks.map(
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
        ).then((_) => _loadTasks());
      },
    );
  }
}
