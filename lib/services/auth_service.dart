import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:to_list/database/database_helper.dart';
import 'package:to_list/models/user_model.dart';

class AuthService {
  static const String _currentUserKey = 'current_user';
  static const String _isLoggedInKey = 'is_logged_in';
  static AuthService? _instance;
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  AuthService._internal();

  static AuthService get instance {
    _instance ??= AuthService._internal();
    return _instance!;
  }

  static const int _passwordIterations = 120000;
  static const int _saltLength = 16;
  static const int _derivedKeyLength = 32;
  static const String _passwordVersion = 'pbkdf2-sha256-v1';
  static const String _legacySalt = 'to_list_app_salt_2024';

  // تخزين كلمات المرور باستخدام PBKDF2-HMAC-SHA256 مع salt عشوائي.
  String _hashPassword(String password) {
    final salt = List<int>.generate(
      _saltLength,
      (_) => Random.secure().nextInt(256),
    );
    final derivedKey = _pbkdf2(password, salt);
    return '$_passwordVersion\$${base64UrlEncode(salt)}\$${base64UrlEncode(derivedKey)}';
  }

  List<int> _pbkdf2(String password, List<int> salt) {
    final hmac = Hmac(sha256, utf8.encode(password));
    final block = <int>[...salt, 0, 0, 0, 1];
    var u = hmac.convert(block).bytes;
    final derived = List<int>.from(u);

    for (var i = 1; i < _passwordIterations; i++) {
      u = hmac.convert(u).bytes;
      for (var j = 0; j < derived.length; j++) {
        derived[j] ^= u[j];
      }
    }
    return derived.sublist(0, _derivedKeyLength);
  }

  bool _constantTimeEquals(List<int> left, List<int> right) {
    if (left.length != right.length) return false;
    var difference = 0;
    for (var i = 0; i < left.length; i++) {
      difference |= left[i] ^ right[i];
    }
    return difference == 0;
  }

  // التحقق من كلمات المرور الجديدة والقديمة.
  bool _verifyPassword(String password, String hashedPassword) {
    final parts = hashedPassword.split('\$');
    if (parts.length == 3 && parts.first == _passwordVersion) {
      try {
        final salt = base64Url.decode(parts[1]);
        final expected = base64Url.decode(parts[2]);
        return _constantTimeEquals(expected, _pbkdf2(password, salt));
      } catch (_) {
        return false;
      }
    }

    // توافق مؤقت مع الحسابات التي أنشأتها الإصدارات السابقة.
    return base64Encode(utf8.encode(password + _legacySalt)) == hashedPassword;
  }

  // تسجيل مستخدم جديد
  Future<Map<String, dynamic>> register({
    required String username,
    required String email,
    required String password,
    required String fullName,
  }) async {
    try {
      final normalizedUsername = username.toLowerCase().trim();
      final normalizedEmail = email.toLowerCase().trim();

      final existingUser = await _getUserByUsernameOrEmail(
        normalizedUsername,
        normalizedEmail,
      );
      if (existingUser != null) {
        return {
          'success': false,
          'message': existingUser.username == normalizedUsername
              ? 'اسم المستخدم موجود بالفعل'
              : 'البريد الإلكتروني مستخدم بالفعل',
        };
      }

      final user = User(
        username: normalizedUsername,
        email: normalizedEmail,
        password: _hashPassword(password),
        fullName: fullName.trim(),
      );

      final db = await _dbHelper.database;
      await db.insert(
        'users',
        DatabaseHelper.userToDbMap(user),
        conflictAlgorithm: ConflictAlgorithm.abort,
      );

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
      final normalizedInput = usernameOrEmail.toLowerCase().trim();
      final user = await _getUserByUsernameOrEmail(
        normalizedInput,
        normalizedInput,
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

      // تحديث آخر تسجيل دخول وترقية الحسابات القديمة إلى الصيغة الآمنة.
      final needsPasswordUpgrade =
          !user.password.startsWith('$_passwordVersion\$');
      final updatedUser = user.copyWith(
        lastLoginAt: DateTime.now(),
        password: needsPasswordUpgrade ? _hashPassword(password) : user.password,
      );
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

  // البحث عن مستخدم بالاسم أو البريد الإلكتروني عبر SQL
  Future<User?> _getUserByUsernameOrEmail(String username, String email) async {
    try {
      final db = await _dbHelper.database;
      final rows = await db.query(
        'users',
        where: 'username = ? OR email = ?',
        whereArgs: [username, email],
        limit: 1,
      );
      if (rows.isEmpty) return null;
      return DatabaseHelper.userFromDbMap(rows.first);
    } catch (e) {
      debugPrint('خطأ في البحث عن المستخدم: $e');
      return null;
    }
  }

  // تحديث مستخدم في SQLite
  Future<bool> _updateUser(User updatedUser) async {
    try {
      final db = await _dbHelper.database;
      final count = await db.update(
        'users',
        DatabaseHelper.userToDbMap(updatedUser),
        where: 'id = ?',
        whereArgs: [updatedUser.id],
      );
      return count > 0;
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
