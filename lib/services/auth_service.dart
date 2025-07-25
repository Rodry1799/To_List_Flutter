import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:to_list/models/user_model.dart';

class AuthService {
  static const String _usersKey = 'users';
  static const String _currentUserKey = 'current_user';
  static const String _isLoggedInKey = 'is_logged_in';
  static AuthService? _instance;

  AuthService._internal();

  static AuthService get instance {
    _instance ??= AuthService._internal();
    return _instance!;
  }

  // تشفير كلمة المرور (تشفير بسيط للاستخدام المحلي)
  String _hashPassword(String password) {
    // تشفير بسيط باستخدام base64 مع salt
    final salt = 'to_list_app_salt_2024';
    final combined = password + salt;
    return base64Encode(utf8.encode(combined));
  }

  // التحقق من كلمة المرور
  bool _verifyPassword(String password, String hashedPassword) {
    return _hashPassword(password) == hashedPassword;
  }

  // تسجيل مستخدم جديد
  Future<Map<String, dynamic>> register({
    required String username,
    required String email,
    required String password,
    required String fullName,
  }) async {
    try {
      // التحقق من وجود المستخدم
      final existingUser = await _getUserByUsernameOrEmail(username, email);
      if (existingUser != null) {
        return {
          'success': false,
          'message': existingUser.username == username
              ? 'اسم المستخدم موجود بالفعل'
              : 'البريد الإلكتروني مستخدم بالفعل',
        };
      }

      // إنشاء مستخدم جديد
      final user = User(
        username: username.toLowerCase().trim(),
        email: email.toLowerCase().trim(),
        password: _hashPassword(password),
        fullName: fullName.trim(),
      );

      // حفظ المستخدم
      final users = await _getAllUsers();
      users.add(user);
      await _saveUsers(users);

      debugPrint('تم تسجيل مستخدم جديد: ${user.username}');

      return {
        'success': true,
        'message': 'تم إنشاء الحساب بنجاح',
        'user': user,
      };
    } catch (e) {
      debugPrint('خطأ في التسجيل: $e');
      return {'success': false, 'message': 'حدث خطأ أثناء إنشاء الحساب'};
    }
  }

  // تسجيل الدخول
  Future<Map<String, dynamic>> login({
    required String usernameOrEmail,
    required String password,
  }) async {
    try {
      final user = await _getUserByUsernameOrEmail(
        usernameOrEmail.toLowerCase().trim(),
        usernameOrEmail.toLowerCase().trim(),
      );

      if (user == null) {
        return {
          'success': false,
          'message': 'اسم المستخدم أو البريد الإلكتروني غير صحيح',
        };
      }

      if (!_verifyPassword(password, user.password)) {
        return {'success': false, 'message': 'كلمة المرور غير صحيحة'};
      }

      if (!user.isActive) {
        return {'success': false, 'message': 'الحساب غير مفعل'};
      }

      // تحديث آخر تسجيل دخول
      final updatedUser = user.copyWith(lastLoginAt: DateTime.now());
      await _updateUser(updatedUser);

      // حفظ حالة تسجيل الدخول
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_isLoggedInKey, true);
      await prefs.setString(_currentUserKey, jsonEncode(updatedUser.toMap()));

      debugPrint('تم تسجيل دخول المستخدم: ${user.username}');

      return {
        'success': true,
        'message': 'تم تسجيل الدخول بنجاح',
        'user': updatedUser,
      };
    } catch (e) {
      debugPrint('خطأ في تسجيل الدخول: $e');
      return {'success': false, 'message': 'حدث خطأ أثناء تسجيل الدخول'};
    }
  }

  // تسجيل الخروج
  Future<bool> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_currentUserKey);
      await prefs.setBool(_isLoggedInKey, false);

      debugPrint('تم تسجيل الخروج');
      return true;
    } catch (e) {
      debugPrint('خطأ في تسجيل الخروج: $e');
      return false;
    }
  }

  // التحقق من حالة تسجيل الدخول
  Future<bool> isLoggedIn() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_isLoggedInKey) ?? false;
    } catch (e) {
      debugPrint('خطأ في التحقق من حالة تسجيل الدخول: $e');
      return false;
    }
  }

  // الحصول على المستخدم الحالي
  Future<User?> getCurrentUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userString = prefs.getString(_currentUserKey);

      if (userString == null) return null;

      final userMap = jsonDecode(userString) as Map<String, dynamic>;
      return User.fromMap(userMap);
    } catch (e) {
      debugPrint('خطأ في الحصول على المستخدم الحالي: $e');
      return null;
    }
  }

  // الحصول على جميع المستخدمين
  Future<List<User>> _getAllUsers() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final usersString = prefs.getString(_usersKey);

      if (usersString == null) return [];

      final usersJson = jsonDecode(usersString) as List;
      return usersJson.map((userMap) => User.fromMap(userMap)).toList();
    } catch (e) {
      debugPrint('خطأ في قراءة المستخدمين: $e');
      return [];
    }
  }

  // حفظ المستخدمين
  Future<bool> _saveUsers(List<User> users) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final usersJson = users.map((user) => user.toMap()).toList();
      await prefs.setString(_usersKey, jsonEncode(usersJson));
      return true;
    } catch (e) {
      debugPrint('خطأ في حفظ المستخدمين: $e');
      return false;
    }
  }

  // البحث عن مستخدم بالاسم أو البريد الإلكتروني
  Future<User?> _getUserByUsernameOrEmail(String username, String email) async {
    final users = await _getAllUsers();
    try {
      return users.firstWhere(
        (user) => user.username == username || user.email == email,
      );
    } catch (e) {
      return null;
    }
  }

  // تحديث مستخدم
  Future<bool> _updateUser(User updatedUser) async {
    try {
      final users = await _getAllUsers();
      final index = users.indexWhere((user) => user.id == updatedUser.id);

      if (index == -1) return false;

      users[index] = updatedUser;
      return await _saveUsers(users);
    } catch (e) {
      debugPrint('خطأ في تحديث المستخدم: $e');
      return false;
    }
  }

  // تحديث الملف الشخصي
  Future<Map<String, dynamic>> updateProfile({
    required String fullName,
    String? profileImagePath,
  }) async {
    try {
      final currentUser = await getCurrentUser();
      if (currentUser == null) {
        return {'success': false, 'message': 'المستخدم غير مسجل الدخول'};
      }

      final updatedUser = currentUser.copyWith(
        fullName: fullName.trim(),
        profileImagePath: profileImagePath,
      );

      final success = await _updateUser(updatedUser);
      if (success) {
        // تحديث المستخدم الحالي في التخزين المحلي
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_currentUserKey, jsonEncode(updatedUser.toMap()));

        return {
          'success': true,
          'message': 'تم تحديث الملف الشخصي بنجاح',
          'user': updatedUser,
        };
      } else {
        return {'success': false, 'message': 'فشل في تحديث الملف الشخصي'};
      }
    } catch (e) {
      debugPrint('خطأ في تحديث الملف الشخصي: $e');
      return {'success': false, 'message': 'حدث خطأ أثناء تحديث الملف الشخصي'};
    }
  }

  // تغيير كلمة المرور
  Future<Map<String, dynamic>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final currentUser = await getCurrentUser();
      if (currentUser == null) {
        return {'success': false, 'message': 'المستخدم غير مسجل الدخول'};
      }

      if (!_verifyPassword(currentPassword, currentUser.password)) {
        return {'success': false, 'message': 'كلمة المرور الحالية غير صحيحة'};
      }

      final updatedUser = currentUser.copyWith(
        password: _hashPassword(newPassword),
      );

      final success = await _updateUser(updatedUser);
      if (success) {
        // تحديث المستخدم الحالي في التخزين المحلي
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_currentUserKey, jsonEncode(updatedUser.toMap()));

        return {'success': true, 'message': 'تم تغيير كلمة المرور بنجاح'};
      } else {
        return {'success': false, 'message': 'فشل في تغيير كلمة المرور'};
      }
    } catch (e) {
      debugPrint('خطأ في تغيير كلمة المرور: $e');
      return {'success': false, 'message': 'حدث خطأ أثناء تغيير كلمة المرور'};
    }
  }
}
