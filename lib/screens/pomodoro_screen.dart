import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:to_list/controllers/color_controller.dart';
import 'package:to_list/controllers/pomodoro_controller.dart';
import 'package:to_list/controllers/task_controller.dart';
import 'package:to_list/utils/app_colors.dart';

class PomodoroScreen extends StatelessWidget {
  const PomodoroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pomodoroController = Get.put(PomodoroController());
    final colorController = Get.find<ColorController>();
    final taskController = Get.find<TaskController>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'مؤقت بومودورو للتركيز',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune_rounded),
            tooltip: 'تعديل أوقات الجلسات',
            onPressed: () => _showSettingsDialog(context, pomodoroController),
          ),
        ],
      ),
      body: Obx(() {
        final mode = pomodoroController.currentMode.value;
        final isWork = mode == PomodoroMode.work;
        final primaryColor = colorController.primaryColor.value;
        final activeColor = isWork
            ? primaryColor
            : (mode == PomodoroMode.shortBreak
                ? Colors.tealAccent
                : Colors.amberAccent);

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            children: [
              // 1. أزرار تبديل الأنماط
              _buildModeSelector(pomodoroController, activeColor),

              const SizedBox(height: 36),

              // 2. المؤقت الدائري الكبير
              _buildTimerCircle(pomodoroController, activeColor),

              const SizedBox(height: 36),

              // 3. أزرار التحكم
              _buildControlButtons(pomodoroController, activeColor),

              const SizedBox(height: 40),

              // 4. بطاقة المهمة المرتبطة بجلسة التركيز
              _buildTaskCard(context, pomodoroController, taskController, primaryColor),

              const SizedBox(height: 20),

              // 5. عدد الجلسات المكتملة
              _buildSessionsCounter(pomodoroController),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildModeSelector(
    PomodoroController controller,
    Color activeColor,
  ) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          _buildModeTab(
            controller,
            PomodoroMode.work,
            'تركيز (${controller.workDuration}د)',
            activeColor,
          ),
          _buildModeTab(
            controller,
            PomodoroMode.shortBreak,
            'استراحة (${controller.shortBreakDuration}د)',
            activeColor,
          ),
          _buildModeTab(
            controller,
            PomodoroMode.longBreak,
            'طويلة (${controller.longBreakDuration}د)',
            activeColor,
          ),
        ],
      ),
    );
  }

  Widget _buildModeTab(
    PomodoroController controller,
    PomodoroMode mode,
    String title,
    Color activeColor,
  ) {
    final isSelected = controller.currentMode.value == mode;
    return Expanded(
      child: GestureDetector(
        onTap: () => controller.switchMode(mode),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? activeColor.withValues(alpha: 0.15) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: isSelected
                ? Border.all(color: activeColor.withValues(alpha: 0.5))
                : null,
          ),
          child: Center(
            child: Text(
              title,
              style: TextStyle(
                color: isSelected ? activeColor : AppColors.textSecondary,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                fontSize: 13,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTimerCircle(
    PomodoroController controller,
    Color activeColor,
  ) {
    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          width: 250,
          height: 250,
          child: CircularProgressIndicator(
            value: controller.progress,
            strokeWidth: 12,
            backgroundColor: AppColors.card,
            valueColor: AlwaysStoppedAnimation<Color>(activeColor),
            strokeCap: StrokeCap.round,
          ),
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              controller.formattedTime,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 54,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: activeColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                controller.modeTitle,
                style: TextStyle(
                  color: activeColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildControlButtons(
    PomodoroController controller,
    Color activeColor,
  ) {
    final isRunning = controller.isRunning.value;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // زر إعادة الضبط
        IconButton.filledTonal(
          onPressed: controller.resetTimer,
          icon: const Icon(Icons.replay_rounded),
          tooltip: 'إعادة الضبط',
          style: IconButton.styleFrom(
            backgroundColor: AppColors.card,
            foregroundColor: Colors.white70,
            padding: const EdgeInsets.all(14),
          ),
        ),
        const SizedBox(width: 20),

        // زر التشغيل / الإيقاف المؤقت
        GestureDetector(
          onTap: () {
            if (isRunning) {
              controller.pauseTimer();
            } else {
              controller.startTimer();
            }
          },
          child: Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: activeColor,
              boxShadow: [
                BoxShadow(
                  color: activeColor.withValues(alpha: 0.4),
                  blurRadius: 20,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Icon(
              isRunning ? Icons.pause_rounded : Icons.play_arrow_rounded,
              color: Colors.black,
              size: 40,
            ),
          ),
        ),
        const SizedBox(width: 20),

        // زر الانتقال للمرحلة التالية
        IconButton.filledTonal(
          onPressed: () {
            if (controller.currentMode.value == PomodoroMode.work) {
              controller.switchMode(PomodoroMode.shortBreak);
            } else {
              controller.switchMode(PomodoroMode.work);
            }
          },
          icon: const Icon(Icons.skip_next_rounded),
          tooltip: 'تخطي إلى المرحلة التالية',
          style: IconButton.styleFrom(
            backgroundColor: AppColors.card,
            foregroundColor: Colors.white70,
            padding: const EdgeInsets.all(14),
          ),
        ),
      ],
    );
  }

  Widget _buildTaskCard(
    BuildContext context,
    PomodoroController pomodoroController,
    TaskController taskController,
    Color primaryColor,
  ) {
    final task = pomodoroController.selectedTask.value;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: primaryColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              task?.icon ?? Icons.track_changes_rounded,
              color: task?.iconColor ?? primaryColor,
              size: 24,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task != null ? 'المهمة الجارية' : 'التركيز على مهمة محددة',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  task?.title ?? 'لم يتم تحديد مهمة',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () => _showTaskPicker(context, pomodoroController, taskController),
            style: TextButton.styleFrom(foregroundColor: primaryColor),
            child: Text(task != null ? 'تغيير' : 'اختيار'),
          ),
        ],
      ),
    );
  }

  Widget _buildSessionsCounter(PomodoroController controller) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.card.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.local_fire_department_rounded, color: Colors.amber, size: 20),
          const SizedBox(width: 8),
          Text(
            'الجلسات المنجزة اليوم: ${controller.completedSessions.value}',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  void _showTaskPicker(
    BuildContext context,
    PomodoroController pomodoroController,
    TaskController taskController,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'اختر مهمة للتركيز عليها',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 16),
              if (taskController.pendingTasks.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: Text(
                      'لا توجد مهام معلقة حالياً',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                )
              else
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: taskController.pendingTasks.length,
                    itemBuilder: (context, index) {
                      final t = taskController.pendingTasks[index];
                      return ListTile(
                        leading: Icon(t.icon, color: t.iconColor),
                        title: Text(t.title, style: const TextStyle(color: Colors.white)),
                        subtitle: Text(t.time, style: const TextStyle(color: Colors.grey)),
                        trailing: pomodoroController.selectedTask.value?.id == t.id
                            ? const Icon(Icons.check_circle, color: Colors.green)
                            : null,
                        onTap: () {
                          pomodoroController.selectTask(t);
                          Navigator.pop(context);
                        },
                      );
                    },
                  ),
                ),
              ListTile(
                leading: const Icon(Icons.clear_rounded, color: Colors.redAccent),
                title: const Text('إلغاء ربط المهمة', style: TextStyle(color: Colors.redAccent)),
                onTap: () {
                  pomodoroController.selectTask(null);
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showSettingsDialog(
    BuildContext context,
    PomodoroController controller,
  ) {
    int work = controller.workDuration.value;
    int shortB = controller.shortBreakDuration.value;
    int longB = controller.longBreakDuration.value;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: AppColors.card,
              title: const Text(
                'إعدادات أوقات بومودورو',
                style: TextStyle(color: Colors.white),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildSliderTile('وقت العمل والتركيز', work, 5, 60, (v) {
                    setState(() => work = v.toInt());
                  }),
                  _buildSliderTile('الاستراحة القصيرة', shortB, 1, 15, (v) {
                    setState(() => shortB = v.toInt());
                  }),
                  _buildSliderTile('الاستراحة الطويلة', longB, 5, 30, (v) {
                    setState(() => longB = v.toInt());
                  }),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('إلغاء'),
                ),
                ElevatedButton(
                  onPressed: () {
                    controller.workDuration.value = work;
                    controller.shortBreakDuration.value = shortB;
                    controller.longBreakDuration.value = longB;
                    controller.resetTimer();
                    Navigator.pop(context);
                  },
                  child: const Text('حفظ'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildSliderTile(
    String title,
    int value,
    double min,
    double max,
    ValueChanged<double> onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: const TextStyle(color: Colors.white70, fontSize: 13)),
            Text('$value دقيقة', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ],
        ),
        Slider(
          value: value.toDouble(),
          min: min,
          max: max,
          divisions: (max - min).toInt(),
          onChanged: onChanged,
        ),
      ],
    );
  }
}
