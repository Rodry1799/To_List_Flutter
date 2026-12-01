import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:get/get.dart';
import 'package:to_list/controllers/color_controller.dart';
import 'package:to_list/controllers/notification_controller.dart';
import 'package:to_list/controllers/task_controller.dart';
import 'package:to_list/models/task_model.dart';

class EnhancedCreateTaskScreen extends StatefulWidget {
  const EnhancedCreateTaskScreen({super.key});

  @override
  State<EnhancedCreateTaskScreen> createState() =>
      _EnhancedCreateTaskScreenState();
}

class _EnhancedCreateTaskScreenState extends State<EnhancedCreateTaskScreen>
    with TickerProviderStateMixin {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  // Animation controllers
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late AnimationController _bounceController;

  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _bounceAnimation;

  // Predefined icons with categories
  final Map<String, Map<String, IconData>> _taskIconsCategories = {
    'العمل': {
      'برمجة': Icons.code,
      'عمل': Icons.work,
      'اجتماع': Icons.videocam,
      'بريد': Icons.email,
      'مكتب': Icons.business,
      'مشروع': Icons.assignment,
    },
    'الحياة': {
      'رياضة': Icons.sports_soccer,
      'كتاب': Icons.book,
      'نوم': Icons.nightlight_round,
      'فن': Icons.palette,
      'موسيقى': Icons.music_note,
      'تسوق': Icons.shopping_cart,
      'طبخ': Icons.restaurant,
      'سفر': Icons.flight,
    },
    'الصحة': {
      'لياقة': Icons.fitness_center,
      'طبي': Icons.local_hospital,
      'تأمل': Icons.self_improvement,
      'جري': Icons.directions_run,
      'يوجا': Icons.spa,
      'نظام غذائي': Icons.restaurant_menu,
    },
    'التعليم': {
      'دراسة': Icons.school,
      'امتحان': Icons.quiz,
      'بحث': Icons.search,
      'مكتبة': Icons.local_library,
      'دورة': Icons.cast_for_education,
      'واجب': Icons.assignment_turned_in,
    },
  };

  IconData? _selectedIcon;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;

  @override
  void initState() {
    super.initState();
    _selectedIcon = _taskIconsCategories['العمل']!.values.first;
    _initializeAnimations();
    _startAnimations();
  }

  void _initializeAnimations() {
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _bounceController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOut));
    _bounceAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.elasticOut),
    );
  }

  void _startAnimations() {
    _fadeController.forward();
    _slideController.forward();
    _bounceController.forward();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _fadeController.dispose();
    _slideController.dispose();
    _bounceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorController = Get.find<ColorController>();
    return Obx(() {
      return Scaffold(
        backgroundColor: const Color(0xFF000000),
        body: Form(
          key: _formKey,
          child: CustomScrollView(
            slivers: [
              // Modern App Bar
              SliverAppBar(
                expandedHeight: 120,
                floating: false,
                pinned: true,
                backgroundColor: Colors.transparent,
                elevation: 0,
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: colorController.selectedGradient,
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: const SafeArea(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              'إنشاء مهمة جديدة',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'أضف مهمة جديدة لتنظيم يومك',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Content
              SliverToBoxAdapter(
                child: SlideTransition(
                  position: _slideAnimation,
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          // Icon Selector with animation
                          _buildSectionTitle('أيقونة المهمة'),
                          const SizedBox(height: 12),
                          ScaleTransition(
                            scale: _bounceAnimation,
                            child: GestureDetector(
                              onTap: _showIconPicker,
                              child: Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: colorController.selectedGradient,
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color: colorController.selectedGradient[0]
                                          .withValues(alpha: 0.3),
                                      blurRadius: 20,
                                      offset: const Offset(0, 10),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      _selectedIcon!,
                                      size: 40,
                                      color: Colors.white,
                                    ),
                                    const SizedBox(width: 16),
                                    const Text(
                                      'اضغط للتغيير',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 32),

                          // Task Name
                          _buildAnimatedTextField(
                            label: 'اسم المهمة',
                            controller: _titleController,
                            hint: 'أدخل اسم المهمة...',
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'يرجى إدخال اسم المهمة';
                              }
                              return null;
                            },
                          ),

                          const SizedBox(height: 24),

                          // Task Description
                          _buildAnimatedTextField(
                            label: 'وصف المهمة',
                            controller: _descriptionController,
                            hint: 'أدخل وصف المهمة...',
                            maxLines: 3,
                          ),

                          const SizedBox(height: 24),

                          // Date and Time Pickers
                          Row(
                            children: [
                              Expanded(
                                child: _buildDateTimePicker(
                                  label: 'التاريخ',
                                  value: _selectedDate != null
                                      ? DateFormat(
                                          'yyyy/MM/dd',
                                          'ar',
                                        ).format(_selectedDate!)
                                      : 'اختر التاريخ',
                                  icon: Icons.calendar_today_rounded,
                                  onTap: _selectDate,
                                  gradient: colorController.selectedGradient,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: _buildDateTimePicker(
                                  label: 'الوقت',
                                  value:
                                      _selectedTime?.format(context) ??
                                      'اختر الوقت',
                                  icon: Icons.access_time_rounded,
                                  onTap: _selectTime,
                                  gradient: colorController.selectedGradient,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 40),

                          // Create Button
                          _buildCreateButton(colorController),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
    );
  }

  Widget _buildAnimatedTextField({
    required String label,
    required TextEditingController controller,
    required String hint,
    String? Function(String?)? validator,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          validator: validator,
          maxLines: maxLines,
          style: const TextStyle(color: Colors.white, fontSize: 16),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey[400]),
            filled: true,
            fillColor: const Color(0xFF2A2A2A),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: Colors.grey[600]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: Theme.of(context).primaryColor),
            ),
            contentPadding: const EdgeInsets.all(16),
          ),
        ),
      ],
    );
  }

  Widget _buildDateTimePicker({
    required String label,
    required String value,
    required IconData icon,
    required VoidCallback onTap,
    required List<Color> gradient,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: gradient),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: gradient[0].withValues(alpha: 0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Icon(icon, color: Colors.white, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    value,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCreateButton(ColorController colorController) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: _createTask,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: colorController.selectedGradient),
            borderRadius: const BorderRadius.all(Radius.circular(20)),
          ),
          child: Container(
            alignment: Alignment.center,
            child: const Text(
              'إنشاء المهمة',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _createTask() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedTime == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('يرجى اختيار وقت للمهمة'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }

      try {
        final colorController = Get.find<ColorController>();
        final task = Task(
          title: _titleController.text,
          description: _descriptionController.text,
          icon: _selectedIcon!,
          iconColor: colorController.primaryColor.value,
          time: _selectedTime!.format(context),
          isCompleted: false,
        );

        // حفظ المهمة في TaskController
        final taskController = Get.find<TaskController>();
        await taskController.createTask(task);

        // جدولة تذكير بالمهمة إذا كان الموعد في المستقبل
        try {
          final now = DateTime.now();
          final scheduledDate = DateTime(
            now.year,
            now.month,
            now.day,
            _selectedTime!.hour,
            _selectedTime!.minute,
          );
          if (scheduledDate.isAfter(now)) {
            final notifController = Get.find<NotificationController>();
            await notifController.scheduleTaskReminder(
              id: task.id.hashCode,
              title: 'تذكير بموعد المهمة: ${task.title}',
              message: task.description.isNotEmpty
                  ? task.description
                  : 'حان موعد إنجاز المهمة الآن!',
              scheduledDate: scheduledDate,
            );
          }
        } catch (e) {
          debugPrint('خطأ في جدولة التذكير: $e');
        }

        // إظهار رسالة نجاح
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.white),
                  const SizedBox(width: 8),
                  const Text('تم إنشاء المهمة بنجاح!'),
                ],
              ),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              margin: const EdgeInsets.all(16),
              duration: const Duration(seconds: 2),
            ),
          );

          Navigator.pop(context, task);
        }
      } catch (e) {
        // إظهار رسالة خطأ
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.error, color: Colors.white),
                  const SizedBox(width: 8),
                  Expanded(child: Text('فشل في إنشاء المهمة: $e')),
                ],
              ),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              margin: const EdgeInsets.all(16),
              duration: const Duration(seconds: 3),
            ),
          );
        }
      }
    }
  }

  void _showIconPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.7,
          decoration: const BoxDecoration(
            color: Color(0xFF1A1A1A),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 12),
                height: 4,
                width: 40,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'اختر أيقونة',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: DefaultTabController(
                  length: _taskIconsCategories.length,
                  child: Column(
                    children: [
                      TabBar(
                        isScrollable: true,
                        tabs: _taskIconsCategories.keys
                            .map((category) => Tab(text: category))
                            .toList(),
                      ),
                      Expanded(
                        child: TabBarView(
                          children: _taskIconsCategories.entries.map((entry) {
                            return GridView.builder(
                              padding: const EdgeInsets.all(20),
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 4,
                                    childAspectRatio: 1,
                                    crossAxisSpacing: 16,
                                    mainAxisSpacing: 16,
                                  ),
                              itemCount: entry.value.length,
                              itemBuilder: (context, index) {
                                final iconEntry = entry.value.entries.elementAt(
                                  index,
                                );
                                final isSelected =
                                    _selectedIcon == iconEntry.value;

                                return GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _selectedIcon = iconEntry.value;
                                    });
                                    Navigator.pop(context);
                                  },
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? Colors.blue[50]
                                          : Colors.grey[100],
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: isSelected
                                            ? Colors.blue
                                            : Colors.transparent,
                                        width: 2,
                                      ),
                                    ),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          iconEntry.value,
                                          size: 32,
                                          color: isSelected
                                              ? Colors.blue
                                              : Colors.grey[600],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          iconEntry.key,
                                          style: TextStyle(
                                            fontSize: 10,
                                            color: isSelected
                                                ? Colors.blue
                                                : Colors.grey[600],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
    );
    if (picked != null && picked != _selectedTime) {
      setState(() => _selectedTime = picked);
    }
  }
}
