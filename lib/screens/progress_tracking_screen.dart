import 'package:flutter/material.dart';
import 'package:to_list/models/task_model.dart';

class ProgressTrackingScreen extends StatefulWidget {
  const ProgressTrackingScreen({super.key});

  @override
  State<ProgressTrackingScreen> createState() => _ProgressTrackingScreenState();
}

class _ProgressTrackingScreenState extends State<ProgressTrackingScreen>
    with TickerProviderStateMixin {
  // Animation Controllers
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late AnimationController _chartController;
  late AnimationController _progressController;

  // Animations
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _chartAnimation;
  late Animation<double> _progressAnimation;

  // Data Models
  List<TaskData> tasks = [
    TaskData('تطوير الواجهة', 85, Colors.blue, 'يوليو 2025'),
    TaskData('تصميم قاعدة البيانات', 92, Colors.green, 'يوليو 2025'),
    TaskData('اختبار النظام', 67, Colors.orange, 'أغسطس 2025'),
    TaskData('توثيق المشروع', 45, Colors.purple, 'أغسطس 2025'),
    TaskData('النشر والتطوير', 30, Colors.red, 'سبتمبر 2025'),
  ];

  List<ChartData> weeklyProgress = [
    ChartData('الأسبوع 1', 20),
    ChartData('الأسبوع 2', 35),
    ChartData('الأسبوع 3', 55),
    ChartData('الأسبوع 4', 72),
    ChartData('الأسبوع 5', 85),
  ];

  // Current view state
  String selectedTimeframe = 'هذا الشهر';
  bool showDetailedView = false;
  int editingTaskIndex = -1;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
  }

  void _setupAnimations() {
    _fadeController = AnimationController(
      duration: Duration(milliseconds: 1000),
      vsync: this,
    );

    _slideController = AnimationController(
      duration: Duration(milliseconds: 800),
      vsync: this,
    );

    _chartController = AnimationController(
      duration: Duration(milliseconds: 1200),
      vsync: this,
    );

    _progressController = AnimationController(
      duration: Duration(milliseconds: 1500),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );

    _slideAnimation = Tween<Offset>(begin: Offset(0, 0.5), end: Offset.zero)
        .animate(
          CurvedAnimation(parent: _slideController, curve: Curves.easeOutBack),
        );

    _chartAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _chartController, curve: Curves.elasticOut),
    );

    _progressAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _progressController,
        curve: Curves.easeInOutCubic,
      ),
    );

    // Start animations
    _fadeController.forward();
    _slideController.forward();

    Future.delayed(Duration(milliseconds: 300), () {
      if (mounted) {
        _chartController.forward();
      }
    });

    Future.delayed(Duration(milliseconds: 600), () {
      if (mounted) {
        _progressController.forward();
      }
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _chartController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF667EEA), Color(0xFF764BA2), Color(0xFF667EEA)],
          ),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: CustomScrollView(
                slivers: [
                  // App Bar
                  SliverAppBar(
                    expandedHeight: 120,
                    floating: true,
                    backgroundColor: Colors.transparent,
                    elevation: 0,
                    flexibleSpace: FlexibleSpaceBar(
                      title: Text(
                        'تتبع التقدم',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 24,
                        ),
                      ),
                      centerTitle: true,
                    ),
                    actions: [
                      IconButton(
                        icon: Icon(Icons.settings, color: Colors.white),
                        onPressed: () => _showSettingsDialog(),
                      ),
                    ],
                  ),

                  // Content
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildOverallProgress(),
                          SizedBox(height: 20),
                          _buildTimeframeSelector(),
                          SizedBox(height: 20),
                          _buildChartSection(),
                          SizedBox(height: 20),
                          _buildTasksList(),
                          SizedBox(height: 20),
                          _buildStatisticsCards(),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          // الانتقال إلى شاشة إنشاء مهمة وانتظار النتيجة
          final newTask = await Navigator.pushNamed(
            context,
            '/create_task', // تأكد من أن هذا المسار معرف في تطبيقك
          );

          // إذا تم إرجاع مهمة جديدة، قم بتحويلها وإضافتها إلى القائمة
          if (newTask != null && newTask is Task) {
            setState(() {
              tasks.add(
                TaskData(
                  newTask.title,
                  0.0, // New task starts with 0 progress
                  newTask.iconColor,
                  newTask.time, // Using time as a deadline for now
                ),
              );
            });
          }
        },
        backgroundColor: Color(0xFF667EEA),
        icon: Icon(Icons.add, color: Colors.white),
        label: Text('إضافة مهمة', style: TextStyle(color: Colors.white)),
      ),
    );
  }

  Widget _buildOverallProgress() {
    double overallProgress =
        tasks.fold(0.0, (sum, task) => sum + task.progress) / tasks.length;

    return AnimatedBuilder(
      animation: _progressAnimation,
      builder: (context, child) {
        return Container(
          padding: EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 20,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            children: [
              Text(
                'التقدم الإجمالي',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              SizedBox(height: 20),
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 120,
                    height: 120,
                    child: CircularProgressIndicator(
                      value: _progressAnimation.value * (overallProgress / 100),
                      strokeWidth: 8,
                      backgroundColor: Colors.grey[200],
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Color(0xFF667EEA),
                      ),
                    ),
                  ),
                  Text(
                    '${(overallProgress * _progressAnimation.value).toInt()}%',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF667EEA),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildProgressStat(
                    'المهام المكتملة',
                    '${tasks.where((t) => t.progress >= 100).length}',
                  ),
                  _buildProgressStat(
                    'المهام الجارية',
                    '${tasks.where((t) => t.progress < 100 && t.progress > 0).length}',
                  ),
                  _buildProgressStat(
                    'المهام المعلقة',
                    '${tasks.where((t) => t.progress == 0).length}',
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildProgressStat(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF667EEA),
          ),
        ),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
      ],
    );
  }

  Widget _buildTimeframeSelector() {
    List<String> timeframes = ['هذا الأسبوع', 'هذا الشهر', 'هذا العام'];

    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: timeframes.length,
        itemBuilder: (context, index) {
          bool isSelected = selectedTimeframe == timeframes[index];
          return AnimatedContainer(
            duration: Duration(milliseconds: 300),
            margin: EdgeInsets.only(right: 12),
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: isSelected
                  ? Colors.white
                  : Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(25),
              border: Border.all(
                color: isSelected ? Color(0xFF667EEA) : Colors.transparent,
                width: 2,
              ),
            ),
            child: GestureDetector(
              onTap: () =>
                  setState(() => selectedTimeframe = timeframes[index]),
              child: Text(
                timeframes[index],
                style: TextStyle(
                  color: isSelected ? Color(0xFF667EEA) : Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildChartSection() {
    return AnimatedBuilder(
      animation: _chartAnimation,
      builder: (context, child) {
        return Container(
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 15,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'التقدم الأسبوعي',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.more_vert, color: Colors.grey[600]),
                    onPressed: () => _showChartOptions(),
                  ),
                ],
              ),
              SizedBox(height: 20),
              SizedBox(
                height: 200,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: weeklyProgress.asMap().entries.map((entry) {
                    ChartData data = entry.value;
                    double animatedHeight =
                        _chartAnimation.value * (data.value / 100) * 160;

                    return Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        AnimatedContainer(
                          duration: Duration(milliseconds: 300),
                          width: 30,
                          height: animatedHeight,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                              colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                            ),
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        SizedBox(height: 10),
                        Text(
                          data.label,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTasksList() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 15,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'المهام',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                Switch(
                  value: showDetailedView,
                  onChanged: (value) =>
                      setState(() => showDetailedView = value),
                  activeColor: Color(0xFF667EEA),
                ),
              ],
            ),
          ),
          ...tasks.asMap().entries.map((entry) {
            int index = entry.key;
            TaskData task = entry.value;
            return _buildTaskItem(task, index);
          }),
        ],
      ),
    );
  }

  Widget _buildTaskItem(TaskData task, int index) {
    bool isEditing = editingTaskIndex == index;

    return AnimatedContainer(
      duration: Duration(milliseconds: 300),
      margin: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isEditing
            ? Color(0xFF667EEA).withValues(alpha: 0.1)
            : Colors.grey[50],
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: isEditing ? Color(0xFF667EEA) : Colors.transparent,
          width: 2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  task.name,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ),
              Row(
                children: [
                  Text(
                    '${task.progress.toInt()}%',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: task.color,
                    ),
                  ),
                  SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => _editTask(index),
                    child: Icon(
                      isEditing ? Icons.check : Icons.edit,
                      size: 20,
                      color: isEditing ? Colors.green : Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 12),

          if (isEditing) ...[
            Slider(
              value: task.progress,
              min: 0,
              max: 100,
              divisions: 20,
              activeColor: task.color,
              onChanged: (value) {
                setState(() {
                  tasks[index].progress = value;
                });
              },
            ),
          ] else ...[
            LinearProgressIndicator(
              value: task.progress / 100,
              backgroundColor: Colors.grey[200],
              valueColor: AlwaysStoppedAnimation<Color>(task.color),
            ),
          ],

          if (showDetailedView) ...[
            SizedBox(height: 8),
            Text(
              'موعد التسليم: ${task.deadline}',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatisticsCards() {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'الإنتاجية',
            '87%',
            Icons.trending_up,
            Color(0xFF10B981),
          ),
        ),
        SizedBox(width: 16),
        Expanded(
          child: _buildStatCard(
            'الوقت المتبقي',
            '12 يوم',
            Icons.access_time,
            Color(0xFFF59E0B),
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
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          SizedBox(height: 4),
          Text(title, style: TextStyle(fontSize: 14, color: Colors.grey[600])),
        ],
      ),
    );
  }

  void _editTask(int index) {
    setState(() {
      if (editingTaskIndex == index) {
        editingTaskIndex = -1; // إنهاء التحرير
      } else {
        editingTaskIndex = index; // بدء التحرير
      }
    });
  }

  void _showSettingsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('إعدادات التتبع'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text('تصدير البيانات'),
              leading: Icon(Icons.download),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('ميزة التصدير قيد التطوير')),
                );
              },
            ),
            ListTile(
              title: Text('إعادة تعيين البيانات'),
              leading: Icon(Icons.refresh),
              onTap: () {
                Navigator.pop(context);
                _resetData();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showChartOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text('عرض تفصيلي'),
              leading: Icon(Icons.bar_chart),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('العرض التفصيلي قيد التطوير')),
                );
              },
            ),
            ListTile(
              title: Text('تصدير الرسم البياني'),
              leading: Icon(Icons.image),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('ميزة التصدير قيد التطوير')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _resetData() {
    setState(() {
      for (var task in tasks) {
        task.progress = 0;
      }
      editingTaskIndex = -1;
    });
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('تم إعادة تعيين البيانات')));
  }
}

// Data Models
class TaskData {
  final String name;
  double progress;
  final Color color;
  final String deadline;

  TaskData(this.name, this.progress, this.color, this.deadline);
}

class ChartData {
  final String label;
  final double value;

  ChartData(this.label, this.value);
}
