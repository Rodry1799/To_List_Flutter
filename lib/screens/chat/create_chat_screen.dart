import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/chat_controller.dart';
import '../../utils/app_colors.dart';

class CreateChatScreen extends StatefulWidget {
  const CreateChatScreen({super.key});

  @override
  State<CreateChatScreen> createState() => _CreateChatScreenState();
}

class _CreateChatScreenState extends State<CreateChatScreen>
    with TickerProviderStateMixin {
  final ChatController chatController = Get.find<ChatController>();
  final TextEditingController userNumberController = TextEditingController();
  final TextEditingController groupNameController = TextEditingController();
  final List<TextEditingController> memberControllers = [
    TextEditingController(),
  ];

  late TabController _tabController;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _initializeAnimations();
  }

  void _initializeAnimations() {
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );

    _fadeController.forward();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _fadeController.dispose();
    userNumberController.dispose();
    groupNameController.dispose();
    for (var controller in memberControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.textPrimary,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'محادثة جديدة',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.textPrimary,
          unselectedLabelColor: AppColors.textSecondary,
          tabs: const [
            Tab(icon: Icon(Icons.person_rounded), text: 'دردشة خاصة'),
            Tab(icon: Icon(Icons.group_rounded), text: 'مجموعة'),
          ],
        ),
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: TabBarView(
          controller: _tabController,
          children: [_buildPrivateChatTab(), _buildGroupChatTab()],
        ),
      ),
    );
  }

  Widget _buildPrivateChatTab() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          _buildSectionTitle('ابدأ دردشة خاصة'),
          const SizedBox(height: 16),
          _buildInfoCard(
            'أدخل رقم المستخدم المكون من 10 أرقام للبدء في محادثة خاصة معه.',
            Icons.info_outline,
            Colors.blue,
          ),
          const SizedBox(height: 24),
          _buildTextField(
            controller: userNumberController,
            label: 'رقم المستخدم',
            hint: 'أدخل رقم المستخدم (10 أرقام)',
            icon: Icons.numbers,
            keyboardType: TextInputType.number,
            maxLength: 10,
          ),
          const SizedBox(height: 32),
          _buildActionButton(
            text: 'بدء المحادثة',
            icon: Icons.chat,
            onPressed: _createPrivateChat,
            isLoading: isLoading,
          ),
        ],
      ),
    );
  }

  Widget _buildGroupChatTab() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          _buildSectionTitle('إنشاء مجموعة جديدة'),
          const SizedBox(height: 16),
          _buildInfoCard(
            'أنشئ مجموعة لتتمكن من التواصل مع عدة أشخاص ومشاركة المهام الجماعية.',
            Icons.group,
            Colors.purple,
          ),
          const SizedBox(height: 24),
          _buildTextField(
            controller: groupNameController,
            label: 'اسم المجموعة',
            hint: 'أدخل اسم المجموعة',
            icon: Icons.group,
          ),
          const SizedBox(height: 20),
          _buildSectionTitle('أعضاء المجموعة'),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.builder(
              itemCount: memberControllers.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildTextField(
                          controller: memberControllers[index],
                          label: 'عضو ${index + 1}',
                          hint: 'رقم المستخدم (10 أرقام)',
                          icon: Icons.person,
                          keyboardType: TextInputType.number,
                          maxLength: 10,
                        ),
                      ),
                      if (memberControllers.length > 1)
                        IconButton(
                          onPressed: () => _removeMember(index),
                          icon: const Icon(
                            Icons.remove_circle,
                            color: Colors.red,
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _addMember,
                  icon: const Icon(Icons.add, color: Colors.white),
                  label: const Text(
                    'إضافة عضو',
                    style: TextStyle(color: Colors.white),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.white),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildActionButton(
                  text: 'إنشاء المجموعة',
                  icon: Icons.group_add,
                  onPressed: _createGroup,
                  isLoading: isLoading,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildInfoCard(String text, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: color, fontSize: 14, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    int? maxLength,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border.withValues(alpha: 0.7)),
          ),
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            maxLength: maxLength,
            style: const TextStyle(color: AppColors.textPrimary),
            cursorColor: AppColors.primary,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(color: AppColors.textSecondary),
              prefixIcon: Icon(icon, color: AppColors.textSecondary),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.all(16),
              counterText: '',
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required String text,
    required IconData icon,
    required VoidCallback onPressed,
    bool isLoading = false,
  }) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: isLoading ? null : onPressed,
        icon: isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Icon(icon, color: Colors.white),
        label: Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }

  void _addMember() {
    setState(() {
      memberControllers.add(TextEditingController());
    });
  }

  void _removeMember(int index) {
    setState(() {
      memberControllers[index].dispose();
      memberControllers.removeAt(index);
    });
  }

  Future<void> _createPrivateChat() async {
    if (userNumberController.text.trim().length != 10) {
      Get.snackbar('خطأ', 'يجب أن يكون رقم المستخدم مكوناً من 10 أرقام');
      return;
    }

    setState(() => isLoading = true);

    final success = await chatController.createPrivateChat(
      userNumberController.text.trim(),
    );

    setState(() => isLoading = false);

    if (success && mounted) {
      Navigator.pop(context);
    }
  }

  Future<void> _createGroup() async {
    if (groupNameController.text.trim().isEmpty) {
      Get.snackbar('خطأ', 'يجب إدخال اسم المجموعة');
      return;
    }

    final memberNumbers = memberControllers
        .map((controller) => controller.text.trim())
        .where((number) => number.isNotEmpty && number.length == 10)
        .toList();

    if (memberNumbers.isEmpty) {
      Get.snackbar('خطأ', 'يجب إضافة عضو واحد على الأقل');
      return;
    }

    setState(() => isLoading = true);

    final success = await chatController.createGroup(
      groupNameController.text.trim(),
      memberNumbers,
    );

    setState(() => isLoading = false);

    if (success && mounted) {
      Navigator.pop(context);
    }
  }
}
