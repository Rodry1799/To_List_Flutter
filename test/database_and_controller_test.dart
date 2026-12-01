import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:to_list/controllers/auth_controller.dart';
import 'package:to_list/controllers/chat_controller.dart';
import 'package:to_list/controllers/task_controller.dart';
import 'package:to_list/database/database_helper.dart';
import 'package:to_list/models/chat_model.dart';
import 'package:to_list/models/task_model.dart';
import 'package:to_list/services/auth_service.dart';
import 'package:to_list/services/chat_service.dart';
import 'package:to_list/services/task_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Database db;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    Get.reset();
    db = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: 1,
        onConfigure: (database) async {
          await database.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: (database, version) async {
          await DatabaseHelper.instance.createTables(database, version);
        },
      ),
    );
    DatabaseHelper.setDatabaseForTesting(db);
  });

  tearDown(() async {
    await db.close();
  });

  test('AuthService + TaskService + TaskController CRUD with SQLite', () async {
    final authService = AuthService.instance;
    final regResult = await authService.register(
      username: 'tester',
      email: 'tester@example.com',
      password: 'password123',
      fullName: 'Test User',
    );
    expect(regResult['success'], true);

    final loginResult = await authService.login(
      usernameOrEmail: 'tester',
      password: 'password123',
    );
    expect(loginResult['success'], true);

    final taskController = Get.put(TaskController());
    await taskController.loadTasks();
    expect(taskController.tasks, isEmpty);

    final newTask = Task(
      title: 'مهمة اختبار SQLite',
      description: 'التحقق من الحفظ والاستعلام',
      icon: Icons.task_alt,
      iconColor: Colors.blue,
      time: '10:00 AM',
      subtasks: [SubTask(title: 'خطوة فرعية 1')],
    );

    final created = await taskController.createTask(newTask);
    expect(created, true);
    expect(taskController.tasks.length, 1);

    await taskController.toggleTaskFavorite(newTask.id);
    expect(taskController.favoriteTasks.length, 1);

    await taskController.toggleTaskCompletion(newTask.id);
    expect(taskController.completedTasks.length, 1);

    // إعادة التحميل من SQLite للتأكد من الحفظ الفعلي
    await taskController.loadTasks();
    expect(taskController.tasks.length, 1);
    expect(taskController.tasks.first.isFavorite, true);
    expect(taskController.tasks.first.isCompleted, true);
    expect(taskController.tasks.first.subtasks.length, 1);

    final deleted = await taskController.deleteTask(newTask.id);
    expect(deleted, true);
    expect(taskController.tasks, isEmpty);

    // التحقق من حذف المهام الفرعية عبر CASCADE
    final remainingSubtasks = await TaskService.instance.getAllTasks();
    expect(remainingSubtasks, isEmpty);
  });

  test('ChatService CRUD with SQLite', () async {
    final chatService = ChatService();
    final chat = Chat(
      name: 'فريق العمل',
      type: ChatType.group,
      participants: ['u1', 'u2'],
      createdBy: 'u1',
    );

    expect(await chatService.createChat(chat), true);
    final chats = await chatService.getChats();
    expect(chats.length, 1);
    expect(chats.first.name, 'فريق العمل');

    final msg = Message(
      chatId: chat.id,
      senderId: 'u1',
      content: 'مرحباً بالجميع',
      type: MessageType.text,
    );
    expect(await chatService.sendMessage(msg), true);

    final messages = await chatService.getMessages(chat.id);
    expect(messages.length, 1);
    expect(messages.first.content, 'مرحباً بالجميع');

    final updatedChats = await chatService.getChats();
    expect(updatedChats.first.lastMessage, 'مرحباً بالجميع');

    expect(await chatService.deleteChat(chat.id), true);
    expect(await chatService.getChats(), isEmpty);
    expect(await chatService.getMessages(chat.id), isEmpty);
  });

  test('Task progress persistence & ChatController.convertMessageToTask', () async {
    final authController = Get.put(AuthController());
    final registered = await authController.register(
      name: 'Ali',
      email: 'ali@example.com',
      password: 'password123',
    );
    expect(registered, true);
    expect(authController.currentUser.value, isNotNull);

    final taskController = Get.put(TaskController());
    final task = Task(
      title: 'تطوير الميزة',
      description: 'اختبار نسبة التقدم',
      icon: Icons.code,
      iconColor: Colors.blue,
      time: '09:00 AM',
      progress: 45.0,
    );

    expect(await taskController.createTask(task), true);
    await taskController.loadTasks();
    expect(taskController.tasks.first.effectiveProgress, 45.0);

    final updated = taskController.tasks.first.copyWith(progress: 80.0);
    expect(await taskController.updateTask(updated), true);
    await taskController.loadTasks();
    expect(taskController.tasks.first.effectiveProgress, 80.0);

    final chatController = Get.put(ChatController());
    final converted = await chatController.convertMessageToTask(
      Message(
        chatId: 'c1',
        senderId: 'u1',
        content: 'مراجعة التصميم النهائي',
        type: MessageType.text,
      ),
    );
    expect(converted, true);
    expect(taskController.tasks.any((t) => t.title == 'مراجعة التصميم النهائي'), true);
  });
}
