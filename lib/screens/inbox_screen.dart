import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:to_list/controllers/chat_controller.dart';
import 'package:to_list/controllers/task_controller.dart';
import 'package:to_list/models/chat_model.dart';
import 'package:to_list/models/task_model.dart';
import 'package:to_list/screens/chat/chat_screen.dart';
import 'package:to_list/screens/chat/create_chat_screen.dart';
import 'package:to_list/screens/tasks/enhanced_create_task.dart';
import 'package:to_list/screens/tasks/task_details_screen.dart';
import 'package:to_list/utils/app_colors.dart';

class InboxScreen extends StatefulWidget {
  const InboxScreen({super.key});

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> {
  final ChatController _chatController = Get.put(ChatController());
  final TaskController _taskController = Get.find<TaskController>();
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _chatController.loadChats();
    _taskController.loadTasks();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
          'البريد الوارد',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 19,
          ),
        ),
      ),
      body: Obx(() {
        final chats = _chatController.chats.where((c) {
          if (_query.isEmpty) return true;
          return c.name.toLowerCase().contains(_query.toLowerCase()) ||
              (c.lastMessage?.toLowerCase().contains(_query.toLowerCase()) ??
                  false);
        }).toList();

        final pendingTasks = _taskController.pendingTasks.where((t) {
          if (_query.isEmpty) return true;
          return t.title.toLowerCase().contains(_query.toLowerCase()) ||
              t.description.toLowerCase().contains(_query.toLowerCase());
        }).toList();

        return RefreshIndicator(
          onRefresh: () async {
            await _chatController.loadChats();
            await _taskController.loadTasks();
          },
          color: AppColors.primary,
          backgroundColor: AppColors.surface,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(chats.length, pendingTasks.length),
                const SizedBox(height: 18),
                _buildSearchBar(),
                const SizedBox(height: 18),
                _buildQuickActions(),
                const SizedBox(height: 24),
                _buildSectionHeader(
                  'المحادثات الواردة (${chats.length})',
                  Icons.chat_bubble_rounded,
                  AppColors.primary,
                ),
                const SizedBox(height: 12),
                if (chats.isEmpty)
                  _buildEmptySection(
                    icon: Icons.mark_chat_read_outlined,
                    text: 'لا توجد محادثات مطابقة حالياً',
                  )
                else
                  ...chats.map(_buildChatTile),
                const SizedBox(height: 24),
                _buildSectionHeader(
                  'مهام قيد الانتظار (${pendingTasks.length})',
                  Icons.inbox_rounded,
                  AppColors.secondary,
                ),
                const SizedBox(height: 12),
                if (pendingTasks.isEmpty)
                  _buildEmptySection(
                    icon: Icons.task_alt_rounded,
                    text: 'لا توجد مهام معلقة في صندوق الوارد 🎉',
                  )
                else
                  ...pendingTasks.map(_buildTaskTile),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildHeader(int chatCount, int pendingCount) {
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
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'صندوق الوارد والنشاط',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$chatCount محادثة نشطة  •  $pendingCount مهمة بانتظار التنفيذ',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.inbox_rounded,
              color: Colors.white,
              size: 26,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.6)),
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (val) => setState(() => _query = val.trim()),
        style: const TextStyle(color: AppColors.textPrimary),
        cursorColor: AppColors.primary,
        decoration: InputDecoration(
          hintText: 'ابحث في المحادثات أو المهام المعلقة...',
          hintStyle: const TextStyle(color: AppColors.textSecondary),
          prefixIcon: const Icon(Icons.search_rounded, color: AppColors.primary),
          suffixIcon: _query.isNotEmpty
              ? IconButton(
                  icon: const Icon(
                    Icons.close_rounded,
                    color: AppColors.textSecondary,
                    size: 18,
                  ),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _query = '');
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(16),
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Row(
      children: [
        Expanded(
          child: _buildActionCard(
            'إنشاء مهمة',
            Icons.add_task_rounded,
            AppColors.success,
            () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const EnhancedCreateTaskScreen(),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildActionCard(
            'محادثة جديدة',
            Icons.add_comment_rounded,
            AppColors.primary,
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const CreateChatScreen()),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionCard(
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 10),
            Text(
              title,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptySection({required IconData icon, required String text}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.6)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 36, color: AppColors.textSecondary),
          const SizedBox(height: 10),
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChatTile(Chat chat) {
    final isGroup = chat.type == ChatType.group;
    final accent = isGroup ? AppColors.secondary : AppColors.primary;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.6)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            isGroup ? Icons.group_rounded : Icons.person_rounded,
            color: accent,
          ),
        ),
        title: Text(
          chat.name,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
        subtitle: Text(
          chat.lastMessage ?? 'اضغط لفتح المحادثة',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),
        trailing: chat.lastMessageTime != null
            ? Text(
                DateFormat('HH:mm').format(chat.lastMessageTime!),
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                ),
              )
            : const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textSecondary,
              ),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => ChatScreen(chat: chat)),
        ),
      ),
    );
  }

  Widget _buildTaskTile(Task task) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.6)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: task.iconColor.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(task.icon, color: task.iconColor, size: 20),
        ),
        title: Text(
          task.title,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
        subtitle: Text(
          '${task.time}  •  التقدم ${task.effectiveProgress.toInt()}%',
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
        ),
        trailing: IconButton(
          icon: const Icon(
            Icons.radio_button_unchecked_rounded,
            color: AppColors.textSecondary,
          ),
          onPressed: () => _taskController.toggleTaskCompletion(task.id),
          tooltip: 'تمييز كمكتملة',
        ),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => TaskDetailsScreen(task: task),
          ),
        ),
      ),
    );
  }
}
