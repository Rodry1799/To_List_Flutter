import 'dart:math';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../models/chat_model.dart';
import '../models/user_model.dart';
import '../models/group_task_model.dart';
import '../models/task_model.dart';
import '../services/chat_service.dart';
import 'auth_controller.dart';
import 'task_controller.dart';

class ChatController extends GetxController {
  final ChatService _chatService = ChatService();
  
  // قوائم البيانات
  final RxList<Chat> chats = <Chat>[].obs;
  final RxList<Message> currentMessages = <Message>[].obs;
  final RxList<User> users = <User>[].obs;
  final RxList<GroupTask> currentGroupTasks = <GroupTask>[].obs;
  
  // الحالات
  final RxBool isLoading = false.obs;
  final RxBool isMessagesLoading = false.obs;
  final RxString currentChatId = ''.obs;
  final RxString searchQuery = ''.obs;
  
  // المستخدم الحالي
  User? get currentUser => Get.find<AuthController>().currentUser.value;
  
  @override
  void onInit() {
    super.onInit();
    loadChats();
    _initializeCurrentUser();
  }

  // تهيئة المستخدم الحالي
  void _initializeCurrentUser() async {
    if (currentUser != null) {
      await _chatService.addUser(currentUser!);
      await _chatService.updateUserStatus(currentUser!.id, true);
    }
  }

  // تحميل جميع الدردشات
  Future<void> loadChats() async {
    try {
      isLoading.value = true;
      final loadedChats = await _chatService.getChats();
      chats.value = loadedChats;
    } catch (e) {
      Get.snackbar('خطأ', 'فشل في تحميل الدردشات: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // البحث عن مستخدم برقمه
  Future<User?> findUserByNumber(String userNumber) async {
    try {
      return await _chatService.findUserByNumber(userNumber);
    } catch (e) {
      Get.snackbar('خطأ', 'فشل في البحث عن المستخدم: $e');
      return null;
    }
  }

  // إنشاء دردشة خاصة جديدة
  Future<bool> createPrivateChat(String userNumber) async {
    try {
      if (currentUser == null) return false;
      
      final targetUser = await findUserByNumber(userNumber);
      if (targetUser == null) {
        Get.snackbar('خطأ', 'لم يتم العثور على مستخدم بهذا الرقم');
        return false;
      }

      // التحقق من وجود دردشة مسبقة
      final existingChat = chats.firstWhereOrNull((chat) =>
          chat.type == ChatType.private &&
          chat.participants.contains(currentUser!.id) &&
          chat.participants.contains(targetUser.id));

      if (existingChat != null) {
        Get.snackbar('تنبيه', 'يوجد دردشة مسبقة مع هذا المستخدم');
        return false;
      }

      final newChat = Chat(
        name: targetUser.fullName,
        type: ChatType.private,
        participants: [currentUser!.id, targetUser.id],
        createdBy: currentUser!.id,
      );

      final success = await _chatService.createChat(newChat);
      if (success) {
        await loadChats();
        Get.snackbar('نجح', 'تم إنشاء الدردشة بنجاح');
      }
      
      return success;
    } catch (e) {
      Get.snackbar('خطأ', 'فشل في إنشاء الدردشة: $e');
      return false;
    }
  }

  // إنشاء مجموعة جديدة
  Future<bool> createGroup(String groupName, List<String> memberNumbers) async {
    try {
      if (currentUser == null) return false;
      
      List<String> participants = [currentUser!.id];
      
      // البحث عن المستخدمين وإضافتهم
      for (String number in memberNumbers) {
        final user = await findUserByNumber(number);
        if (user != null) {
          participants.add(user.id);
        }
      }

      if (participants.length < 2) {
        Get.snackbar('خطأ', 'يجب إضافة عضو واحد على الأقل');
        return false;
      }

      final newGroup = Chat(
        name: groupName,
        type: ChatType.group,
        participants: participants,
        createdBy: currentUser!.id,
        groupSettings: {
          'allowMemberInvite': true,
          'allowTaskCreation': true,
          'allowFileSharing': true,
        },
      );

      final success = await _chatService.createChat(newGroup);
      if (success) {
        await loadChats();
        Get.snackbar('نجح', 'تم إنشاء المجموعة بنجاح');
      }
      
      return success;
    } catch (e) {
      Get.snackbar('خطأ', 'فشل في إنشاء المجموعة: $e');
      return false;
    }
  }

  // تحميل رسائل دردشة معينة
  Future<void> loadMessages(String chatId) async {
    try {
      isMessagesLoading.value = true;
      currentChatId.value = chatId;
      final messages = await _chatService.getMessages(chatId);
      currentMessages.value = messages;
    } catch (e) {
      Get.snackbar('خطأ', 'فشل في تحميل الرسائل: $e');
    } finally {
      isMessagesLoading.value = false;
    }
  }

  // تحويل رسالة إلى مهمة حقيقية في قائمة مهام المستخدم
  Future<bool> convertMessageToTask(Message message) async {
    try {
      final taskController = Get.find<TaskController>();
      final title = message.content.trim();
      if (title.isEmpty) return false;

      final now = TimeOfDay.now();
      final formattedTime = Get.context != null
          ? now.format(Get.context!)
          : '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

      final task = Task(
        title: title.length > 60 ? '${title.substring(0, 57)}...' : title,
        description: title,
        icon: Icons.chat_bubble_outline_rounded,
        iconColor: const Color(0xFF2962FF),
        time: formattedTime,
      );
      return await taskController.createTask(task);
    } catch (e) {
      debugPrint('خطأ في تحويل الرسالة إلى مهمة: $e');
      return false;
    }
  }

  // إرسال رسالة نصية
  Future<bool> sendTextMessage(String chatId, String content) async {
    try {
      if (currentUser == null || content.trim().isEmpty) return false;

      final message = Message(
        chatId: chatId,
        senderId: currentUser!.id,
        content: content.trim(),
        type: MessageType.text,
      );

      final success = await _chatService.sendMessage(message);
      if (success) {
        await loadMessages(chatId);
        await loadChats(); // تحديث قائمة الدردشات
      }
      
      return success;
    } catch (e) {
      Get.snackbar('خطأ', 'فشل في إرسال الرسالة: $e');
      return false;
    }
  }

  // إرسال مهمة
  Future<bool> sendTaskMessage(String chatId, String taskId, String taskTitle) async {
    try {
      if (currentUser == null) return false;

      final message = Message(
        chatId: chatId,
        senderId: currentUser!.id,
        content: 'مهمة: $taskTitle',
        type: MessageType.task,
        metadata: {'taskId': taskId},
      );

      final success = await _chatService.sendMessage(message);
      if (success) {
        await loadMessages(chatId);
        await loadChats();
      }
      
      return success;
    } catch (e) {
      Get.snackbar('خطأ', 'فشل في إرسال المهمة: $e');
      return false;
    }
  }

  // إنشاء مهمة جماعية
  Future<bool> createGroupTask({
    required String chatId,
    required String title,
    required String description,
    required List<String> assignedUserIds,
    DateTime? dueDate,
    TaskPriority priority = TaskPriority.medium,
    IconData icon = Icons.task_alt,
    Color iconColor = Colors.blue,
  }) async {
    try {
      if (currentUser == null) return false;

      final groupTask = GroupTask(
        title: title,
        description: description,
        chatId: chatId,
        createdBy: currentUser!.id,
        assignedTo: assignedUserIds,
        dueDate: dueDate,
        priority: priority,
        icon: icon,
        iconColor: iconColor,
      );

      final success = await _chatService.createGroupTask(groupTask);
      if (success) {
        await loadGroupTasks(chatId);
        Get.snackbar('نجح', 'تم إنشاء المهمة الجماعية بنجاح');
      }
      
      return success;
    } catch (e) {
      Get.snackbar('خطأ', 'فشل في إنشاء المهمة الجماعية: $e');
      return false;
    }
  }

  // تحميل المهام الجماعية
  Future<void> loadGroupTasks(String chatId) async {
    try {
      final tasks = await _chatService.getGroupTasks(chatId);
      currentGroupTasks.value = tasks;
    } catch (e) {
      Get.snackbar('خطأ', 'فشل في تحميل المهام الجماعية: $e');
    }
  }

  // تحديث تقدم المهمة
  Future<bool> updateTaskProgress(String chatId, String taskId, double percentage, String? note) async {
    try {
      if (currentUser == null) return false;

      final progress = TaskProgress(
        userId: currentUser!.id,
        percentage: percentage,
        note: note,
      );

      final success = await _chatService.updateTaskProgress(chatId, taskId, currentUser!.id, progress);
      if (success) {
        await loadGroupTasks(chatId);
        Get.snackbar('نجح', 'تم تحديث تقدم المهمة');
      }
      
      return success;
    } catch (e) {
      Get.snackbar('خطأ', 'فشل في تحديث تقدم المهمة: $e');
      return false;
    }
  }

  // حذف دردشة
  Future<bool> deleteChat(String chatId) async {
    try {
      final success = await _chatService.deleteChat(chatId);
      if (success) {
        await loadChats();
        Get.snackbar('نجح', 'تم حذف الدردشة');
      }
      
      return success;
    } catch (e) {
      Get.snackbar('خطأ', 'فشل في حذف الدردشة: $e');
      return false;
    }
  }

  // توليد رقم مستخدم عشوائي
  String generateUserNumber() {
    final random = Random();
    String number = '';
    for (int i = 0; i < 10; i++) {
      number += random.nextInt(10).toString();
    }
    return number;
  }

  // البحث في الدردشات
  List<Chat> get filteredChats {
    if (searchQuery.value.isEmpty) {
      return chats;
    }
    
    return chats.where((chat) =>
        chat.name.toLowerCase().contains(searchQuery.value.toLowerCase()) ||
        (chat.lastMessage?.toLowerCase().contains(searchQuery.value.toLowerCase()) ?? false)
    ).toList();
  }

  // تحديث استعلام البحث
  void updateSearchQuery(String query) {
    searchQuery.value = query;
  }

  @override
  void onClose() {
    // تحديث حالة المستخدم إلى غير متصل
    if (currentUser != null) {
      _chatService.updateUserStatus(currentUser!.id, false);
    }
    super.onClose();
  }
}
