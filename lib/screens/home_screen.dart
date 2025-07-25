import 'package:flutter/material.dart';
import 'package:to_list/screens/tasks/enhanced_create_task.dart';
import 'tasks/task_details_screen.dart';
import 'package:to_list/models/task_model.dart';
import 'package:to_list/services/task_service.dart';
import 'tasks/upcoming_tasks_screen.dart';
import 'profile/profile_screen.dart';
import 'notifications_page.dart';
import 'chat_screen.dart';

import 'setting/settings_screen.dart';
import 'profile/support_page.dart';
import 'progress_tracking_screen.dart';
import 'favorites_screen.dart';
import 'package:to_list/widgets/swipeable_task_item.dart';
import 'package:to_list/widgets/animated_empty_state.dart';
import 'package:to_list/widgets/custom_app_bar.dart';
import 'package:to_list/widgets/custom_bottom_navigation.dart';
import 'package:to_list/controllers/color_controller.dart';
import 'package:to_list/controllers/auth_controller.dart';
import 'package:to_list/screens/auth/login_screen.dart';
import 'package:get/get.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _MainScreenState createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;
  List<Task> _tasks = [];
  bool _isLoading = true;
  final TaskService _taskService = TaskService.instance;
  final PageController _pageController = PageController(initialPage: 0);

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  // تحميل المهام من التخزين المحلي
  Future<void> _loadTasks() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final tasks = await _taskService.getAllTasks();
      setState(() {
        _tasks = tasks;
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

  // إضافة مهمة جديدة
  Future<void> _addNewTask(Task task) async {
    final success = await _taskService.createTask(task);
    if (success) {
      await _loadTasks(); // إعادة تحميل المهام
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('تم إضافة المهمة بنجاح')));
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('فشل في إضافة المهمة')));
      }
    }
  }

  // حذف مهمة
  Future<void> _deleteTask(String taskId) async {
    final success = await _taskService.deleteTask(taskId);
    if (success) {
      await _loadTasks();
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('تم حذف المهمة بنجاح')));
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('فشل في حذف المهمة')));
      }
    }
  }

  // تبديل حالة إكمال المهمة
  Future<void> _toggleTaskCompletion(String taskId) async {
    final success = await _taskService.toggleTaskCompletion(taskId);
    if (success) {
      await _loadTasks();
    }
  }

  // تبديل حالة المفضلة للمهمة
  Future<void> _toggleTaskFavorite(String taskId) async {
    final success = await _taskService.toggleTaskFavorite(taskId);
    if (success) {
      await _loadTasks();
    }
  }

  static final List<String> _appBarTitles = <String>[
    'الرئيسية',
    'المهام القادمة',
    'الدردشة',
    'الملف الشخصي',
  ];

  @override
  Widget build(BuildContext context) {
    // تعريف قائمة الصفحات هنا حتى تتمكن HomeScreenBody من استقبال قائمة المهام المحدثة
    final List<Widget> widgetOptions = <Widget>[
      HomeScreenBody(
        tasks: _tasks,
        isLoading: _isLoading,
        onDeleteTask: _deleteTask,
        onToggleCompletion: _toggleTaskCompletion,
        onToggleFavorite: _toggleTaskFavorite,
      ),
      const UpcomingTasksScreen(),
      const ChatScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      appBar: _buildCustomAppBar(),
      drawer: _buildEnhancedDrawer(),
      body: PageView(
        controller: _pageController,
        physics: const BouncingScrollPhysics(), // تحسين الفيزياء
        onPageChanged: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        children: widgetOptions,
      ),
      floatingActionButton: Obx(() {
        final colorController = Get.find<ColorController>();
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: colorController.selectedGradient,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: colorController.primaryColor.value.withValues(
                  alpha: 0.3,
                ),
                blurRadius: 15,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: FloatingActionButton(
            onPressed: () async {
              // 3. الانتقال إلى شاشة الإنشاء وانتظار النتيجة
              final newTask = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const EnhancedCreateTaskScreen(),
                ),
              );

              // 4. إذا تم إرجاع مهمة جديدة، قم بإعادة تحميل المهام
              if (newTask != null && newTask is Task) {
                await _loadTasks(); // إعادة تحميل المهام فقط
              }
            },
            backgroundColor: Colors.transparent,
            elevation: 0,
            child: const Icon(Icons.add, color: Colors.white, size: 28),
          ),
        );
      }),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      bottomNavigationBar: CustomBottomNavigation(
        selectedIndex: _selectedIndex,
        onItemTapped: (index) {
          setState(() {
            _selectedIndex = index;
          });
          // انتقال سلس وسريع بين الصفحات
          _pageController.animateToPage(
            index,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
          );
        },
      ),
    );
  }

  // بناء AppBar مخصص مشابه للصورة
  PreferredSizeWidget _buildCustomAppBar() {
    return CustomAppBar(
      title: _appBarTitles[_selectedIndex],
      showBackButton: false,
      showNotificationButton: true,
      onNotificationTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const NotificationsPage()),
        );
      },
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('تسجيل الخروج'),
          content: const Text('هل أنت متأكد من رغبتك في تسجيل الخروج؟'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('إلغاء'),
            ),
            TextButton(
              onPressed: () async {
                final navigator = Navigator.of(context);
                navigator.pop();
                final authController = Get.find<AuthController>();
                await authController.logout();
                if (mounted) {
                  navigator.pushAndRemoveUntil(
                    MaterialPageRoute(
                      builder: (context) => const LoginScreen(),
                    ),
                    (route) => false,
                  );
                }
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('خروج'),
            ),
          ],
        );
      },
    );
  }

  // دالة لبناء القائمة الجانبية المحسنة
  Widget _buildEnhancedDrawer() {
    return Drawer(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.blue.shade50, Colors.white, Colors.blue.shade100],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            _buildEnhancedDrawerHeader(),
            SizedBox(height: 20),
            _buildDrawerItem(
              icon: Icons.home,
              title: 'الرئيسية',
              onTap: () {
                Navigator.pop(context);
                setState(() => _selectedIndex = 0);
              },
              isSelected: _selectedIndex == 0,
            ),
            _buildDrawerItem(
              icon: Icons.upcoming,
              title: 'المهام القادمة',
              onTap: () {
                Navigator.pop(context);
                setState(() => _selectedIndex = 1);
              },
              isSelected: _selectedIndex == 1,
            ),
            _buildDrawerItem(
              icon: Icons.inbox,
              title: 'البريد الوارد',
              onTap: () {
                Navigator.pop(context);
                setState(() => _selectedIndex = 2);
              },
              isSelected: _selectedIndex == 2,
            ),
            _buildDrawerItem(
              icon: Icons.analytics,
              title: 'تتبع التقدم',
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ProgressTrackingScreen(),
                  ),
                );
              },
            ),
            Divider(color: Colors.grey[300], thickness: 1),
            _buildDrawerItem(
              icon: Icons.star,
              title: 'المفضلة',
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const FavoritesScreen(),
                  ),
                );
              },
            ),
            _buildDrawerItem(
              icon: Icons.settings,
              title: 'الإعدادات',
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SettingsScreen(),
                  ),
                );
              },
            ),
            _buildDrawerItem(
              icon: Icons.support_agent,
              title: 'الدعم',
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const SupportPage()),
                );
              },
            ),
            SizedBox(height: 20),
            _buildDrawerItem(
              icon: Icons.logout,
              title: 'تسجيل الخروج',
              onTap: () {
                Navigator.pop(context);
                _showLogoutDialog();
              },
              isLogout: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEnhancedDrawerHeader() {
    return Container(
      height: 220,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue.shade400, Colors.blue.shade600],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: const Icon(Icons.person, size: 30, color: Colors.white),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'مرحباً بك',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'إدارة مهامك بسهولة',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.star, color: Colors.yellow.shade300, size: 16),
                const SizedBox(width: 8),
                const Text(
                  'مستخدم مميز',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isSelected = false,
    bool isLogout = false,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: isSelected
            ? Colors.white.withValues(alpha: 0.15)
            : Colors.transparent,
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: Colors.blue.withValues(alpha: 0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: isLogout
                ? Colors.red.withValues(alpha: 0.1)
                : isSelected
                ? Colors.white.withValues(alpha: 0.2)
                : Colors.blue.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: isLogout
                ? Colors.red[600]
                : isSelected
                ? Colors.white
                : Colors.blue[700],
            size: 20,
          ),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: isLogout
                ? Colors.red[600]
                : isSelected
                ? Colors.white
                : Colors.grey[800],
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
            fontSize: 15,
          ),
        ),
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}

// Extracted the body of the home screen into its own widget for clarity
class HomeScreenBody extends StatelessWidget {
  // 1. استقبال قائمة المهام من الويدجت الأب
  final List<Task> tasks;
  final bool isLoading;
  final Function(String) onDeleteTask;
  final Function(String) onToggleCompletion;
  final Function(String) onToggleFavorite;

  const HomeScreenBody({
    super.key,
    required this.tasks,
    required this.isLoading,
    required this.onDeleteTask,
    required this.onToggleCompletion,
    required this.onToggleFavorite,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // تضمين بطاقة التقدم من شاشة تتبع التقدم
          ProgressCard(tasks: tasks),

          SizedBox(height: 30),

          // Today's Task Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Today's Task",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ).merge(Theme.of(context).textTheme.titleLarge),
              ),
              Text(
                "See All",
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
              ),
            ],
          ),

          SizedBox(height: 20),

          // Task List
          isLoading
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20.0),
                    child: CircularProgressIndicator(),
                  ),
                )
              : tasks.isEmpty
              ? Obx(() {
                  final colorController = Get.find<ColorController>();
                  return AnimatedEmptyState(
                    icon: Icons.assignment_outlined,
                    title: 'لا توجد مهام حالياً',
                    subtitle:
                        'ابدأ بإضافة مهمة جديدة لتنظيم يومك\nواجعل حياتك أكثر إنتاجية',
                    iconColor: colorController.primaryColor.value,
                    buttonText: 'إضافة مهمة جديدة',
                    onButtonPressed: () {
                      Navigator.pushNamed(context, '/create_task');
                    },
                  );
                })
              : Column(
                  children: tasks.map((task) {
                    return SwipeableTaskItem(
                      task: task,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => TaskDetailsScreen(task: task),
                        ),
                      ),
                      onDelete: () => onDeleteTask(task.id),
                      onToggleCompletion: () => onToggleCompletion(task.id),
                      onToggleFavorite: () => onToggleFavorite(task.id),
                    );
                  }).toList(),
                ),
        ],
      ),
    );
  }
}

// استخراج بطاقة التقدم إلى ويدجت منفصلة
class ProgressCard extends StatelessWidget {
  final List<Task> tasks;

  const ProgressCard({super.key, required this.tasks});

  @override
  Widget build(BuildContext context) {
    int completedTasks = tasks.where((task) => task.isCompleted).length;
    int totalTasks = tasks.length;
    double progressPercentage = totalTasks > 0
        ? (completedTasks / totalTasks) * 100
        : 0;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Color(0xFF667EEA).withValues(alpha: 0.3),
            blurRadius: 20,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "ملخص التقدم اليومي",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    "$totalTasks مهمة",
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(Icons.trending_up, color: Colors.white, size: 28),
              ),
            ],
          ),
          SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "التقدم",
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontSize: 14,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      "${progressPercentage.toInt()}%",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 12),
                    LinearProgressIndicator(
                      value: progressPercentage / 100,
                      backgroundColor: Colors.white.withValues(alpha: 0.3),
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      minHeight: 6,
                    ),
                  ],
                ),
              ),
              SizedBox(width: 20),
              _buildProgressStats(completedTasks, totalTasks - completedTasks),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProgressStats(int completed, int remaining) {
    return Column(
      children: [
        _buildStatItem("مكتملة", completed, Colors.green[300]!),
        SizedBox(height: 12),
        _buildStatItem("متبقية", remaining, Colors.orange[300]!),
      ],
    );
  }

  Widget _buildStatItem(String label, int count, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Text(
            "$count $label",
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class TaskItem extends StatelessWidget {
  // استقبال كائن Task واحد لجعل الكود أنظف
  final Task task;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;
  final VoidCallback? onToggleCompletion;

  const TaskItem({
    super.key,
    required this.task,
    this.onTap,
    this.onDelete,
    this.onToggleCompletion,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(bottom: 15),
        padding: EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ), // تعديل المساحة الداخلية
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: Theme.of(context).brightness == Brightness.light
              ? [
                  BoxShadow(
                    color: Colors.grey.withValues(alpha: 0.1),
                    spreadRadius: 1,
                    blurRadius: 10,
                    offset: Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: task.iconColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(task.icon, color: task.iconColor, size: 20),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      // استخدام theme لتنسيق النص
                      decoration: task.isCompleted
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                      color: task.isCompleted ? Colors.grey[500] : null,
                    ),
                  ),
                  SizedBox(height: 4), // إضافة بعض المساحة حول النص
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
            // if (onToggleCompletion != null) // تم التعليق على هذا الجزء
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
            // زر الحذف
            if (onDelete != null)
              IconButton(
                onPressed: () {
                  // إظهار تأكيد الحذف
                  showDialog(
                    context: context,
                    builder: (BuildContext context) {
                      return AlertDialog(
                        title: const Text('تأكيد الحذف'),
                        content: Text(
                          'هل أنت متأكد من حذف المهمة "${task.title}"؟',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('إلغاء'),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.of(context).pop();
                              onDelete!();
                            },
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.red,
                            ),
                            child: const Text('حذف'),
                          ),
                        ],
                      );
                    },
                  );
                },
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                tooltip: 'حذف المهمة',
              ),
            // سهم للانتقال إلى التفاصيل
            Icon(Icons.arrow_forward_ios, color: Colors.grey[400], size: 16),
          ],
        ),
      ),
    );
  }
}
