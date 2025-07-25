# نظام تبديل اللغة في تطبيق To-List

## الميزات المضافة

### 1. دعم اللغتين العربية والإنجليزية
- اللغة الافتراضية: العربية
- إمكانية التبديل بين العربية والإنجليزية
- حفظ اختيار اللغة في التخزين المحلي

### 2. الملفات المضافة

#### `lib/providers/language_provider.dart`
- إدارة حالة اللغة الحالية
- حفظ واسترجاع اختيار اللغة
- دوال للتبديل بين اللغات

#### `lib/l10n/app_localizations.dart`
- ملف الترجمة الرئيسي
- يحتوي على جميع النصوص باللغتين
- دعم للنصوص الخاصة بالإعدادات والمهام والملف الشخصي

### 3. التحديثات على الملفات الموجودة

#### `lib/main.dart`
- إضافة `MultiProvider` لدعم `LanguageProvider`
- إضافة `localizationsDelegates` و `supportedLocales`
- دعم `Consumer2` للاستماع لتغييرات اللغة والثيم

#### `lib/screens/setting/settings_screen.dart`
- تحديث جميع النصوص لاستخدام نظام الترجمة
- إضافة حوار اختيار اللغة
- عرض اللغة الحالية في الإعدادات

#### `lib/screens/home_screen.dart`
- ربط زر الإعدادات بشاشة الإعدادات الفعلية

#### `pubspec.yaml`
- إضافة `flutter_localizations`
- تحديث إصدار `intl` للتوافق

## كيفية الاستخدام

### 1. الوصول إلى الإعدادات
1. افتح التطبيق
2. اضغط على أيقونة القائمة (☰)
3. اختر "الإعدادات"

### 2. تغيير اللغة
1. في شاشة الإعدادات، اضغط على "اللغة"
2. ستظهر نافذة اختيار اللغة
3. اختر اللغة المرغوبة (العربية أو الإنجليزية)
4. سيتم تطبيق التغيير فوراً

### 3. للمطورين - إضافة نصوص جديدة

#### في `app_localizations.dart`:
```dart
String get newText => locale.languageCode == 'ar' ? 'النص العربي' : 'English Text';
```

#### في الشاشات:
```dart
final localizations = AppLocalizations.of(context)!;
Text(localizations.newText)
```

## النصوص المدعومة حالياً

### الإعدادات
- الإعدادات / Settings
- المظهر / Appearance  
- الوضع المظلم / Dark Mode
- اللغة / Language
- حجم الخط / Font Size
- لون التطبيق / App Color
- حول والدعم / About & Support
- الدعم / Support
- الشروط والأحكام / Terms & Conditions
- سياسة الخصوصية / Privacy Policy
- إصدار التطبيق / App Version

### المهام
- المهام / Tasks
- إنشاء مهمة / Create Task
- عنوان المهمة / Task Title
- وصف المهمة / Task Description
- الأولوية / Priority
- تاريخ الاستحقاق / Due Date
- مكتملة / Completed
- معلقة / Pending
- قيد التنفيذ / In Progress

### الملف الشخصي
- تعديل الملف الشخصي / Edit Profile
- تغيير كلمة المرور / Change Password
- تفعيل الموقع / Enable Location
- الإشعارات / Notifications
- المساعدة / Help
- تسجيل الخروج / Logout

### عام
- إلغاء / Cancel
- تأكيد / Confirm
- حفظ / Save
- متوسط / Medium

## ملاحظات مهمة

1. **الاتجاه**: التطبيق يدعم الاتجاه من اليمين لليسار (RTL) للعربية تلقائياً
2. **التخزين**: يتم حفظ اختيار اللغة في `SharedPreferences`
3. **الأداء**: تغيير اللغة يحدث فوراً دون الحاجة لإعادة تشغيل التطبيق
4. **التوسع**: يمكن إضافة لغات جديدة بسهولة عبر تحديث `supportedLocales` و `app_localizations.dart`

## المتطلبات

- Flutter SDK
- `flutter_localizations` package
- `shared_preferences` package
- `provider` package

## الاختبار

لاختبار نظام الترجمة:
1. شغل التطبيق
2. انتقل إلى الإعدادات
3. غير اللغة وتأكد من تحديث جميع النصوص
4. أعد تشغيل التطبيق وتأكد من حفظ اختيار اللغة
