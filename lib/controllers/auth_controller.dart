import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import '../database/database_helper.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthController extends GetxController {
  static const String _isLoggedInKey = 'is_logged_in';
  static const String _userNameKey = 'user_name';
  static const String _userEmailKey = 'user_email';
  static const String _currentUserKey = 'current_user';

  // Reactive variables
  var isLoggedIn = false.obs;
  var isLoading = true.obs;
  var userName = ''.obs;
  var userEmail = ''.obs;
  var currentUser = Rxn<User>();

  @override
  void onInit() {
    super.onInit();
    _loadAuthState();
  }

  // Load authentication state from SharedPreferences
  Future<void> _loadAuthState() async {
    try {
      isLoading.value = true;
      final prefs = await SharedPreferences.getInstance();

      isLoggedIn.value = prefs.getBool(_isLoggedInKey) ?? false;
      userName.value = prefs.getString(_userNameKey) ?? '';
      userEmail.value = prefs.getString(_userEmailKey) ?? '';

      if (isLoggedIn.value) {
        User? savedUser = await AuthService.instance.getCurrentUser();
        if (savedUser == null && (userEmail.value.isNotEmpty || userName.value.isNotEmpty)) {
          final fallbackName = userName.value.isNotEmpty
              ? userName.value
              : userEmail.value.split('@')[0];
          savedUser = User(
            username: fallbackName.toLowerCase().trim(),
            email: userEmail.value.isNotEmpty
                ? userEmail.value
                : '$fallbackName@local.app',
            password: '',
            fullName: fallbackName,
          );
          await _persistCurrentUser(prefs, savedUser);
        }
        currentUser.value = savedUser;
      }

      debugPrint('تم تحميل حالة المصادقة: ${isLoggedIn.value}');
    } catch (e) {
      debugPrint('خطأ في تحميل حالة المصادقة: $e');
      isLoggedIn.value = false;
    } finally {
      isLoading.value = false;
    }
  }

  void _showSafeSnackbar(
    String title,
    String message, {
    Color? backgroundColor,
    Duration duration = const Duration(seconds: 3),
  }) {
    if (Get.overlayContext == null) return;
    Get.snackbar(
      title,
      message,
      backgroundColor: backgroundColor,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      duration: duration,
      margin: const EdgeInsets.all(16),
      borderRadius: 10,
    );
  }

  Future<void> _persistCurrentUser(SharedPreferences prefs, User user) async {
    await prefs.setString(_currentUserKey, jsonEncode(user.toMap()));
    try {
      final db = await DatabaseHelper.instance.database;
      await db.insert(
        'chat_users',
        DatabaseHelper.userToDbMap(user),
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    } catch (e) {
      debugPrint('تنبيه حفظ بيانات المستخدم في SQLite: $e');
    }
  }

  // Login method
  Future<bool> login({
    required String email,
    required String password,
    String? name,
  }) async {
    try {
      isLoading.value = true;

      // محاولة التحقق من الحساب المسجل في SQLite إن وجد
      final dbResult = await AuthService.instance.login(
        usernameOrEmail: email,
        password: password,
      );

      final prefs = await SharedPreferences.getInstance();

      if (dbResult['success'] == true && dbResult['user'] is User) {
        final loggedUser = dbResult['user'] as User;
        await prefs.setBool(_isLoggedInKey, true);
        await prefs.setString(_userEmailKey, loggedUser.email);
        await prefs.setString(_userNameKey, loggedUser.fullName);
        await _persistCurrentUser(prefs, loggedUser);

        isLoggedIn.value = true;
        userEmail.value = loggedUser.email;
        userName.value = loggedUser.fullName;
        currentUser.value = loggedUser;

        _showSafeSnackbar(
          'نجح تسجيل الدخول',
          'مرحباً ${loggedUser.fullName}!',
          backgroundColor: Colors.green,
        );
        return true;
      }

      // التوافق مع تسجيل الدخول السريع السابق
      if (email.isNotEmpty && password.length >= 6) {
        final resolvedName = name ?? email.split('@')[0];
        await prefs.setBool(_isLoggedInKey, true);
        await prefs.setString(_userEmailKey, email);
        await prefs.setString(_userNameKey, resolvedName);

        final existing = await AuthService.instance.getCurrentUser();
        final user = (existing != null &&
                (existing.email == email || existing.username == email))
            ? existing.copyWith(lastLoginAt: DateTime.now())
            : User(
                username: resolvedName.toLowerCase().trim(),
                email: email.trim(),
                password: password,
                fullName: resolvedName,
                lastLoginAt: DateTime.now(),
              );
        await _persistCurrentUser(prefs, user);

        // Update reactive variables
        isLoggedIn.value = true;
        userEmail.value = email;
        userName.value = resolvedName;
        currentUser.value = user;

        debugPrint('تم تسجيل الدخول بنجاح: $email');

        // Show success message
        _showSafeSnackbar(
          'نجح تسجيل الدخول',
          'مرحباً ${userName.value}!',
          backgroundColor: Colors.green,
        );

        return true;
      } else {
        // Show error message
        _showSafeSnackbar(
          'خطأ في تسجيل الدخول',
          'يرجى التحقق من البريد الإلكتروني وكلمة المرور',
          backgroundColor: Colors.red,
        );
        return false;
      }
    } catch (e) {
      debugPrint('خطأ في تسجيل الدخول: $e');
      _showSafeSnackbar(
        'خطأ',
        'حدث خطأ أثناء تسجيل الدخول',
        backgroundColor: Colors.red,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Register method
  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      isLoading.value = true;

      // Simulate API call delay
      await Future.delayed(const Duration(seconds: 2));

      // Simple validation (replace with real registration)
      if (name.isNotEmpty && email.isNotEmpty && password.length >= 6) {
        final regResult = await AuthService.instance.register(
          username: name.toLowerCase().trim(),
          email: email.trim(),
          password: password,
          fullName: name.trim(),
        );

        final User newUser = (regResult['success'] == true &&
                regResult['user'] is User)
            ? regResult['user'] as User
            : User(
                username: name.toLowerCase().trim(),
                email: email.trim(),
                password: password,
                fullName: name.trim(),
              );

        // Save authentication state
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool(_isLoggedInKey, true);
        await prefs.setString(_userNameKey, name);
        await prefs.setString(_userEmailKey, email);
        await _persistCurrentUser(prefs, newUser);

        // Update reactive variables
        isLoggedIn.value = true;
        userName.value = name;
        userEmail.value = email;
        currentUser.value = newUser;

        debugPrint('تم إنشاء الحساب بنجاح: $email');

        // Show success message
        _showSafeSnackbar(
          'تم إنشاء الحساب',
          'مرحباً $name! تم إنشاء حسابك بنجاح',
          backgroundColor: Colors.green,
        );

        return true;
      } else {
        // Show error message
        _showSafeSnackbar(
          'خطأ في إنشاء الحساب',
          'يرجى ملء جميع الحقول بشكل صحيح',
          backgroundColor: Colors.red,
        );
        return false;
      }
    } catch (e) {
      debugPrint('خطأ في إنشاء الحساب: $e');
      _showSafeSnackbar(
        'خطأ',
        'حدث خطأ أثناء إنشاء الحساب',
        backgroundColor: Colors.red,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Logout method
  Future<void> logout() async {
    try {
      isLoading.value = true;

      // Clear authentication state
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_isLoggedInKey);
      await prefs.remove(_userNameKey);
      await prefs.remove(_userEmailKey);
      await prefs.remove(_currentUserKey);

      // Update reactive variables
      isLoggedIn.value = false;
      userName.value = '';
      userEmail.value = '';
      currentUser.value = null;

      debugPrint('تم تسجيل الخروج بنجاح');

      // Show success message
      _showSafeSnackbar(
        'تم تسجيل الخروج',
        'تم تسجيل خروجك بنجاح',
        backgroundColor: Colors.orange,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      debugPrint('خطأ في تسجيل الخروج: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // Check if user is authenticated
  bool get isAuthenticated => isLoggedIn.value;

  // Get user display name
  String get displayName =>
      userName.value.isNotEmpty ? userName.value : userEmail.value;

  // Reset password (placeholder)
  Future<bool> resetPassword(String email) async {
    try {
      isLoading.value = true;

      // Simulate API call
      await Future.delayed(const Duration(seconds: 2));

      // Show success message
      _showSafeSnackbar(
        'تم إرسال رابط إعادة التعيين',
        'تحقق من بريدك الإلكتروني لإعادة تعيين كلمة المرور',
        backgroundColor: Colors.blue,
        duration: const Duration(seconds: 4),
      );

      return true;
    } catch (e) {
      debugPrint('خطأ في إعادة تعيين كلمة المرور: $e');
      _showSafeSnackbar(
        'خطأ',
        'حدث خطأ أثناء إرسال رابط إعادة التعيين',
        backgroundColor: Colors.red,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Update user name
  Future<bool> updateUserName(String newName) async {
    try {
      isLoading.value = true;

      // Update in SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_userNameKey, newName);

      // Update reactive variable
      userName.value = newName;
      if (currentUser.value != null) {
        final updated = currentUser.value!.copyWith(fullName: newName);
        currentUser.value = updated;
        await _persistCurrentUser(prefs, updated);
      }

      debugPrint('تم تحديث اسم المستخدم بنجاح');

      _showSafeSnackbar(
        'تم التحديث',
        'تم تحديث اسم المستخدم بنجاح',
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      );

      return true;
    } catch (e) {
      debugPrint('خطأ في تحديث اسم المستخدم: $e');

      _showSafeSnackbar(
        'خطأ',
        'فشل في تحديث اسم المستخدم',
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 2),
      );

      return false;
    } finally {
      isLoading.value = false;
    }
  }
}
