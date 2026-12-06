import 'package:flutter/material.dart';
import 'package:to_list/screens/tasks/enhanced_create_task.dart';
import 'tasks/task_details_screen.dart';
import 'package:to_list/models/task_model.dart';
import 'package:to_list/controllers/task_controller.dart';
import 'tasks/upcoming_tasks_screen.dart';
import 'profile/profile_screen.dart';
import 'notifications_page.dart';
import 'chat/chat_list_screen.dart';

import 'setting/settings_screen.dart';
import 'profile/support_page.dart';
import 'progress_tracking_screen.dart';
import 'favorites_screen.dart';
import 'inbox_screen.dart';
import 'pomodoro_screen.dart';
import 'profile/assistant_screen.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:to_list/widgets/swipeable_task_item.dart';
import 'package:to_list/widgets/animated_empty_state.dart';
import 'package:to_list/widgets/custom_app_bar.dart';
import 'package:to_list/widgets/custom_bottom_navigation.dart';
import 'package:to_list/controllers/color_controller.dart';
import 'package:to_list/controllers/auth_controller.dart';
import 'package:to_list/screens/auth/login_screen.dart';
import 'package:get/get.dart';
import 'package:to_list/utils/app_colors.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _MainScreenState createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;
  final TaskController _taskController = Get.find<TaskController>();
  final PageController _pageController = PageController(initialPage: 0);

  @override
  void initState() {
    super.initState();
    _taskController.loadTasks();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  // حذف مهمة
  Future<void> _deleteTask(String taskId) async {
    final success = await _taskController.deleteTask(taskId);
    if (success) {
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
    await _taskController.toggleTaskCompletion(taskId);
  }

  // تبديل حالة المفضلة للمهمة
  Future<void> _toggleTaskFavorite(String taskId) async {
    await _taskController.toggleTaskFavorite(taskId);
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
      Obx(
        () => HomeScreenBody(
          tasks: _taskController.tasks.toList(),
          isLoading: _taskController.isLoading.value,
          onDeleteTask: _deleteTask,
          onToggleCompletion: _toggleTaskCompletion,
          onToggleFavorite: _toggleTaskFavorite,
        ),
      ),
      const UpcomingTasksScreen(),
      const ChatListScreen(),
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
      floatingActionButton: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: AppColors.primaryGradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.4),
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
              await _taskController.loadTasks();
            }
          },
          backgroundColor: Colors.transparent,
          elevation: 0,
          heroTag: 'main_fab',
          child: const Icon(Icons.add_rounded, color: Colors.white, size: 32),
        ),
      ),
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
      backgroundColor: AppColors.background,
      child: Column(
        children: [
          _buildEnhancedDrawerHeader(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 20),
              children: [
                _buildDrawerItem(
                  icon: Icons.home_rounded,
                  title: 'الرئيسية',
                  onTap: () {
                    Navigator.pop(context);
                    setState(() => _selectedIndex = 0);
                    _pageController.animateToPage(
                      0,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOutCubic,
                    );
                  },
                  isSelected: _selectedIndex == 0,
                ),
                _buildDrawerItem(
                  icon: Icons.upcoming_rounded,
                  title: 'المهام القادمة',
                  onTap: () {
                    Navigator.pop(context);
                    setState(() => _selectedIndex = 1);
                    _pageController.animateToPage(
                      1,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOutCubic,
                    );
                  },
                  isSelected: _selectedIndex == 1,
                ),
                _buildDrawerItem(
                  icon: Icons.chat_bubble_rounded,
                  title: 'الدردشة',
                  onTap: () {
                    Navigator.pop(context);
                    setState(() => _selectedIndex = 2);
                    _pageController.animateToPage(
                      2,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOutCubic,
                    );
                  },
                  isSelected: _selectedIndex == 2,
                ),
                _buildDrawerItem(
                  icon: Icons.inbox_rounded,
                  title: 'البريد الوارد',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const InboxScreen(),
                      ),
                    );
                  },
                ),
                _buildDrawerItem(
                  icon: Icons.analytics_rounded,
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
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  child: Divider(color: AppColors.surface, thickness: 1),
                ),
                _buildDrawerItem(
                  icon: Icons.smart_toy_rounded,
                  title: 'المساعد الذكي (Gemini)',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AssistantScreen(),
                      ),
                    );
                  },
                ),
                _buildDrawerItem(
                  icon: Icons.timer_rounded,
                  title: 'مؤقت بومودورو للتركيز',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const PomodoroScreen(),
                      ),
                    );
                  },
                ),
                _buildDrawerItem(
                  icon: Icons.star_rounded,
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
                  icon: Icons.settings_rounded,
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
                  icon: Icons.support_agent_rounded,
                  title: 'الدعم',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SupportPage(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),
                _buildDrawerItem(
                  icon: Icons.logout_rounded,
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
        ],
      ),
    );
  }

  Widget _buildEnhancedDrawerHeader() {
    return Container(
      height: 220,
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: AppColors.primaryGradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: SafeArea(
        // Added SafeArea for status bar padding
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.3),
                      width: 1.5,
                    ),
                  ),
                  child: const Icon(
                    Icons.person_rounded,
                    size: 32,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'مرحباً بك',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                      Text(
                        'إدارة مهامك بسهولة',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.8),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.star_rounded, color: Colors.amber[300], size: 18),
                  const SizedBox(width: 8),
                  const Text(
                    'مستخدم مميز',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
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
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: isSelected
            ? AppColors.primary.withValues(alpha: 0.1)
            : Colors.transparent,
        border: isSelected
            ? Border.all(color: AppColors.primary.withValues(alpha: 0.2))
            : null,
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isLogout
                ? AppColors.error.withValues(alpha: 0.1)
                : isSelected
                ? AppColors.primary
                : AppColors.surface,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            color: isLogout
                ? AppColors.error
                : (isSelected ? Colors.white : AppColors.textSecondary),
            size: 20,
          ),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: isLogout ? AppColors.error : AppColors.textPrimary,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            fontSize: 15,
          ),
        ),
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      ),
    );
  }
}

// Extracted the body of the home screen into its own widget for clarity
class HomeScreenBody extends StatefulWidget {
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
  State<HomeScreenBody> createState() => _HomeScreenBodyState();
}

class _HomeScreenBodyState extends State<HomeScreenBody> {
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();
  CalendarFormat _calendarFormat = CalendarFormat.week;
  bool _showCalendar = true;
  bool _filterBySelectedDay = false;

  List<Task> _getTasksForDay(DateTime day) {
    return widget.tasks
        .where((task) => isSameDay(task.createdAt, day))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final displayedTasks = _filterBySelectedDay
        ? _getTasksForDay(_selectedDay)
        : widget.tasks;
    final locale = Get.locale?.languageCode ?? 'ar';

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ملخص التقدم اليومي الحقيقي
          ProgressCard(tasks: widget.tasks),

          const SizedBox(height: 20),

          // شريط التقويم المدمج الأنيق
          _buildIntegratedCalendar(locale),

          const SizedBox(height: 24),

          // ترويسة قائمة المهام
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Text(
                      _filterBySelectedDay
                          ? (isSameDay(_selectedDay, DateTime.now())
                              ? 'مهام اليوم'
                              : 'مهام ${DateFormat('d MMM', locale).format(_selectedDay)}')
                          : 'المهام (${displayedTasks.length})',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (_filterBySelectedDay) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${displayedTasks.length}',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              TextButton(
                onPressed: () {
                  setState(() {
                    _filterBySelectedDay = !_filterBySelectedDay;
                  });
                },
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.textSecondary,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                ),
                child: Text(
                  _filterBySelectedDay ? 'عرض الكل' : 'مهام اليوم فقط',
                  style: const TextStyle(fontSize: 13),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // قائمة المهام
          widget.isLoading
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20.0),
                    child: CircularProgressIndicator(),
                  ),
                )
              : displayedTasks.isEmpty
              ? Obx(() {
                  final colorController = Get.find<ColorController>();
                  return AnimatedEmptyState(
                    icon: _filterBySelectedDay
                        ? Icons.event_available_rounded
                        : Icons.assignment_outlined,
                    title: _filterBySelectedDay
                        ? 'لا توجد مهام لهذا اليوم'
                        : 'لا توجد مهام حالياً',
                    subtitle: _filterBySelectedDay
                        ? 'اختر يوماً آخر من التقويم أو اضغط لعرض كل المهام'
                        : 'ابدأ بإضافة مهمة جديدة لتنظيم يومك\nواجعل حياتك أكثر إنتاجية',
                    iconColor: colorController.primaryColor.value,
                    buttonText: _filterBySelectedDay
                        ? 'عرض جميع المهام'
                        : 'إضافة مهمة جديدة',
                    onButtonPressed: () {
                      if (_filterBySelectedDay) {
                        setState(() => _filterBySelectedDay = false);
                      } else {
                        Navigator.pushNamed(context, '/create_task');
                      }
                    },
                  );
                })
              : Column(
                  children: displayedTasks.map((task) {
                    return SwipeableTaskItem(
                      task: task,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => TaskDetailsScreen(task: task),
                        ),
                      ),
                      onDelete: () => widget.onDeleteTask(task.id),
                      onToggleCompletion: () =>
                          widget.onToggleCompletion(task.id),
                      onToggleFavorite: () => widget.onToggleFavorite(task.id),
                    );
                  }).toList(),
                ),
        ],
      ),
    );
  }

  Widget _buildIntegratedCalendar(String locale) {
    final primaryColor = AppColors.primary;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.7)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: primaryColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.calendar_month_rounded,
                    color: primaryColor,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'التقويم',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        DateFormat('MMMM yyyy', locale).format(_focusedDay),
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                if (_showCalendar)
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _calendarFormat = _calendarFormat == CalendarFormat.week
                            ? CalendarFormat.month
                            : CalendarFormat.week;
                      });
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: primaryColor,
                      minimumSize: Size.zero,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                    ),
                    child: Text(
                      _calendarFormat == CalendarFormat.week ? 'شهري' : 'أسبوعي',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                IconButton(
                  onPressed: () {
                    setState(() {
                      _showCalendar = !_showCalendar;
                    });
                  },
                  icon: Icon(
                    _showCalendar
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: AppColors.textSecondary,
                  ),
                  tooltip: _showCalendar ? 'طي التقويم' : 'إظهار التقويم',
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ),
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 220),
            crossFadeState: _showCalendar
                ? CrossFadeState.showFirst
                : CrossFadeState.showSecond,
            firstChild: Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 10),
              child: TableCalendar<Task>(
                locale: locale,
                firstDay: DateTime(2022, 1, 1),
                lastDay: DateTime(2035, 12, 31),
                focusedDay: _focusedDay,
                calendarFormat: _calendarFormat,
                startingDayOfWeek: StartingDayOfWeek.saturday,
                headerVisible: false,
                selectedDayPredicate: (day) =>
                    _filterBySelectedDay && isSameDay(_selectedDay, day),
                eventLoader: _getTasksForDay,
                onDaySelected: (selectedDay, focusedDay) {
                  setState(() {
                    if (_filterBySelectedDay &&
                        isSameDay(_selectedDay, selectedDay)) {
                      _filterBySelectedDay = false;
                    } else {
                      _selectedDay = selectedDay;
                      _focusedDay = focusedDay;
                      _filterBySelectedDay = true;
                    }
                  });
                },
                onPageChanged: (focusedDay) {
                  setState(() {
                    _focusedDay = focusedDay;
                  });
                },
                calendarStyle: CalendarStyle(
                  defaultTextStyle: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                  ),
                  weekendTextStyle: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                  outsideTextStyle: const TextStyle(
                    color: AppColors.textDisabled,
                    fontSize: 12,
                  ),
                  todayDecoration: BoxDecoration(
                    color: primaryColor.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                    border: Border.all(color: primaryColor, width: 1.5),
                  ),
                  todayTextStyle: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                  selectedDecoration: BoxDecoration(
                    color: primaryColor,
                    shape: BoxShape.circle,
                  ),
                  selectedTextStyle: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                  markerDecoration: const BoxDecoration(
                    color: AppColors.secondary,
                    shape: BoxShape.circle,
                  ),
                  markersMaxCount: 3,
                  markerSize: 5,
                ),
                daysOfWeekStyle: const DaysOfWeekStyle(
                  weekdayStyle: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                  weekendStyle: TextStyle(
                    color: Colors.redAccent,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            secondChild: const SizedBox.shrink(),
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
        ? tasks.fold<double>(0.0, (sum, t) => sum + t.effectiveProgress) /
            totalTasks
        : 0.0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: AppColors.primaryGradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.4),
            blurRadius: 20,
            offset: const Offset(0, 10),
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
                  const Text(
                    "ملخص التقدم اليومي",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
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
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.trending_up,
                  color: Colors.white,
                  size: 28,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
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
                    const SizedBox(height: 8),
                    Text(
                      "${progressPercentage.toInt()}%",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: progressPercentage / 100,
                        backgroundColor: Colors.white.withValues(alpha: 0.2),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Colors.white,
                        ),
                        minHeight: 8,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 20),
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
