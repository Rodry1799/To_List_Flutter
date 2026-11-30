import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

class AuthController extends GetxController {
  static const String _isLoggedInKey = 'is_logged_in';
  static const String _userNameKey = 'user_name';
  static const String _userEmailKey = 'user_email';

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

      debugPrint('تم تحميل حالة المصادقة: ${isLoggedIn.value}');
    } catch (e) {
      debugPrint('خطأ في تحميل حالة المصادقة: $e');
      isLoggedIn.value = false;
    } finally {
      isLoading.value = false;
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

      // Simulate API call delay
      await Future.delayed(const Duration(seconds: 2));

      // Simple validation (replace with real authentication)
      if (email.isNotEmpty && password.length >= 6) {
        // Save authentication state
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool(_isLoggedInKey, true);
        await prefs.setString(_userEmailKey, email);
        await prefs.setString(_userNameKey, name ?? email.split('@')[0]);

        // Update reactive variables
        isLoggedIn.value = true;
        userEmail.value = email;
        userName.value = name ?? email.split('@')[0];

        // Create and set current user
        currentUser.value = User(
          username: userName.value,
          email: email,
          password: password, // في التطبيق الحقيقي، لا نحفظ كلمة المرور
          fullName: name ?? userName.value,
        );

        debugPrint('تم تسجيل الدخول بنجاح: $email');

        // Show success message
        Get.snackbar(
          'نجح تسجيل الدخول',
          'مرحباً ${userName.value}!',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 3),
          margin: const EdgeInsets.all(16),
          borderRadius: 10,
        );

        return true;
      } else {
        // Show error message
        Get.snackbar(
          'خطأ في تسجيل الدخول',
          'يرجى التحقق من البريد الإلكتروني وكلمة المرور',
          backgroundColor: Colors.red,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 3),
          margin: const EdgeInsets.all(16),
          borderRadius: 10,
        );
        return false;
      }
    } catch (e) {
      debugPrint('خطأ في تسجيل الدخول: $e');
      Get.snackbar(
        'خطأ',
        'حدث خطأ أثناء تسجيل الدخول',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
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
        // Save authentication state
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool(_isLoggedInKey, true);
        await prefs.setString(_userNameKey, name);
        await prefs.setString(_userEmailKey, email);

        // Update reactive variables
        isLoggedIn.value = true;
        userName.value = name;
        userEmail.value = email;

        debugPrint('تم إنشاء الحساب بنجاح: $email');

        // Show success message
        Get.snackbar(
          'تم إنشاء الحساب',
          'مرحباً $name! تم إنشاء حسابك بنجاح',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 3),
          margin: const EdgeInsets.all(16),
          borderRadius: 10,
        );

        return true;
      } else {
        // Show error message
        Get.snackbar(
          'خطأ في إنشاء الحساب',
          'يرجى ملء جميع الحقول بشكل صحيح',
          backgroundColor: Colors.red,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 3),
          margin: const EdgeInsets.all(16),
          borderRadius: 10,
        );
        return false;
      }
    } catch (e) {
      debugPrint('خطأ في إنشاء الحساب: $e');
      Get.snackbar(
        'خطأ',
        'حدث خطأ أثناء إنشاء الحساب',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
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

      // Update reactive variables
      isLoggedIn.value = false;
      userName.value = '';
      userEmail.value = '';
      currentUser.value = null;

      debugPrint('تم تسجيل الخروج بنجاح');

      // Show success message
      Get.snackbar(
        'تم تسجيل الخروج',
        'تم تسجيل خروجك بنجاح',
        backgroundColor: Colors.orange,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
        margin: const EdgeInsets.all(16),
        borderRadius: 10,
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
      Get.snackbar(
        'تم إرسال رابط إعادة التعيين',
        'تحقق من بريدك الإلكتروني لإعادة تعيين كلمة المرور',
        backgroundColor: Colors.blue,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 4),
        margin: const EdgeInsets.all(16),
        borderRadius: 10,
      );

      return true;
    } catch (e) {
      debugPrint('خطأ في إعادة تعيين كلمة المرور: $e');
      Get.snackbar(
        'خطأ',
        'حدث خطأ أثناء إرسال رابط إعادة التعيين',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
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

      debugPrint('تم تحديث اسم المستخدم بنجاح');

      Get.snackbar(
        'تم التحديث',
        'تم تحديث اسم المستخدم بنجاح',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
        margin: const EdgeInsets.all(16),
        borderRadius: 10,
      );

      return true;
    } catch (e) {
      debugPrint('خطأ في تحديث اسم المستخدم: $e');

      Get.snackbar(
        'خطأ',
        'فشل في تحديث اسم المستخدم',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
        margin: const EdgeInsets.all(16),
        borderRadius: 10,
      );

      return false;
    } finally {
      isLoading.value = false;
    }
  }
}
