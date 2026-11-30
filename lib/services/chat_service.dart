import 'package:flutter/foundation.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:to_list/database/database_helper.dart';
import '../models/chat_model.dart';
import '../models/user_model.dart';
import '../models/group_task_model.dart';

class ChatService {
  static final ChatService _instance = ChatService._internal();
  factory ChatService() => _instance;
  ChatService._internal();

  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // الحصول على جميع الدردشات
  Future<List<Chat>> getChats() async {
    try {
      final db = await _dbHelper.database;
      final rows = await db.query(
        'chats',
        orderBy: 'COALESCE(last_message_time, created_at) DESC',
      );
      return rows.map((row) => DatabaseHelper.chatFromDbMap(row)).toList();
    } catch (e) {
      debugPrint('خطأ في تحميل الدردشات: $e');
      return [];
    }
  }

  // إنشاء دردشة جديدة
  Future<bool> createChat(Chat chat) async {
    try {
      final db = await _dbHelper.database;
      await db.insert(
        'chats',
        DatabaseHelper.chatToDbMap(chat),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      return true;
    } catch (e) {
      debugPrint('خطأ في إنشاء الدردشة: $e');
      return false;
    }
  }

  // البحث عن مستخدم برقمه
  Future<User?> findUserByNumber(String userNumber) async {
    try {
      final db = await _dbHelper.database;
      final chatRows = await db.query(
        'chat_users',
        where: 'user_number = ?',
        whereArgs: [userNumber],
        limit: 1,
      );
      if (chatRows.isNotEmpty) {
        return DatabaseHelper.userFromDbMap(chatRows.first);
      }

      // البحث أيضاً في جدول المستخدمين المسجلين
      final userRows = await db.query(
        'users',
        where: 'user_number = ?',
        whereArgs: [userNumber],
        limit: 1,
      );
      if (userRows.isNotEmpty) {
        return DatabaseHelper.userFromDbMap(userRows.first);
      }

      return null;
    } catch (e) {
      debugPrint('خطأ في البحث عن المستخدم: $e');
      return null;
    }
  }

  // إضافة مستخدم جديد
  Future<bool> addUser(User user) async {
    try {
      final existingUser = await findUserByNumber(user.userNumber);
      if (existingUser != null) {
        return false;
      }

      final db = await _dbHelper.database;
      await db.insert(
        'chat_users',
        DatabaseHelper.userToDbMap(user),
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
      return true;
    } catch (e) {
      debugPrint('خطأ في إضافة المستخدم: $e');
      return false;
    }
  }

  // الحصول على رسائل دردشة معينة
  Future<List<Message>> getMessages(String chatId) async {
    try {
      final db = await _dbHelper.database;
      final rows = await db.query(
        'messages',
        where: 'chat_id = ?',
        whereArgs: [chatId],
        orderBy: 'timestamp ASC',
      );
      return rows.map((row) => DatabaseHelper.messageFromDbMap(row)).toList();
    } catch (e) {
      debugPrint('خطأ في تحميل الرسائل: $e');
      return [];
    }
  }

  // إرسال رسالة
  Future<bool> sendMessage(Message message) async {
    try {
      final db = await _dbHelper.database;
      await db.transaction((txn) async {
        await txn.insert(
          'messages',
          DatabaseHelper.messageToDbMap(message),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );

        await txn.update(
          'chats',
          {
            'last_message': message.content,
            'last_message_time': message.timestamp.millisecondsSinceEpoch,
            'last_message_sender_id': message.senderId,
          },
          where: 'id = ?',
          whereArgs: [message.chatId],
        );
      });
      return true;
    } catch (e) {
      debugPrint('خطأ في إرسال الرسالة: $e');
      return false;
    }
  }

  // إنشاء مهمة جماعية
  Future<bool> createGroupTask(GroupTask groupTask) async {
    try {
      final db = await _dbHelper.database;
      await db.insert(
        'group_tasks',
        DatabaseHelper.groupTaskToDbMap(groupTask),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      // إرسال رسالة إشعار بالمهمة الجديدة
      final taskMessage = Message(
        chatId: groupTask.chatId,
        senderId: groupTask.createdBy,
        content: 'تم إنشاء مهمة جديدة: ${groupTask.title}',
        type: MessageType.groupTask,
        metadata: {'taskId': groupTask.id},
      );

      await sendMessage(taskMessage);
      return true;
    } catch (e) {
      debugPrint('خطأ في إنشاء المهمة الجماعية: $e');
      return false;
    }
  }

  // الحصول على المهام الجماعية لدردشة معينة
  Future<List<GroupTask>> getGroupTasks(String chatId) async {
    try {
      final db = await _dbHelper.database;
      final rows = await db.query(
        'group_tasks',
        where: 'chat_id = ?',
        whereArgs: [chatId],
        orderBy: 'created_at DESC',
      );
      return rows.map((row) => DatabaseHelper.groupTaskFromDbMap(row)).toList();
    } catch (e) {
      debugPrint('خطأ في تحميل المهام الجماعية: $e');
      return [];
    }
  }

  // تحديث تقدم المهمة
  Future<bool> updateTaskProgress(
    String chatId,
    String taskId,
    String userId,
    TaskProgress progress,
  ) async {
    try {
      final db = await _dbHelper.database;
      final rows = await db.query(
        'group_tasks',
        where: 'id = ? AND chat_id = ?',
        whereArgs: [taskId, chatId],
        limit: 1,
      );
      if (rows.isEmpty) return false;

      final task = DatabaseHelper.groupTaskFromDbMap(rows.first);
      final updatedProgress = Map<String, TaskProgress>.from(
        task.memberProgress,
      );
      updatedProgress[userId] = progress;

      final updatedTask = task.copyWith(memberProgress: updatedProgress);

      final count = await db.update(
        'group_tasks',
        DatabaseHelper.groupTaskToDbMap(updatedTask),
        where: 'id = ?',
        whereArgs: [taskId],
      );
      return count > 0;
    } catch (e) {
      debugPrint('خطأ في تحديث تقدم المهمة: $e');
      return false;
    }
  }

  // حذف دردشة
  Future<bool> deleteChat(String chatId) async {
    try {
      final db = await _dbHelper.database;
      await db.transaction((txn) async {
        await txn.delete(
          'group_tasks',
          where: 'chat_id = ?',
          whereArgs: [chatId],
        );
        await txn.delete(
          'chats',
          where: 'id = ?',
          whereArgs: [chatId],
        );
      });
      return true;
    } catch (e) {
      debugPrint('خطأ في حذف الدردشة: $e');
      return false;
    }
  }

  // تحديث حالة المستخدم (متصل/غير متصل)
  Future<bool> updateUserStatus(String userId, bool isOnline) async {
    try {
      final db = await _dbHelper.database;
      final now = DateTime.now().toIso8601String();
      final count = await db.update(
        'chat_users',
        {
          'is_online': isOnline ? 1 : 0,
          'last_login_at': now,
        },
        where: 'id = ?',
        whereArgs: [userId],
      );
      return count > 0;
    } catch (e) {
      debugPrint('خطأ في تحديث حالة المستخدم: $e');
      return false;
    }
  }

  // مسح جميع البيانات
  Future<void> clearAllData() async {
    try {
      final db = await _dbHelper.database;
      await db.transaction((txn) async {
        await txn.delete('messages');
        await txn.delete('group_tasks');
        await txn.delete('chats');
        await txn.delete('chat_users');
      });
    } catch (e) {
      debugPrint('خطأ في مسح البيانات: $e');
    }
  }
}
