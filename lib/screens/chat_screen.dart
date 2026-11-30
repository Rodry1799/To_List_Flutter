import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:to_list/controllers/color_controller.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> with TickerProviderStateMixin {
  final TextEditingController _messageController = TextEditingController();
  final List<ChatMessage> _messages = [];
  final ScrollController _scrollController = ScrollController();
  bool _isTyping = false;
  bool _showSuggestions = true;
  late AnimationController _typingAnimationController;
  late AnimationController _messageAnimationController;
  late AnimationController _suggestionAnimationController;

  @override
  void initState() {
    super.initState();
    _typingAnimationController = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    )..repeat();

    _messageAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _suggestionAnimationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _addWelcomeMessage();
    _suggestionAnimationController.forward();
  }

  // قائمة الاقتراحات السريعة
  final List<String> _quickSuggestions = [
    'كيف أنشئ مهمة جديدة؟',
    'نصائح لتحسين الإنتاجية',
    'كيف أنظم مهامي؟',
    'إعداد التذكيرات',
    'تتبع التقدم',
    'إدارة الأولويات',
  ];

  void _addWelcomeMessage() {
    _messages.add(
      ChatMessage(
        text:
            'مرحباً! أنا مساعدك الذكي لإدارة المهام. كيف يمكنني مساعدتك اليوم؟ 🤖',
        isUser: false,
        timestamp: DateTime.now(),
        messageType: MessageType.welcome,
        quickReplies: ['إنشاء مهمة جديدة', 'نصائح الإنتاجية', 'مساعدة عامة'],
      ),
    );
  }

  void _handleSuggestionTap(String suggestion) {
    _messageController.text = suggestion;
    _sendMessage();
    setState(() {
      _showSuggestions = false;
    });
  }

  void _sendMessage() {
    if (_messageController.text.trim().isEmpty) return;

    final userMessage = _messageController.text;

    // إخفاء الاقتراحات بعد أول رسالة
    if (_showSuggestions) {
      setState(() {
        _showSuggestions = false;
      });
      _suggestionAnimationController.reverse();
    }

    setState(() {
      _messages.add(
        ChatMessage(
          text: userMessage,
          isUser: true,
          timestamp: DateTime.now(),
          messageType: MessageType.text,
        ),
      );
      _isTyping = true;
    });

    _messageAnimationController.forward().then((_) {
      _messageAnimationController.reset();
    });

    _scrollToBottom();
    _messageController.clear();

    // محاكاة وقت التفكير والكتابة
    final thinkingTime = _calculateThinkingTime(userMessage);
    Future.delayed(Duration(milliseconds: thinkingTime), () {
      if (mounted) {
        setState(() {
          _isTyping = false;
          _messages.add(
            ChatMessage(
              text: _getAIReply(userMessage),
              isUser: false,
              timestamp: DateTime.now(),
              messageType: _getMessageType(userMessage),
              quickReplies: _getQuickReplies(userMessage),
            ),
          );
        });
        _messageAnimationController.forward().then((_) {
          _messageAnimationController.reset();
        });
        _scrollToBottom();
      }
    });
  }

  int _calculateThinkingTime(String message) {
    // حساب وقت التفكير بناءً على طول الرسالة وتعقيدها
    final baseTime = 800;
    final lengthFactor = (message.length / 10).clamp(0, 10).toInt() * 100;
    final complexityFactor = _isComplexQuery(message) ? 500 : 0;
    return baseTime + lengthFactor + complexityFactor;
  }

  bool _isComplexQuery(String message) {
    final complexKeywords = [
      'كيف',
      'لماذا',
      'متى',
      'أين',
      'ماذا',
      'explain',
      'how',
      'why',
      'when',
      'what',
    ];
    return complexKeywords.any(
      (keyword) => message.toLowerCase().contains(keyword),
    );
  }

  MessageType _getMessageType(String message) {
    final lowerMessage = message.toLowerCase();
    if (lowerMessage.contains('مهمة') || lowerMessage.contains('task')) {
      return MessageType.taskHelp;
    } else if (lowerMessage.contains('مساعدة') ||
        lowerMessage.contains('help')) {
      return MessageType.help;
    } else if (lowerMessage.contains('شكر') ||
        lowerMessage.contains('thanks')) {
      return MessageType.thanks;
    } else if (_isComplexQuery(message)) {
      return MessageType.explanation;
    }
    return MessageType.text;
  }

  List<String>? _getQuickReplies(String message) {
    final lowerMessage = message.toLowerCase();

    if (lowerMessage.contains('مهمة') || lowerMessage.contains('task')) {
      return ['كيف أحدد الأولوية؟', 'إضافة تذكير', 'تنظيم المهام'];
    } else if (lowerMessage.contains('إنتاجية') ||
        lowerMessage.contains('productivity')) {
      return ['تقنية البومودورو', 'إدارة الوقت', 'تقليل المشتتات'];
    } else if (lowerMessage.contains('مساعدة') ||
        lowerMessage.contains('help')) {
      return ['إنشاء مهمة', 'حذف مهمة', 'تعديل مهمة'];
    }
    return null;
  }

  String _getAIReply(String message) {
    final lowerMessage = message.toLowerCase();

    if (lowerMessage.contains('مهمة') || lowerMessage.contains('task')) {
      return _getTaskHelp();
    } else if (lowerMessage.contains('مساعدة') ||
        lowerMessage.contains('help')) {
      return _getGeneralHelp();
    } else if (lowerMessage.contains('شكر') ||
        lowerMessage.contains('thanks')) {
      return _getThanksReply();
    } else if (lowerMessage.contains('كيف') &&
        (lowerMessage.contains('إنتاجية') ||
            lowerMessage.contains('productivity'))) {
      return _getProductivityTips();
    } else if (lowerMessage.contains('تذكير') ||
        lowerMessage.contains('reminder')) {
      return _getReminderHelp();
    } else if (lowerMessage.contains('تنظيم') ||
        lowerMessage.contains('organize')) {
      return _getOrganizationTips();
    } else if (_isComplexQuery(message)) {
      return _getDetailedExplanation(message);
    } else {
      return _getContextualReply(message);
    }
  }

  String _getTaskHelp() {
    final responses = [
      'بالطبع! يمكنك إضافة مهمة جديدة بسهولة:\n\n• اضغط على زر ➕ في الصفحة الرئيسية\n• أدخل عنوان المهمة ووصفها\n• حدد الأولوية والموعد النهائي\n• احفظ المهمة وستظهر في قائمتك\n\nهل تريد معرفة كيفية تنظيم مهامك بشكل أفضل؟ 📝',
      'إدارة المهام أصبحت أسهل! يمكنك:\n\n✅ إنشاء مهام جديدة بضغطة واحدة\n🎯 تصنيف المهام حسب الأولوية\n⏰ إضافة تذكيرات\n📊 تتبع التقدم\n\nما نوع المهمة التي تريد إضافتها؟',
    ];
    return responses[DateTime.now().millisecond % responses.length];
  }

  String _getGeneralHelp() {
    return 'أنا هنا لمساعدتك في كل ما يتعلق بإدارة المهام! 🚀\n\nيمكنني مساعدتك في:\n\n📋 إنشاء وتنظيم المهام\n⏰ إعداد التذكيرات\n📈 تحسين الإنتاجية\n🎯 تحديد الأولويات\n📊 تتبع التقدم\n\nما الذي تحتاج مساعدة فيه تحديداً؟';
  }

  String _getThanksReply() {
    final responses = [
      'العفو! سعيد جداً لمساعدتك 😊\nهل هناك شيء آخر يمكنني فعله لك؟',
      'لا شكر على واجب! هذا ما أحب فعله 🤖✨\nأي استفسارات أخرى؟',
      'دائماً في خدمتك! 💪😊\nكيف يمكنني مساعدتك أكثر؟',
    ];
    return responses[DateTime.now().millisecond % responses.length];
  }

  String _getProductivityTips() {
    return 'نصائح رائعة لتحسين الإنتاجية! 🚀\n\n🎯 **تقنية البومودورو**: اعمل 25 دقيقة، استرح 5 دقائق\n\n📋 **قاعدة الـ 2 دقيقة**: إذا كانت المهمة تستغرق أقل من دقيقتين، افعلها فوراً\n\n🔴 **مصفوفة الأولويات**: رتب المهام حسب الأهمية والإلحاح\n\n⏰ **التخطيط المسبق**: خطط ليومك في المساء السابق\n\nأي من هذه النصائح تريد معرفة المزيد عنها؟';
  }

  String _getReminderHelp() {
    return 'التذكيرات الذكية تساعدك على عدم نسيان أي مهمة! ⏰\n\n🔔 **أنواع التذكيرات**:\n• تذكيرات وقتية محددة\n• تذكيرات متكررة يومية/أسبوعية\n• تذكيرات مبنية على الموقع\n\n⚙️ **كيفية إعدادها**:\n• افتح المهمة المطلوبة\n• اضغط على "إضافة تذكير"\n• اختر الوقت والتكرار\n\nهل تريد إعداد تذكير لمهمة معينة؟';
  }

  String _getOrganizationTips() {
    return 'التنظيم الذكي يوفر الوقت والجهد! 📚\n\n🗂️ **استخدم الفئات**:\n• عمل | شخصي | دراسة\n• عاجل | مهم | روتيني\n\n🎨 **الألوان المميزة**:\n• أحمر للمهام العاجلة\n• أزرق للمهام الشخصية\n• أخضر للمهام المكتملة\n\n📊 **المراجعة الدورية**:\n• راجع مهامك يومياً\n• قيّم التقدم أسبوعياً\n\nأي جانب من التنظيم تريد التركيز عليه؟';
  }

  String _getDetailedExplanation(String message) {
    final truncatedMessage = message.length > 50
        ? '${message.substring(0, 50)}...'
        : message;
    return 'سؤال ممتاز! 🤔💭\n\nدعني أفكر في هذا بعناية... \n\nبناءً على استفسارك "$truncatedMessage"، أعتقد أن أفضل طريقة للإجابة هي:\n\n1️⃣ فهم السياق بشكل أعمق\n2️⃣ تقديم حلول عملية\n3️⃣ اقتراح خطوات قابلة للتطبيق\n\nهل يمكنك توضيح أكثر ما تقصده تحديداً؟ هذا سيساعدني في تقديم إجابة أكثر دقة وفائدة لك! 🎯';
  }

  String _getContextualReply(String message) {
    final responses = [
      'فهمت ما تقصده! 💡 هذا موضوع مثير للاهتمام.\nكيف يمكنني مساعدتك فيه بشكل أفضل؟',
      'شكراً لك على مشاركة هذا معي! 😊\nهل تريد نصائح محددة حول هذا الموضوع؟',
      'نقطة جيدة! 🎯 دعني أساعدك في إيجاد أفضل طريقة للتعامل مع هذا.',
      'أقدر ثقتك في مشاركة هذا معي! 🤝\nما رأيك لو ناقشنا هذا أكثر؟',
    ];
    return responses[DateTime.now().millisecond % responses.length];
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: Get.find<ColorController>().selectedGradient,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Get.find<ColorController>().primaryColor.value
                        .withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(Icons.smart_toy, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'المساعد الذكي',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _isTyping ? Colors.orange : Colors.green,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _isTyping ? 'يكتب...' : 'متصل الآن',
                        style: TextStyle(
                          fontSize: 13,
                          color: _isTyping ? Colors.orange : Colors.green,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF1A1A1A),
        elevation: 0,
        shadowColor: Colors.transparent,
        actions: [
          IconButton(
            icon: Icon(Icons.more_vert, color: Colors.grey[600]),
            onPressed: () {
              _showChatOptions();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  reverse: true,
                  itemCount: _messages.length + (_isTyping ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == 0 && _isTyping) {
                      return _buildTypingIndicator();
                    }

                    final messageIndex = _isTyping ? index - 1 : index;
                    final reversedIndex = _messages.length - 1 - messageIndex;
                    return _buildAnimatedMessageBubble(
                      _messages[reversedIndex],
                    );
                  },
                ),
                if (_showSuggestions && _messages.length <= 1)
                  _buildQuickSuggestions(),
              ],
            ),
          ),
          _buildMessageInput(),
        ],
      ),
    );
  }

  Widget _buildTypingIndicator() {
    final colorController = Get.find<ColorController>();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: colorController.selectedGradient,
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: colorController.primaryColor.value.withValues(
                    alpha: 0.3,
                  ),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const Icon(Icons.smart_toy, size: 16, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF2A2A2A),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
                bottomLeft: Radius.circular(4),
                bottomRight: Radius.circular(20),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedBuilder(
                  animation: _typingAnimationController,
                  builder: (context, child) {
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(3, (index) {
                        final delay = index * 0.3;
                        final animationValue =
                            (_typingAnimationController.value + delay) % 1.0;
                        final scale = (animationValue < 0.5)
                            ? 1.0 + (animationValue * 0.5)
                            : 1.5 - (animationValue * 0.5);

                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: Transform.scale(
                            scale: scale,
                            child: Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: colorController.primaryColor.value,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        );
                      }),
                    );
                  },
                ),
                const SizedBox(width: 8),
                Text(
                  'يكتب...',
                  style: TextStyle(
                    color: Colors.grey[300],
                    fontSize: 14,
                    fontStyle: FontStyle.italic,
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

  Widget _buildQuickSuggestions() {
    return Positioned(
      bottom: 20,
      left: 16,
      right: 16,
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero)
            .animate(
              CurvedAnimation(
                parent: _suggestionAnimationController,
                curve: Curves.easeOutBack,
              ),
            ),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A1A),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey[800]!, width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.lightbulb_outline,
                    color: Get.find<ColorController>().primaryColor.value,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'اقتراحات سريعة',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _quickSuggestions.map((suggestion) {
                  return GestureDetector(
                    onTap: () => _handleSuggestionTap(suggestion),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Get.find<ColorController>().primaryColor.value
                            .withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Get.find<ColorController>().primaryColor.value
                              .withValues(alpha: 0.3),
                        ),
                      ),
                      child: Text(
                        suggestion,
                        style: TextStyle(
                          color: Get.find<ColorController>().primaryColor.value,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedMessageBubble(ChatMessage message) {
    return SlideTransition(
      position:
          Tween<Offset>(
            begin: message.isUser ? const Offset(1, 0) : const Offset(-1, 0),
            end: Offset.zero,
          ).animate(
            CurvedAnimation(
              parent: _messageAnimationController,
              curve: Curves.easeOutCubic,
            ),
          ),
      child: FadeTransition(
        opacity: _messageAnimationController,
        child: _buildMessageBubble(message),
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message) {
    final colorController = Get.find<ColorController>();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: message.isUser
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: message.isUser
                ? MainAxisAlignment.end
                : MainAxisAlignment.start,
            children: [
              if (!message.isUser) ...[
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: colorController.selectedGradient,
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: colorController.primaryColor.value.withValues(
                          alpha: 0.3,
                        ),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(
                    _getMessageIcon(message.messageType),
                    size: 16,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Flexible(
                child: GestureDetector(
                  onLongPress: () => _showMessageOptions(message),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      gradient: message.isUser
                          ? LinearGradient(
                              colors: colorController.selectedGradient,
                            )
                          : null,
                      color: message.isUser ? null : const Color(0xFF2A2A2A),
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(20),
                        topRight: const Radius.circular(20),
                        bottomLeft: Radius.circular(message.isUser ? 20 : 4),
                        bottomRight: Radius.circular(message.isUser ? 4 : 20),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Text(
                      message.text,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        height: 1.4,
                      ),
                    ),
                  ),
                ),
              ),
              if (message.isUser) ...[
                const SizedBox(width: 12),
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: colorController.primaryColor.value,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: colorController.primaryColor.value.withValues(
                          alpha: 0.3,
                        ),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.person,
                    size: 16,
                    color: Colors.white,
                  ),
                ),
              ],
            ],
          ),
          if (message.quickReplies != null && message.quickReplies!.isNotEmpty)
            _buildQuickReplies(message.quickReplies!),
        ],
      ),
    );
  }

  Widget _buildQuickReplies(List<String> replies) {
    final colorController = Get.find<ColorController>();

    return Padding(
      padding: const EdgeInsets.only(top: 8, left: 44),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: replies.map((reply) {
          return GestureDetector(
            onTap: () => _handleSuggestionTap(reply),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: colorController.primaryColor.value.withValues(
                  alpha: 0.1,
                ),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: colorController.primaryColor.value.withValues(
                    alpha: 0.3,
                  ),
                ),
              ),
              child: Text(
                reply,
                style: TextStyle(
                  color: colorController.primaryColor.value,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  IconData _getMessageIcon(MessageType type) {
    switch (type) {
      case MessageType.welcome:
        return Icons.waving_hand;
      case MessageType.taskHelp:
        return Icons.task_alt;
      case MessageType.help:
        return Icons.help_outline;
      case MessageType.thanks:
        return Icons.favorite;
      case MessageType.explanation:
        return Icons.lightbulb_outline;
      default:
        return Icons.smart_toy;
    }
  }

  Widget _buildMessageInput() {
    final colorController = Get.find<ColorController>();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        border: Border(top: BorderSide(color: Colors.grey[800]!, width: 1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 15,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF2A2A2A),
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(
                    color: _messageController.text.isNotEmpty
                        ? colorController.primaryColor.value.withValues(
                            alpha: 0.5,
                          )
                        : Colors.grey[600]!.withValues(alpha: 0.5),
                  ),
                ),
                child: TextField(
                  controller: _messageController,
                  maxLines: null,
                  textInputAction: TextInputAction.send,
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                  decoration: InputDecoration(
                    hintText: 'اكتب رسالتك هنا...',
                    hintStyle: TextStyle(color: Colors.grey[400], fontSize: 16),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    prefixIcon: Icon(
                      Icons.chat_bubble_outline,
                      color: Colors.grey[400],
                      size: 20,
                    ),
                    suffixIcon: _messageController.text.isNotEmpty
                        ? IconButton(
                            icon: Icon(
                              Icons.clear,
                              color: Colors.grey[400],
                              size: 20,
                            ),
                            onPressed: () {
                              _messageController.clear();
                              setState(() {});
                            },
                          )
                        : null,
                  ),
                  onChanged: (text) => setState(() {}),
                  onSubmitted: (_) => _sendMessage(),
                ),
              ),
            ),
            const SizedBox(width: 12),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              decoration: BoxDecoration(
                gradient: _messageController.text.trim().isNotEmpty
                    ? LinearGradient(colors: colorController.selectedGradient)
                    : LinearGradient(
                        colors: [Colors.grey[300]!, Colors.grey[400]!],
                      ),
                shape: BoxShape.circle,
                boxShadow: _messageController.text.trim().isNotEmpty
                    ? [
                        BoxShadow(
                          color: colorController.primaryColor.value.withValues(
                            alpha: 0.3,
                          ),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : [],
              ),
              child: IconButton(
                onPressed: _messageController.text.trim().isNotEmpty
                    ? _sendMessage
                    : null,
                icon: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: Icon(
                    _messageController.text.trim().isNotEmpty
                        ? Icons.send_rounded
                        : Icons.mic_outlined,
                    key: ValueKey(_messageController.text.trim().isNotEmpty),
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showChatOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A1A),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          border: Border.all(color: Colors.grey[800]!, width: 1),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.refresh, color: Colors.white),
              title: const Text(
                'بدء محادثة جديدة',
                style: TextStyle(color: Colors.white),
              ),
              onTap: () {
                Navigator.pop(context);
                setState(() {
                  _messages.clear();
                  _showSuggestions = true;
                });
                _addWelcomeMessage();
                _suggestionAnimationController.forward();
              },
            ),
            ListTile(
              leading: const Icon(Icons.help_outline, color: Colors.white),
              title: const Text(
                'مساعدة',
                style: TextStyle(color: Colors.white),
              ),
              onTap: () {
                Navigator.pop(context);
                _handleSuggestionTap('مساعدة عامة');
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings, color: Colors.white),
              title: const Text(
                'الإعدادات',
                style: TextStyle(color: Colors.white),
              ),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('الإعدادات قريباً!')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showMessageOptions(ChatMessage message) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A1A),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          border: Border.all(color: Colors.grey[800]!, width: 1),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.copy, color: Colors.white),
              title: const Text(
                'نسخ النص',
                style: TextStyle(color: Colors.white),
              ),
              onTap: () {
                Clipboard.setData(ClipboardData(text: message.text));
                Navigator.pop(context);
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('تم نسخ النص')));
              },
            ),
            if (!message.isUser)
              ListTile(
                leading: const Icon(
                  Icons.thumb_up_outlined,
                  color: Colors.white,
                ),
                title: const Text(
                  'مفيد',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('شكراً لتقييمك!')),
                  );
                },
              ),
            if (!message.isUser)
              ListTile(
                leading: const Icon(
                  Icons.thumb_down_outlined,
                  color: Colors.white,
                ),
                title: const Text(
                  'غير مفيد',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('سنحاول التحسين!')),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _typingAnimationController.dispose();
    _messageAnimationController.dispose();
    _suggestionAnimationController.dispose();
    super.dispose();
  }
}

enum MessageType { text, welcome, taskHelp, help, thanks, explanation }

class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final MessageType messageType;
  final List<String>? quickReplies;

  ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.messageType = MessageType.text,
    this.quickReplies,
  });
}
