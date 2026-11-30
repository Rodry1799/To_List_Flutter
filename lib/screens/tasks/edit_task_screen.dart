import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:to_list/controllers/task_controller.dart';
import 'package:to_list/models/task_model.dart';

class EditTaskScreen extends StatefulWidget {
  final Task task;

  const EditTaskScreen({super.key, required this.task});

  @override
  State<EditTaskScreen> createState() => _EditTaskScreenState();
}

class _EditTaskScreenState extends State<EditTaskScreen> {
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late IconData? _selectedIcon;
  late TimeOfDay? _selectedTime;
  final TaskController _taskController = Get.find<TaskController>();

  // Predefined icons for the user to choose from
  final Map<String, IconData> _taskIcons = {
    'Code': Icons.code,
    'Sports': Icons.sports_soccer,
    'Book': Icons.book,
    'Sleep': Icons.nightlight_round,
    'Art': Icons.palette,
    'Work': Icons.work,
  };

  // Map to associate icons with colors, similar to the home screen
  final Map<IconData, Color> _iconColors = {
    Icons.code: Colors.blue,
    Icons.sports_soccer: Colors.green,
    Icons.book: Colors.brown,
    Icons.nightlight_round: Colors.purple,
    Icons.palette: Colors.orange,
    Icons.work: Colors.grey,
  };

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.task.title);
    _descriptionController = TextEditingController(
      text: widget.task.description,
    );
    _selectedIcon = widget.task.icon;

    // تحويل النص إلى كائن TimeOfDay
    final timeString = widget.task.time;
    try {
      final timeParts = timeString
          .split(' - ')[0]
          .trim(); // أخذ الوقت الأول فقط
      final format = DateFormat.jm(); // استخدام تنسيق 12 ساعة مع AM/PM
      final time = format.parse(timeParts);
      _selectedTime = TimeOfDay(hour: time.hour, minute: time.minute);
    } catch (e) {
      // في حالة فشل التحويل، استخدم الوقت الحالي
      _selectedTime = TimeOfDay.now();
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  // دالة مساعدة لبناء حقل النص
  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    String? hint,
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
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: Colors.grey[100],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.all(16),
          ),
        ),
      ],
    );
  }

  // دالة لاختيار الوقت
  Future<void> _selectTime() async {
    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
    );

    if (pickedTime != null && pickedTime != _selectedTime) {
      setState(() {
        _selectedTime = pickedTime;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(12),
          ),
          child: IconButton(
            icon: Icon(Icons.arrow_back_ios, color: Colors.grey[600], size: 18),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ),
        title: const Text(
          'تحرير المهمة',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon Selection
            Text(
              'اختر أيقونة',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 80,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: _taskIcons.entries.map((entry) {
                  final isSelected = _selectedIcon == entry.value;
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedIcon = entry.value;
                      });
                    },
                    child: Container(
                      width: 60,
                      margin: const EdgeInsets.only(right: 12),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? _iconColors[entry.value]?.withValues(alpha: 0.2)
                            : Colors.grey[100],
                        borderRadius: BorderRadius.circular(12),
                        border: isSelected
                            ? Border.all(
                                color: _iconColors[entry.value] ?? Colors.grey,
                              )
                            : null,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            entry.value,
                            color: _iconColors[entry.value],
                            size: 24,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            entry.key,
                            style: TextStyle(
                              fontSize: 12,
                              color: isSelected
                                  ? _iconColors[entry.value]
                                  : Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 24),

            // Time Selection
            Text(
              'الوقت',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: _selectTime,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.access_time, color: Colors.grey[600]),
                    const SizedBox(width: 12),
                    Text(
                      _selectedTime != null
                          ? _selectedTime!.format(context)
                          : 'اختر الوقت',
                      style: TextStyle(
                        fontSize: 16,
                        color: _selectedTime != null
                            ? Colors.black87
                            : Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Task Name
            _buildTextField(
              label: 'اسم المهمة',
              controller: _titleController,
              hint: 'مثال: تمرين صباحي',
            ),
            const SizedBox(height: 24),

            // Description
            _buildTextField(
              label: 'الوصف',
              controller: _descriptionController,
              hint: 'أضف تفاصيل أكثر عن المهمة...',
              maxLines: 4,
            ),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(20.0),
        child: SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: () async {
              // 1. Validate input
              if (_titleController.text.isEmpty ||
                  _selectedTime == null ||
                  _selectedIcon == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('يرجى توفير اسم ووقت وأيقونة للمهمة.'),
                  ),
                );
                return;
              }

              // 2. Create updated Task object
              final updatedTask = widget.task.copyWith(
                title: _titleController.text,
                description: _descriptionController.text,
                icon: _selectedIcon!,
                iconColor: _iconColors[_selectedIcon!] ?? Colors.grey,
                time: _selectedTime!.format(context),
                updatedAt: DateTime.now(),
              );

              // 3. Save the updated task
              final scaffoldMessenger = ScaffoldMessenger.of(context);
              final navigator = Navigator.of(context);
              final success = await _taskController.updateTask(updatedTask);

              if (mounted) {
                if (success) {
                  navigator.pop(updatedTask); // Return the updated task
                } else {
                  scaffoldMessenger.showSnackBar(
                    const SnackBar(content: Text('فشل في تحديث المهمة')),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).primaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'حفظ التغييرات',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ),
    );
  }
}
