import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:to_list/controllers/task_controller.dart';
import 'package:to_list/models/task_model.dart';
import 'package:to_list/screens/tasks/enhanced_create_task.dart';
import 'package:to_list/screens/tasks/task_details_screen.dart';
import 'package:to_list/utils/app_colors.dart';

class ProgressTrackingScreen extends StatefulWidget {
  const ProgressTrackingScreen({super.key});

  @override
  State<ProgressTrackingScreen> createState() => _ProgressTrackingScreenState();
}

class _ProgressTrackingScreenState extends State<ProgressTrackingScreen>
    with TickerProviderStateMixin {
  final TaskController _taskController = Get.find<TaskController>();

  late AnimationController _progressController;
  late Animation<double> _progressAnimation;

  String _selectedTimeframe = 'الكل';
  bool _showDetailedView = false;
  String? _editingTaskId;

  @override
  void initState() {
    super.initState();
    _progressController = AnimationController(
      duration: const Duration(milliseconds: 900),
      vsync: this,
    );
    _progressAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _progressController, curve: Curves.easeOutCubic),
    );
    _progressController.forward();
    _taskController.loadTasks();
  }

  @override
  void dispose() {
    _progressController.dispose();
    super.dispose();
  }

  List<Task> _filterByTimeframe(List<Task> allTasks) {
    final now = DateTime.now();
    switch (_selectedTimeframe) {
      case 'هذا الأسبوع':
        final weekStart = DateTime(now.year, now.month, now.day)
            .subtract(const Duration(days: 6));
        return allTasks
            .where((t) => !t.createdAt.isBefore(weekStart))
            .toList();
      case 'هذا الشهر':
        return allTasks
            .where(
              (t) =>
                  t.createdAt.year == now.year &&
                  t.createdAt.month == now.month,
            )
            .toList();
      default:
        return allTasks;
    }
  }

  List<_ChartBarData> _buildChartData(List<Task> tasks) {
    final now = DateTime.now();

    if (_selectedTimeframe == 'هذا الأسبوع') {
      return List.generate(7, (i) {
        final day = DateTime(now.year, now.month, now.day)
            .subtract(Duration(days: 6 - i));
        final dayTasks = tasks.where(
          (t) =>
              t.createdAt.year == day.year &&
              t.createdAt.month == day.month &&
              t.createdAt.day == day.day,
        );
        final avg = dayTasks.isEmpty
            ? 0.0
            : dayTasks.fold<double>(0.0, (s, t) => s + t.effectiveProgress) /
                dayTasks.length;
        return _ChartBarData(
          DateFormat('E', 'ar').format(day),
          avg,
          dayTasks.length,
        );
      });
    }

    if (_selectedTimeframe == 'هذا الشهر') {
      return List.generate(4, (weekIndex) {
        final minDay = weekIndex * 7 + 1;
        final maxDay = weekIndex == 3 ? 31 : (weekIndex + 1) * 7;
        final weekTasks = tasks.where(
          (t) => t.createdAt.day >= minDay && t.createdAt.day <= maxDay,
        );
        final avg = weekTasks.isEmpty
            ? 0.0
            : weekTasks.fold<double>(0.0, (s, t) => s + t.effectiveProgress) /
                weekTasks.length;
        return _ChartBarData('أسبوع ${weekIndex + 1}', avg, weekTasks.length);
      });
    }

    // 'الكل' -> تقسيم حقيقي لحالات المهام أو آخر 5 أشهر
    return List.generate(5, (i) {
      final monthDate = DateTime(now.year, now.month - (4 - i), 1);
      final monthTasks = tasks.where(
        (t) =>
            t.createdAt.year == monthDate.year &&
            t.createdAt.month == monthDate.month,
      );
      final avg = monthTasks.isEmpty
          ? 0.0
          : monthTasks.fold<double>(0.0, (s, t) => s + t.effectiveProgress) /
              monthTasks.length;
      return _ChartBarData(
        DateFormat('MMM', 'ar').format(monthDate),
        avg,
        monthTasks.length,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.textPrimary,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'تتبع التقدم',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: AppColors.textPrimary),
            tooltip: 'تحديث البيانات',
            onPressed: _taskController.loadTasks,
          ),
        ],
      ),
      body: Obx(() {
        if (_taskController.isLoading.value && _taskController.tasks.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }

        final scopedTasks = _filterByTimeframe(_taskController.tasks.toList());

        return RefreshIndicator(
          onRefresh: _taskController.loadTasks,
          color: AppColors.primary,
          backgroundColor: AppColors.surface,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildOverallProgress(scopedTasks),
                const SizedBox(height: 18),
                _buildTimeframeSelector(),
                const SizedBox(height: 18),
                _buildChartSection(scopedTasks),
                const SizedBox(height: 18),
                _buildStatisticsCards(scopedTasks),
                const SizedBox(height: 18),
                _buildTasksList(scopedTasks),
              ],
            ),
          ),
        );
      }),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const EnhancedCreateTaskScreen(),
            ),
          );
        },
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text(
          'إضافة مهمة',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildOverallProgress(List<Task> tasks) {
    final totalCount = tasks.length;
    final completedCount =
        tasks.where((t) => t.isCompleted || t.effectiveProgress >= 100).length;
    final inProgressCount = tasks
        .where(
          (t) =>
              !t.isCompleted &&
              t.effectiveProgress > 0 &&
              t.effectiveProgress < 100,
        )
        .length;
    final pendingCount = tasks
        .where((t) => !t.isCompleted && t.effectiveProgress == 0)
        .length;

    final double overallProgress = totalCount == 0
        ? 0.0
        : tasks.fold<double>(0.0, (sum, t) => sum + t.effectiveProgress) /
            totalCount;

    return AnimatedBuilder(
      animation: _progressAnimation,
      builder: (context, child) {
        final animatedPercent = overallProgress * _progressAnimation.value;
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.border.withValues(alpha: 0.7)),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'التقدم الإجمالي الحقيقي',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '$totalCount مهمة',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 128,
                    height: 128,
                    child: CircularProgressIndicator(
                      value: (animatedPercent / 100).clamp(0.0, 1.0),
                      strokeWidth: 10,
                      backgroundColor: AppColors.background,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        overallProgress >= 100
                            ? AppColors.success
                            : AppColors.primary,
                      ),
                      strokeCap: StrokeCap.round,
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${animatedPercent.toInt()}%',
                        style: const TextStyle(
                          fontSize: 28,
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Text(
                        'نسبة الإنجاز',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildProgressStat(
                    'مكتملة',
                    '$completedCount',
                    AppColors.success,
                  ),
                  _buildProgressStat(
                    'جارية',
                    '$inProgressCount',
                    AppColors.warning,
                  ),
                  _buildProgressStat(
                    'معلقة',
                    '$pendingCount',
                    AppColors.textSecondary,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildProgressStat(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildTimeframeSelector() {
    const timeframes = ['الكل', 'هذا الأسبوع', 'هذا الشهر'];

    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: timeframes.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final label = timeframes[index];
          final isSelected = _selectedTimeframe == label;
          return GestureDetector(
            onTap: () => setState(() => _selectedTimeframe = label),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                gradient: isSelected
                    ? const LinearGradient(colors: AppColors.primaryGradient)
                    : null,
                color: isSelected ? null : AppColors.card,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.border.withValues(alpha: 0.7),
                ),
              ),
              child: Center(
                child: Text(
                  label,
                  style: TextStyle(
                    color: isSelected ? Colors.white : AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildChartSection(List<Task> tasks) {
    final bars = _buildChartData(tasks);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'مخطط الإنجاز',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                _selectedTimeframe,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 175,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: bars.map((bar) {
                final barHeight = (bar.value / 100.0) * 120.0;
                return Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        '${bar.value.toInt()}%',
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 350),
                        width: 22,
                        height: barHeight < 6 && bar.count > 0
                            ? 6
                            : barHeight,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: bar.value >= 100
                                ? [AppColors.success, const Color(0xFF69F0AE)]
                                : AppColors.primaryGradient,
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        bar.label,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatisticsCards(List<Task> tasks) {
    final total = tasks.length;
    final completed =
        tasks.where((t) => t.isCompleted || t.effectiveProgress >= 100).length;
    final remaining = total - completed;
    final completionRate =
        total == 0 ? 0 : ((completed / total) * 100).round();

    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'معدل الإكمال',
            '$completionRate%',
            Icons.trending_up_rounded,
            AppColors.success,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: _buildStatCard(
            'المهام المتبقية',
            '$remaining مهمة',
            Icons.pending_actions_rounded,
            AppColors.warning,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.7)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTasksList(List<Task> tasks) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'تفاصيل تقدم المهام (${tasks.length})',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                Row(
                  children: [
                    const Text(
                      'التفاصيل',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Switch(
                      value: _showDetailedView,
                      onChanged: (v) => setState(() => _showDetailedView = v),
                      activeThumbColor: AppColors.primary,
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (tasks.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 32, horizontal: 20),
              child: Center(
                child: Text(
                  'لا توجد مهام في هذه الفترة الزمنية',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
            )
          else
            ...tasks.map(_buildTaskItem),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildTaskItem(Task task) {
    final isEditing = _editingTaskId == task.id;
    final progress = task.effectiveProgress;
    final barColor = progress >= 100 ? AppColors.success : task.iconColor;

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => TaskDetailsScreen(task: task),
        ),
      ),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isEditing
              ? AppColors.primary.withValues(alpha: 0.08)
              : AppColors.background,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isEditing
                ? AppColors.primary
                : AppColors.border.withValues(alpha: 0.6),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: task.iconColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(task.icon, color: task.iconColor, size: 18),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    task.title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                      decoration: task.isCompleted
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  '${progress.toInt()}%',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: barColor,
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () {
                    setState(() {
                      _editingTaskId = isEditing ? null : task.id;
                    });
                  },
                  icon: Icon(
                    isEditing ? Icons.check_circle_rounded : Icons.edit_rounded,
                    size: 20,
                    color: isEditing
                        ? AppColors.success
                        : AppColors.textSecondary,
                  ),
                  visualDensity: VisualDensity.compact,
                  tooltip: isEditing ? 'إنهاء التعديل' : 'تعديل النسبة',
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (isEditing)
              Slider(
                value: progress,
                min: 0,
                max: 100,
                divisions: 20,
                activeColor: AppColors.primary,
                inactiveColor: AppColors.surface,
                onChanged: (value) async {
                  final updated = task.copyWith(
                    progress: value,
                    isCompleted: value >= 100,
                    updatedAt: DateTime.now(),
                  );
                  await _taskController.updateTask(updated);
                },
              )
            else
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress / 100,
                  backgroundColor: AppColors.surface,
                  valueColor: AlwaysStoppedAnimation<Color>(barColor),
                  minHeight: 6,
                ),
              ),
            if (_showDetailedView) ...[
              const SizedBox(height: 8),
              Text(
                'الموعد: ${task.time}  •  أُنشئت في ${DateFormat('d/M/yyyy').format(task.createdAt)}',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ChartBarData {
  final String label;
  final double value;
  final int count;

  _ChartBarData(this.label, this.value, this.count);
}
