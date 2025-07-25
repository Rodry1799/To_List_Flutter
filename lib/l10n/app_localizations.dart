import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static const List<Locale> supportedLocales = [Locale('ar'), Locale('en')];

  // Settings Screen
  String get settings => locale.languageCode == 'ar' ? 'الإعدادات' : 'Settings';
  String get appearance =>
      locale.languageCode == 'ar' ? 'المظهر' : 'Appearance';
  String get darkMode =>
      locale.languageCode == 'ar' ? 'الوضع المظلم' : 'Dark Mode';
  String get language => locale.languageCode == 'ar' ? 'اللغة' : 'Language';
  String get fontSize => locale.languageCode == 'ar' ? 'حجم الخط' : 'Font Size';
  String get appColor =>
      locale.languageCode == 'ar' ? 'لون التطبيق' : 'App Color';
  String get aboutSupport =>
      locale.languageCode == 'ar' ? 'حول والدعم' : 'About & Support';
  String get support => locale.languageCode == 'ar' ? 'الدعم' : 'Support';
  String get termsConditions =>
      locale.languageCode == 'ar' ? 'الشروط والأحكام' : 'Terms & Conditions';
  String get privacyPolicy =>
      locale.languageCode == 'ar' ? 'سياسة الخصوصية' : 'Privacy Policy';
  String get appVersion =>
      locale.languageCode == 'ar' ? 'إصدار التطبيق' : 'App Version';
  String get allRightsReserved => locale.languageCode == 'ar'
      ? 'جميع الحقوق محفوظة'
      : 'All Rights Reserved';

  // Language Options
  String get arabic => locale.languageCode == 'ar' ? 'العربية' : 'Arabic';
  String get english => locale.languageCode == 'ar' ? 'الإنجليزية' : 'English';
  String get selectLanguage =>
      locale.languageCode == 'ar' ? 'اختر اللغة' : 'Select Language';
  String get currentLanguage =>
      locale.languageCode == 'ar' ? 'العربية' : 'English';

  // Common
  String get cancel => locale.languageCode == 'ar' ? 'إلغاء' : 'Cancel';
  String get confirm => locale.languageCode == 'ar' ? 'تأكيد' : 'Confirm';
  String get save => locale.languageCode == 'ar' ? 'حفظ' : 'Save';
  String get medium => locale.languageCode == 'ar' ? 'متوسط' : 'Medium';

  // Profile Screen
  String get editProfile =>
      locale.languageCode == 'ar' ? 'تعديل الملف الشخصي' : 'Edit Profile';
  String get changePassword =>
      locale.languageCode == 'ar' ? 'تغيير كلمة المرور' : 'Change Password';
  String get enableLocation =>
      locale.languageCode == 'ar' ? 'تفعيل الموقع' : 'Enable Location';
  String get notifications =>
      locale.languageCode == 'ar' ? 'الإشعارات' : 'Notifications';
  String get help => locale.languageCode == 'ar' ? 'المساعدة' : 'Help';
  String get logout => locale.languageCode == 'ar' ? 'تسجيل الخروج' : 'Logout';

  // Home Screen
  String get tasks => locale.languageCode == 'ar' ? 'المهام' : 'Tasks';
  String get profile =>
      locale.languageCode == 'ar' ? 'الملف الشخصي' : 'Profile';
  String get progress => locale.languageCode == 'ar' ? 'التقدم' : 'Progress';
  String get statistics =>
      locale.languageCode == 'ar' ? 'الإحصائيات' : 'Statistics';

  // Task related
  String get createTask =>
      locale.languageCode == 'ar' ? 'إنشاء مهمة' : 'Create Task';
  String get taskTitle =>
      locale.languageCode == 'ar' ? 'عنوان المهمة' : 'Task Title';
  String get taskDescription =>
      locale.languageCode == 'ar' ? 'وصف المهمة' : 'Task Description';
  String get priority => locale.languageCode == 'ar' ? 'الأولوية' : 'Priority';
  String get dueDate =>
      locale.languageCode == 'ar' ? 'تاريخ الاستحقاق' : 'Due Date';
  String get completed => locale.languageCode == 'ar' ? 'مكتملة' : 'Completed';
  String get pending => locale.languageCode == 'ar' ? 'معلقة' : 'Pending';
  String get inProgress =>
      locale.languageCode == 'ar' ? 'قيد التنفيذ' : 'In Progress';

  // Favorites
  String get favorites => locale.languageCode == 'ar' ? 'المفضلة' : 'Favorites';
  String get addToFavorites =>
      locale.languageCode == 'ar' ? 'إضافة للمفضلة' : 'Add to Favorites';
  String get removeFromFavorites => locale.languageCode == 'ar'
      ? 'إزالة من المفضلة'
      : 'Remove from Favorites';
  String get noFavorites =>
      locale.languageCode == 'ar' ? 'لا توجد مهام مفضلة' : 'No favorite tasks';
  String get addToFavoritesHint => locale.languageCode == 'ar'
      ? 'اسحب المهام لليمين لإضافتها للمفضلة'
      : 'Swipe tasks right to add them to favorites';
  String get swipeRightToFavorite => locale.languageCode == 'ar'
      ? 'اسحب لليمين للمفضلة'
      : 'Swipe right to favorite';
  String get swipeLeftToDelete => locale.languageCode == 'ar'
      ? 'اسحب لليسار للحذف'
      : 'Swipe left to delete';

  // Authentication
  String get login => locale.languageCode == 'ar' ? 'تسجيل الدخول' : 'Login';
  String get register => locale.languageCode == 'ar' ? 'تسجيل' : 'Register';
  String get username =>
      locale.languageCode == 'ar' ? 'اسم المستخدم' : 'Username';
  String get email =>
      locale.languageCode == 'ar' ? 'البريد الإلكتروني' : 'Email';
  String get password =>
      locale.languageCode == 'ar' ? 'كلمة المرور' : 'Password';
  String get confirmPassword =>
      locale.languageCode == 'ar' ? 'تأكيد كلمة المرور' : 'Confirm Password';
  String get fullName =>
      locale.languageCode == 'ar' ? 'الاسم الكامل' : 'Full Name';
  String get usernameOrEmail => locale.languageCode == 'ar'
      ? 'اسم المستخدم أو البريد الإلكتروني'
      : 'Username or Email';
  String get createAccount =>
      locale.languageCode == 'ar' ? 'إنشاء حساب' : 'Create Account';
  String get dontHaveAccount =>
      locale.languageCode == 'ar' ? 'ليس لديك حساب؟' : "Don't have an account?";
  String get alreadyHaveAccount => locale.languageCode == 'ar'
      ? 'لديك حساب بالفعل؟'
      : 'Already have an account?';
  String get loginSubtitle => locale.languageCode == 'ar'
      ? 'سجل دخولك للوصول إلى مهامك'
      : 'Sign in to access your tasks';
  String get registerSubtitle => locale.languageCode == 'ar'
      ? 'أنشئ حساباً جديداً لبدء إدارة مهامك'
      : 'Create a new account to start managing your tasks';

  // Validation Messages
  String get usernameOrEmailRequired => locale.languageCode == 'ar'
      ? 'اسم المستخدم أو البريد الإلكتروني مطلوب'
      : 'Username or email is required';
  String get passwordRequired => locale.languageCode == 'ar'
      ? 'كلمة المرور مطلوبة'
      : 'Password is required';
  String get confirmPasswordRequired => locale.languageCode == 'ar'
      ? 'تأكيد كلمة المرور مطلوب'
      : 'Confirm password is required';
  String get passwordsDoNotMatch => locale.languageCode == 'ar'
      ? 'كلمات المرور غير متطابقة'
      : 'Passwords do not match';

  // Additional Profile Management
  String get currentPassword =>
      locale.languageCode == 'ar' ? 'كلمة المرور الحالية' : 'Current Password';
  String get newPassword =>
      locale.languageCode == 'ar' ? 'كلمة المرور الجديدة' : 'New Password';
  String get profileUpdated => locale.languageCode == 'ar'
      ? 'تم تحديث الملف الشخصي بنجاح'
      : 'Profile updated successfully';
  String get passwordChanged => locale.languageCode == 'ar'
      ? 'تم تغيير كلمة المرور بنجاح'
      : 'Password changed successfully';
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['ar', 'en'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
