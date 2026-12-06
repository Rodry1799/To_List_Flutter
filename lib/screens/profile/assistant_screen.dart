import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/task_controller.dart';
import '../../models/task_model.dart';
import '../../services/gemini_service.dart';
import '../../utils/app_colors.dart';

class AssistantScreen extends StatefulWidget {
  const AssistantScreen({super.key});

  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen>
    with TickerProviderStateMixin {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<Map<String, dynamic>> _messages = [];
  bool _isTyping = false;

  final List<String> _quickPrompts = const [
    'رتّب لي مهامي الحالية حسب الأولوية',
    'اقترح خطة لإنجاز مهام اليوم',
    'كيف أستخدم مؤقت بومودورو؟',
    'قسّم لي مهمة كبيرة إلى خطوات',
  ];

  @override
  void initState() {
    super.initState();
    _addAssistantMessage(
      'أهلاً بك! أنا مساعدك الذكي المدعوم بـ Gemini 🤖\nيمكنني مساعدتك في تنظيم يومك، ترتيب أولويات مهامك، وتقسيم الأهداف الكبيرة إلى خطوات عملية.',
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _addAssistantMessage(String text, {bool isError = false}) {
    setState(() {
      _messages.add({
        'text': text,
        'isMe': false,
        'isError': isError,
        'time': DateTime.now(),
      });
    });
    _scrollToBottom();
  }

  void _addUserMessage(String text) {
    setState(() {
      _messages.add({
        'text': text,
        'isMe': true,
        'isError': false,
        'time': DateTime.now(),
      });
    });
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  List<GeminiChatTurn> _buildHistoryForGemini() {
    // استبعاد الرسالة الترحيبية الأولى ورسائل الخطأ من السجل المرسل
    return _messages
        .skip(1)
        .where((m) => m['isError'] != true)
        .map(
          (m) => GeminiChatTurn(
            role: m['isMe'] == true ? 'user' : 'model',
            text: m['text'] as String,
          ),
        )
        .toList();
  }

  List<Task> _getCurrentUserTasks() {
    if (Get.isRegistered<TaskController>()) {
      return Get.find<TaskController>().tasks.toList();
    }
    return const [];
  }

  Future<void> _handleSendMessage([String? presetText]) async {
    if (_isTyping) return;
    final text = (presetText ?? _messageController.text).trim();
    if (text.isEmpty) return;

    final historyBeforePrompt = _buildHistoryForGemini();
    _messageController.clear();
    _addUserMessage(text);

    setState(() => _isTyping = true);

    try {
      final reply = await GeminiService.instance.generateReply(
        prompt: text,
        history: historyBeforePrompt,
        userTasks: _getCurrentUserTasks(),
      );
      if (!mounted) return;
      _addAssistantMessage(reply);
    } on GeminiException catch (e) {
      if (!mounted) return;
      _addAssistantMessage(e.message, isError: true);
    } catch (_) {
      if (!mounted) return;
      _addAssistantMessage(
        'تعذر الحصول على رد في الوقت الحالي. يرجى المحاولة مجدداً.',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() => _isTyping = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Expanded(child: _buildMessagesList()),
          if (_messages.length <= 1 && !_isTyping) _buildQuickPromptsBar(),
          if (_isTyping) _buildTypingIndicator(),
          _buildInputArea(),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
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
      title: const Column(
        children: [
          Text(
            'المساعد الذكي',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            'مدعوم بـ Gemini AI',
            style: TextStyle(
              color: AppColors.primary,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickPromptsBar() {
    return Container(
      height: 46,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _quickPrompts.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final prompt = _quickPrompts[index];
          return ActionChip(
            label: Text(
              prompt,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 12,
              ),
            ),
            backgroundColor: AppColors.card,
            side: BorderSide(color: AppColors.border.withValues(alpha: 0.7)),
            onPressed: () => _handleSendMessage(prompt),
          );
        },
      ),
    );
  }

  Widget _buildMessagesList() {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(20),
      itemCount: _messages.length,
      itemBuilder: (context, index) {
        final msg = _messages[index];
        return _buildMessageBubble(
          msg['text'] as String,
          msg['isMe'] as bool,
          isError: msg['isError'] == true,
        );
      },
    );
  }

  Widget _buildMessageBubble(
    String text,
    bool isMe, {
    bool isError = false,
  }) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.8,
        ),
        decoration: BoxDecoration(
          color: isError
              ? AppColors.error.withValues(alpha: 0.14)
              : (isMe ? AppColors.primary : AppColors.card),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isMe ? 18 : 4),
            bottomRight: Radius.circular(isMe ? 4 : 18),
          ),
          border: isError
              ? Border.all(color: AppColors.error.withValues(alpha: 0.45))
              : (!isMe
                    ? Border.all(
                        color: AppColors.border.withValues(alpha: 0.5),
                      )
                    : null),
        ),
        child: SelectableText(
          text,
          style: TextStyle(
            color: isError
                ? AppColors.error
                : (isMe ? Colors.white : AppColors.textPrimary),
            fontSize: 14,
            height: 1.5,
          ),
        ),
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(15),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDot(0),
              const SizedBox(width: 4),
              _buildDot(1),
              const SizedBox(width: 4),
              _buildDot(2),
              const SizedBox(width: 8),
              const Text(
                'جاري التفكير...',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDot(int index) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.3, end: 1.0),
      duration: Duration(milliseconds: 350 + (index * 120)),
      builder: (context, value, child) {
        return Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: value),
            shape: BoxShape.circle,
          ),
        );
      },
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(
          top: BorderSide(color: AppColors.border.withValues(alpha: 0.5)),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: AppColors.border.withValues(alpha: 0.7),
                  ),
                ),
                child: TextField(
                  controller: _messageController,
                  enabled: !_isTyping,
                  style: const TextStyle(color: AppColors.textPrimary),
                  cursorColor: AppColors.primary,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _handleSendMessage(),
                  decoration: const InputDecoration(
                    hintText: 'اسأل المساعد الذكي عن مهامك...',
                    hintStyle: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            GestureDetector(
              onTap: _isTyping ? null : () => _handleSendMessage(),
              child: Opacity(
                opacity: _isTyping ? 0.5 : 1.0,
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: AppColors.primaryGradient,
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.4),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.send_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
