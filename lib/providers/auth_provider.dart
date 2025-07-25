import 'package:flutter/material.dart';
import 'package:to_list/models/user_model.dart';
import 'package:to_list/services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService.instance;
  
  User? _currentUser;
  bool _isLoggedIn = false;
  bool _isLoading = false;

  // Getters
  User? get currentUser => _currentUser;
  bool get isLoggedIn => _isLoggedIn;
  bool get isLoading => _isLoading;
  String get currentUserId => _currentUser?.id ?? '';
  String get currentUsername => _currentUser?.username ?? '';
  String get currentUserFullName => _currentUser?.fullName ?? '';
  String get currentUserEmail => _currentUser?.email ?? '';

  AuthProvider() {
    _checkAuthStatus();
  }

  // التحقق من حالة المصادقة عند بدء التطبيق
  Future<void> _checkAuthStatus() async {
    _setLoading(true);
    
    try {
      final isLoggedIn = await _authService.isLoggedIn();
      if (isLoggedIn) {
        final user = await _authService.getCurrentUser();
        if (user != null) {
          _currentUser = user;
          _isLoggedIn = true;
          debugPrint('المستخدم مسجل الدخول: ${user.username}');
        } else {
          _isLoggedIn = false;
          debugPrint('لا يوجد مستخدم مسجل الدخول');
        }
      } else {
        _isLoggedIn = false;
        debugPrint('المستخدم غير مسجل الدخول');
      }
    } catch (e) {
      debugPrint('خطأ في التحقق من حالة المصادقة: $e');
      _isLoggedIn = false;
    }
    
    _setLoading(false);
  }

  // تسجيل مستخدم جديد
  Future<Map<String, dynamic>> register({
    required String username,
    required String email,
    required String password,
    required String fullName,
  }) async {
    _setLoading(true);
    
    try {
      final result = await _authService.register(
        username: username,
        email: email,
        password: password,
        fullName: fullName,
      );

      if (result['success']) {
        // تسجيل الدخول تلقائياً بعد التسجيل
        final loginResult = await _authService.login(
          usernameOrEmail: username,
          password: password,
        );

        if (loginResult['success']) {
          _currentUser = loginResult['user'];
          _isLoggedIn = true;
          debugPrint('تم تسجيل الدخول تلقائياً بعد التسجيل');
        }
      }

      _setLoading(false);
      return result;
    } catch (e) {
      _setLoading(false);
      debugPrint('خطأ في التسجيل: $e');
      return {
        'success': false,
        'message': 'حدث خطأ أثناء التسجيل'
      };
    }
  }

  // تسجيل الدخول
  Future<Map<String, dynamic>> login({
    required String usernameOrEmail,
    required String password,
  }) async {
    _setLoading(true);
    
    try {
      final result = await _authService.login(
        usernameOrEmail: usernameOrEmail,
        password: password,
      );

      if (result['success']) {
        _currentUser = result['user'];
        _isLoggedIn = true;
        debugPrint('تم تسجيل الدخول بنجاح: ${_currentUser?.username}');
      }

      _setLoading(false);
      return result;
    } catch (e) {
      _setLoading(false);
      debugPrint('خطأ في تسجيل الدخول: $e');
      return {
        'success': false,
        'message': 'حدث خطأ أثناء تسجيل الدخول'
      };
    }
  }

  // تسجيل الخروج
  Future<bool> logout() async {
    _setLoading(true);
    
    try {
      final success = await _authService.logout();
      if (success) {
        _currentUser = null;
        _isLoggedIn = false;
        debugPrint('تم تسجيل الخروج بنجاح');
      }
      
      _setLoading(false);
      return success;
    } catch (e) {
      _setLoading(false);
      debugPrint('خطأ في تسجيل الخروج: $e');
      return false;
    }
  }

  // تحديث الملف الشخصي
  Future<Map<String, dynamic>> updateProfile({
    required String fullName,
    String? profileImagePath,
  }) async {
    _setLoading(true);
    
    try {
      final result = await _authService.updateProfile(
        fullName: fullName,
        profileImagePath: profileImagePath,
      );

      if (result['success']) {
        _currentUser = result['user'];
        debugPrint('تم تحديث الملف الشخصي بنجاح');
      }

      _setLoading(false);
      return result;
    } catch (e) {
      _setLoading(false);
      debugPrint('خطأ في تحديث الملف الشخصي: $e');
      return {
        'success': false,
        'message': 'حدث خطأ أثناء تحديث الملف الشخصي'
      };
    }
  }

  // تغيير كلمة المرور
  Future<Map<String, dynamic>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    _setLoading(true);
    
    try {
      final result = await _authService.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );

      _setLoading(false);
      return result;
    } catch (e) {
      _setLoading(false);
      debugPrint('خطأ في تغيير كلمة المرور: $e');
      return {
        'success': false,
        'message': 'حدث خطأ أثناء تغيير كلمة المرور'
      };
    }
  }

  // إعادة تحميل بيانات المستخدم الحالي
  Future<void> refreshCurrentUser() async {
    try {
      final user = await _authService.getCurrentUser();
      if (user != null) {
        _currentUser = user;
        notifyListeners();
        debugPrint('تم تحديث بيانات المستخدم الحالي');
      }
    } catch (e) {
      debugPrint('خطأ في تحديث بيانات المستخدم: $e');
    }
  }

  // تعيين حالة التحميل
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  // التحقق من صحة البيانات
  static String? validateUsername(String? username) {
    if (username == null || username.trim().isEmpty) {
      return 'اسم المستخدم مطلوب';
    }
    if (username.trim().length < 3) {
      return 'اسم المستخدم يجب أن يكون 3 أحرف على الأقل';
    }
    if (username.trim().length > 20) {
      return 'اسم المستخدم يجب أن يكون 20 حرف على الأكثر';
    }
    if (!RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(username.trim())) {
      return 'اسم المستخدم يجب أن يحتوي على أحرف وأرقام و _ فقط';
    }
    return null;
  }

  static String? validateEmail(String? email) {
    if (email == null || email.trim().isEmpty) {
      return 'البريد الإلكتروني مطلوب';
    }
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email.trim())) {
      return 'البريد الإلكتروني غير صحيح';
    }
    return null;
  }

  static String? validatePassword(String? password) {
    if (password == null || password.isEmpty) {
      return 'كلمة المرور مطلوبة';
    }
    if (password.length < 6) {
      return 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';
    }
    if (password.length > 50) {
      return 'كلمة المرور يجب أن تكون 50 حرف على الأكثر';
    }
    return null;
  }

  static String? validateFullName(String? fullName) {
    if (fullName == null || fullName.trim().isEmpty) {
      return 'الاسم الكامل مطلوب';
    }
    if (fullName.trim().length < 2) {
      return 'الاسم الكامل يجب أن يكون حرفين على الأقل';
    }
    if (fullName.trim().length > 50) {
      return 'الاسم الكامل يجب أن يكون 50 حرف على الأكثر';
    }
    return null;
  }
}
