import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:to_list/models/chat_model.dart';
import 'package:to_list/models/group_task_model.dart';
import 'package:to_list/models/task_model.dart';
import 'package:to_list/models/user_model.dart';
import 'package:to_list/utils/icon_helper.dart';

class DatabaseHelper {
  static const String _databaseName = 'to_list_app.db';
  static const int _databaseVersion = 2;
  static const String _migrationFlagKey = 'migrated_to_sqlite_v1';

  static DatabaseHelper? _instance;
  static Database? _database;
  static bool _ffiInitialized = false;

  DatabaseHelper._internal();

  static DatabaseHelper get instance {
    _instance ??= DatabaseHelper._internal();
    return _instance!;
  }

  /// تهيئة قاعدة البيانات لبيئة سطح المكتب والهواتف
  static void ensureInitialized() {
    if (!_ffiInitialized &&
        !kIsWeb &&
        (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      if (Platform.isWindows) {
        try {
          DynamicLibrary.open('sqlite3.dll');
        } catch (e) {
          debugPrint('Notice: DynamicLibrary.open(sqlite3.dll): $e');
        }
      }
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
      _ffiInitialized = true;
    }
  }

  /// حقن قاعدة بيانات للاختبارات (Unit Tests)
  @visibleForTesting
  static void setDatabaseForTesting(Database db) {
    _database = db;
  }

  Future<Database> get database async {
    if (_database != null && _database!.isOpen) {
      return _database!;
    }
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    ensureInitialized();
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, _databaseName);

    final db = await openDatabase(
      path,
      version: _databaseVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: createTables,
      onUpgrade: _onUpgrade,
    );

    await _migrateFromSharedPreferences(db);
    return db;
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      final columns = await db.rawQuery('PRAGMA table_info(tasks)');
      final hasProgress = columns.any((col) => col['name'] == 'progress');
      if (!hasProgress) {
        await db.execute(
          'ALTER TABLE tasks ADD COLUMN progress REAL NOT NULL DEFAULT 0',
        );
        await db.execute(
          'UPDATE tasks SET progress = 100 WHERE is_completed = 1',
        );
      }
    }
  }

  /// إنشاء الجداول والفهارس
  Future<void> createTables(Database db, int version) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS users (
        id TEXT PRIMARY KEY,
        username TEXT NOT NULL UNIQUE,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        full_name TEXT NOT NULL,
        user_number TEXT NOT NULL,
        profile_image_path TEXT,
        created_at TEXT NOT NULL,
        last_login_at TEXT,
        is_active INTEGER NOT NULL DEFAULT 1,
        is_online INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_users_username ON users(username)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_users_email ON users(email)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_users_number ON users(user_number)',
    );

    await db.execute('''
      CREATE TABLE IF NOT EXISTS tasks (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        icon_code INTEGER NOT NULL,
        icon_color INTEGER NOT NULL,
        time TEXT NOT NULL,
        is_completed INTEGER NOT NULL DEFAULT 0,
        is_favorite INTEGER NOT NULL DEFAULT 0,
        progress REAL NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT
      )
    ''');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_tasks_user_id ON tasks(user_id)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_tasks_user_fav ON tasks(user_id, is_favorite)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_tasks_user_comp ON tasks(user_id, is_completed)',
    );

    await db.execute('''
      CREATE TABLE IF NOT EXISTS subtasks (
        id TEXT PRIMARY KEY,
        task_id TEXT NOT NULL,
        title TEXT NOT NULL,
        is_completed INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (task_id) REFERENCES tasks(id) ON DELETE CASCADE
      )
    ''');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_subtasks_task_id ON subtasks(task_id)',
    );

    await db.execute('''
      CREATE TABLE IF NOT EXISTS chats (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        participants TEXT NOT NULL,
        group_image TEXT,
        last_message TEXT,
        last_message_time INTEGER,
        last_message_sender_id TEXT,
        created_at INTEGER NOT NULL,
        created_by TEXT NOT NULL,
        group_settings TEXT,
        is_active INTEGER NOT NULL DEFAULT 1
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS messages (
        id TEXT PRIMARY KEY,
        chat_id TEXT NOT NULL,
        sender_id TEXT NOT NULL,
        content TEXT NOT NULL,
        type TEXT NOT NULL,
        timestamp INTEGER NOT NULL,
        is_read INTEGER NOT NULL DEFAULT 0,
        reply_to_message_id TEXT,
        metadata TEXT,
        is_edited INTEGER NOT NULL DEFAULT 0,
        edited_at INTEGER,
        FOREIGN KEY (chat_id) REFERENCES chats(id) ON DELETE CASCADE
      )
    ''');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_messages_chat_time ON messages(chat_id, timestamp)',
    );

    await db.execute('''
      CREATE TABLE IF NOT EXISTS group_tasks (
        id TEXT PRIMARY KEY,
        chat_id TEXT NOT NULL,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        created_by TEXT NOT NULL,
        assigned_to TEXT NOT NULL,
        status TEXT NOT NULL,
        priority TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        due_date INTEGER,
        completed_at INTEGER,
        icon_code INTEGER NOT NULL,
        icon_color INTEGER NOT NULL,
        attachments TEXT NOT NULL,
        member_progress TEXT NOT NULL,
        comments TEXT NOT NULL,
        is_active INTEGER NOT NULL DEFAULT 1
      )
    ''');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_group_tasks_chat ON group_tasks(chat_id)',
    );

    await db.execute('''
      CREATE TABLE IF NOT EXISTS chat_users (
        id TEXT PRIMARY KEY,
        username TEXT NOT NULL,
        email TEXT NOT NULL,
        password TEXT NOT NULL,
        full_name TEXT NOT NULL,
        user_number TEXT NOT NULL,
        profile_image_path TEXT,
        created_at TEXT NOT NULL,
        last_login_at TEXT,
        is_active INTEGER NOT NULL DEFAULT 1,
        is_online INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_chat_users_number ON chat_users(user_number)',
    );
  }

  /// ترحيل البيانات السابقة من SharedPreferences إلى SQLite لمرة واحدة
  Future<void> _migrateFromSharedPreferences(Database db) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final alreadyMigrated = prefs.getBool(_migrationFlagKey) ?? false;
      if (alreadyMigrated) return;

      await db.transaction((txn) async {
        // 1. ترحيل المستخدمين
        final usersString = prefs.getString('users');
        if (usersString != null && usersString.isNotEmpty) {
          final List<dynamic> usersList = jsonDecode(usersString);
          for (final item in usersList) {
            final user = User.fromMap(Map<String, dynamic>.from(item));
            await txn.insert(
              'users',
              userToDbMap(user),
              conflictAlgorithm: ConflictAlgorithm.ignore,
            );
          }
        }

        // 2. ترحيل المهام لكل مستخدم
        final allKeys = prefs.getKeys();
        for (final key in allKeys) {
          if (key.startsWith('tasks_user_')) {
            final userId = key.substring('tasks_user_'.length);
            final tasksString = prefs.getString(key);
            if (tasksString != null && tasksString.isNotEmpty) {
              final List<dynamic> tasksList = jsonDecode(tasksString);
              for (final item in tasksList) {
                final task = Task.fromMap(Map<String, dynamic>.from(item));
                await txn.insert(
                  'tasks',
                  taskToDbMap(task, userId),
                  conflictAlgorithm: ConflictAlgorithm.ignore,
                );
                for (final sub in task.subtasks) {
                  await txn.insert(
                    'subtasks',
                    subtaskToDbMap(sub, task.id),
                    conflictAlgorithm: ConflictAlgorithm.ignore,
                  );
                }
              }
            }
          }
        }

        // 3. ترحيل الدردشات
        final chatsJson = prefs.getStringList('chats') ?? [];
        for (final chatStr in chatsJson) {
          final chat = Chat.fromJson(chatStr);
          await txn.insert(
            'chats',
            chatToDbMap(chat),
            conflictAlgorithm: ConflictAlgorithm.ignore,
          );
        }

        // 4. ترحيل الرسائل
        for (final key in allKeys) {
          if (key.startsWith('messages_')) {
            final messagesJson = prefs.getStringList(key) ?? [];
            for (final msgStr in messagesJson) {
              final msg = Message.fromJson(msgStr);
              await txn.insert(
                'messages',
                messageToDbMap(msg),
                conflictAlgorithm: ConflictAlgorithm.ignore,
              );
            }
          }
        }

        // 5. ترحيل المهام الجماعية
        final groupTasksJson = prefs.getStringList('group_tasks') ?? [];
        for (final gtStr in groupTasksJson) {
          final gt = GroupTask.fromJson(gtStr);
          await txn.insert(
            'group_tasks',
            groupTaskToDbMap(gt),
            conflictAlgorithm: ConflictAlgorithm.ignore,
          );
        }

        // 6. ترحيل مستخدمي الدردشة
        final chatUsersJson = prefs.getStringList('chat_users') ?? [];
        for (final cuStr in chatUsersJson) {
          final cu = User.fromJson(cuStr);
          await txn.insert(
            'chat_users',
            userToDbMap(cu),
            conflictAlgorithm: ConflictAlgorithm.ignore,
          );
        }
      });

      await prefs.setBool(_migrationFlagKey, true);
      debugPrint('تم ترحيل البيانات إلى SQLite بنجاح');
    } catch (e) {
      debugPrint('خطأ أثناء ترحيل البيانات إلى SQLite: $e');
    }
  }

  // ---- دوال التحويل بين النماذج و SQLite ----

  static Map<String, dynamic> userToDbMap(User user) {
    return {
      'id': user.id,
      'username': user.username,
      'email': user.email,
      'password': user.password,
      'full_name': user.fullName,
      'user_number': user.userNumber,
      'profile_image_path': user.profileImagePath,
      'created_at': user.createdAt.toIso8601String(),
      'last_login_at': user.lastLoginAt?.toIso8601String(),
      'is_active': user.isActive ? 1 : 0,
      'is_online': user.isOnline ? 1 : 0,
    };
  }

  static User userFromDbMap(Map<String, dynamic> map) {
    return User(
      id: map['id'] as String,
      username: map['username'] as String,
      email: map['email'] as String,
      password: map['password'] as String,
      fullName: map['full_name'] as String,
      userNumber: map['user_number'] as String,
      profileImagePath: map['profile_image_path'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      lastLoginAt: map['last_login_at'] != null
          ? DateTime.parse(map['last_login_at'] as String)
          : null,
      isActive: (map['is_active'] as int? ?? 1) == 1,
      isOnline: (map['is_online'] as int? ?? 0) == 1,
    );
  }

  static Map<String, dynamic> taskToDbMap(Task task, String userId) {
    return {
      'id': task.id,
      'user_id': userId,
      'title': task.title,
      'description': task.description,
      'icon_code': task.icon.codePoint,
      'icon_color': task.iconColor.toARGB32(),
      'time': task.time,
      'is_completed': task.isCompleted ? 1 : 0,
      'is_favorite': task.isFavorite ? 1 : 0,
      'progress': task.progress,
      'created_at': task.createdAt.toIso8601String(),
      'updated_at': task.updatedAt?.toIso8601String(),
    };
  }

  static Map<String, dynamic> subtaskToDbMap(SubTask subTask, String taskId) {
    return {
      'id': subTask.id,
      'task_id': taskId,
      'title': subTask.title,
      'is_completed': subTask.isCompleted ? 1 : 0,
    };
  }

  static SubTask subtaskFromDbMap(Map<String, dynamic> map) {
    return SubTask(
      id: map['id'] as String,
      title: map['title'] as String,
      isCompleted: (map['is_completed'] as int? ?? 0) == 1,
    );
  }

  static Task taskFromDbMap(
    Map<String, dynamic> map, {
    List<SubTask> subtasks = const [],
  }) {
    final isCompleted = (map['is_completed'] as int? ?? 0) == 1;
    final rawProgress = (map['progress'] as num?)?.toDouble();
    return Task(
      id: map['id'] as String,
      title: map['title'] as String,
      description: map['description'] as String,
      icon: IconHelper.fromCodePoint(map['icon_code'] as int?),
      iconColor: Color(map['icon_color'] as int),
      time: map['time'] as String,
      isCompleted: isCompleted,
      isFavorite: (map['is_favorite'] as int? ?? 0) == 1,
      progress: rawProgress ?? (isCompleted ? 100.0 : 0.0),
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: map['updated_at'] != null
          ? DateTime.parse(map['updated_at'] as String)
          : null,
      subtasks: subtasks,
    );
  }

  static Map<String, dynamic> chatToDbMap(Chat chat) {
    return {
      'id': chat.id,
      'name': chat.name,
      'type': chat.type.toString(),
      'participants': jsonEncode(chat.participants),
      'group_image': chat.groupImage,
      'last_message': chat.lastMessage,
      'last_message_time': chat.lastMessageTime?.millisecondsSinceEpoch,
      'last_message_sender_id': chat.lastMessageSenderId,
      'created_at': chat.createdAt.millisecondsSinceEpoch,
      'created_by': chat.createdBy,
      'group_settings': chat.groupSettings != null
          ? jsonEncode(chat.groupSettings)
          : null,
      'is_active': chat.isActive ? 1 : 0,
    };
  }

  static Chat chatFromDbMap(Map<String, dynamic> map) {
    return Chat(
      id: map['id'] as String,
      name: map['name'] as String,
      type: ChatType.values.firstWhere(
        (e) => e.toString() == map['type'],
        orElse: () => ChatType.private,
      ),
      participants: List<String>.from(
        jsonDecode(map['participants'] as String),
      ),
      groupImage: map['group_image'] as String?,
      lastMessage: map['last_message'] as String?,
      lastMessageTime: map['last_message_time'] != null
          ? DateTime.fromMillisecondsSinceEpoch(
              map['last_message_time'] as int,
            )
          : null,
      lastMessageSenderId: map['last_message_sender_id'] as String?,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
      createdBy: map['created_by'] as String,
      groupSettings: map['group_settings'] != null
          ? Map<String, dynamic>.from(
              jsonDecode(map['group_settings'] as String),
            )
          : null,
      isActive: (map['is_active'] as int? ?? 1) == 1,
    );
  }

  static Map<String, dynamic> messageToDbMap(Message msg) {
    return {
      'id': msg.id,
      'chat_id': msg.chatId,
      'sender_id': msg.senderId,
      'content': msg.content,
      'type': msg.type.toString(),
      'timestamp': msg.timestamp.millisecondsSinceEpoch,
      'is_read': msg.isRead ? 1 : 0,
      'reply_to_message_id': msg.replyToMessageId,
      'metadata': msg.metadata != null ? jsonEncode(msg.metadata) : null,
      'is_edited': msg.isEdited ? 1 : 0,
      'edited_at': msg.editedAt?.millisecondsSinceEpoch,
    };
  }

  static Message messageFromDbMap(Map<String, dynamic> map) {
    return Message(
      id: map['id'] as String,
      chatId: map['chat_id'] as String,
      senderId: map['sender_id'] as String,
      content: map['content'] as String,
      type: MessageType.values.firstWhere(
        (e) => e.toString() == map['type'],
        orElse: () => MessageType.text,
      ),
      timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp'] as int),
      isRead: (map['is_read'] as int? ?? 0) == 1,
      replyToMessageId: map['reply_to_message_id'] as String?,
      metadata: map['metadata'] != null
          ? Map<String, dynamic>.from(jsonDecode(map['metadata'] as String))
          : null,
      isEdited: (map['is_edited'] as int? ?? 0) == 1,
      editedAt: map['edited_at'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['edited_at'] as int)
          : null,
    );
  }

  static Map<String, dynamic> groupTaskToDbMap(GroupTask gt) {
    return {
      'id': gt.id,
      'chat_id': gt.chatId,
      'title': gt.title,
      'description': gt.description,
      'created_by': gt.createdBy,
      'assigned_to': jsonEncode(gt.assignedTo),
      'status': gt.status.toString(),
      'priority': gt.priority.toString(),
      'created_at': gt.createdAt.millisecondsSinceEpoch,
      'due_date': gt.dueDate?.millisecondsSinceEpoch,
      'completed_at': gt.completedAt?.millisecondsSinceEpoch,
      'icon_code': gt.icon.codePoint,
      'icon_color': gt.iconColor.toARGB32(),
      'attachments': jsonEncode(gt.attachments),
      'member_progress': jsonEncode(
        gt.memberProgress.map((k, v) => MapEntry(k, v.toMap())),
      ),
      'comments': jsonEncode(gt.comments.map((c) => c.toMap()).toList()),
      'is_active': gt.isActive ? 1 : 0,
    };
  }

  static GroupTask groupTaskFromDbMap(Map<String, dynamic> map) {
    final decodedProgress = Map<String, dynamic>.from(
      jsonDecode(map['member_progress'] as String),
    );
    final decodedComments = List<dynamic>.from(
      jsonDecode(map['comments'] as String),
    );

    return GroupTask(
      id: map['id'] as String,
      chatId: map['chat_id'] as String,
      title: map['title'] as String,
      description: map['description'] as String,
      createdBy: map['created_by'] as String,
      assignedTo: List<String>.from(jsonDecode(map['assigned_to'] as String)),
      status: GroupTaskStatus.values.firstWhere(
        (e) => e.toString() == map['status'],
        orElse: () => GroupTaskStatus.pending,
      ),
      priority: TaskPriority.values.firstWhere(
        (e) => e.toString() == map['priority'],
        orElse: () => TaskPriority.medium,
      ),
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
      dueDate: map['due_date'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['due_date'] as int)
          : null,
      completedAt: map['completed_at'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['completed_at'] as int)
          : null,
      icon: IconHelper.fromCodePoint(map['icon_code'] as int?),
      iconColor: Color(map['icon_color'] as int),
      attachments: List<String>.from(jsonDecode(map['attachments'] as String)),
      memberProgress: decodedProgress.map(
        (k, v) => MapEntry(k, TaskProgress.fromMap(Map<String, dynamic>.from(v))),
      ),
      comments: decodedComments
          .map((c) => TaskComment.fromMap(Map<String, dynamic>.from(c)))
          .toList(),
      isActive: (map['is_active'] as int? ?? 1) == 1,
    );
  }
}
