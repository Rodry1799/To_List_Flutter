import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:to_list/controllers/auth_controller.dart';
import 'package:to_list/controllers/color_controller.dart';
import 'package:to_list/controllers/profile_controller.dart';
import 'package:to_list/l10n/app_localizations.dart';
import 'package:to_list/screens/setting/settings_screen.dart';
import 'package:to_list/screens/profile/support_page.dart';
import 'package:to_list/screens/profile/edit_profile_screen.dart';
import 'package:to_list/screens/profile/change_password_screen.dart';
import 'package:to_list/screens/auth/login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    // تحديث البيانات عند فتح الصفحة
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final profileController = Get.find<ProfileController>();
      profileController.loadUserStats();
    });
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final authController = Get.find<AuthController>();
    final colorController = Get.find<ColorController>();
    final profileController = Get.find<ProfileController>();

    return Obx(() {
      return SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 20),

            // Profile Picture
            Stack(
              children: [
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Theme.of(context).primaryColor,
                      width: 3,
                    ),
                  ),
                  child: CircleAvatar(
                    radius: 57,
                    backgroundColor: colorController.primaryColor.value
                        .withValues(alpha: 0.1),
                    child: Icon(
                      Icons.person,
                      size: 50,
                      color: colorController.primaryColor.value,
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const EditProfileScreen(),
                        ),
                      );
                    },
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: colorController.selectedGradient,
                        ),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Theme.of(context).scaffoldBackgroundColor,
                          width: 3,
                        ),
                      ),
                      child: const Icon(
                        Icons.edit,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Name
            Text(
              authController.userName.value.isNotEmpty
                  ? authController.userName.value
                  : 'مستخدم',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 20),

            // إحصائيات المستخدم
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: colorController.selectedGradient
                      .map((color) => color.withValues(alpha: 0.1))
                      .toList(),
                ),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: colorController.primaryColor.value.withValues(
                    alpha: 0.2,
                  ),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStatItem(
                    'المهام المكتملة',
                    '${profileController.completedTasksCount.value}',
                    Icons.check_circle,
                  ),
                  _buildStatItem(
                    'المهام المعلقة',
                    '${profileController.pendingTasksCount.value}',
                    Icons.pending,
                  ),
                  _buildStatItem(
                    'الإنجازات',
                    '${profileController.achievementsCount.value}',
                    Icons.star,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 15),

            // شريط التقدم
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'معدل الإنجاز',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[800],
                        ),
                      ),
                      Row(
                        children: [
                          Text(
                            '${profileController.completionRate.toStringAsFixed(1)}%',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: colorController.primaryColor.value,
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: () {
                              profileController.loadUserStats();
                              Get.snackbar(
                                'تم التحديث',
                                'تم تحديث الإحصائيات بنجاح',
                                backgroundColor:
                                    colorController.primaryColor.value,
                                colorText: Colors.white,
                                duration: const Duration(seconds: 1),
                              );
                            },
                            child: Icon(
                              Icons.refresh,
                              size: 20,
                              color: colorController.primaryColor.value,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  LinearProgressIndicator(
                    value: profileController.completionRate / 100,
                    backgroundColor: Colors.grey[200],
                    valueColor: AlwaysStoppedAnimation<Color>(
                      colorController.primaryColor.value,
                    ),
                    minHeight: 8,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    profileController.motivationalMessage,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // Email
            Text(
              authController.userEmail.value.isNotEmpty
                  ? authController.userEmail.value
                  : 'user@example.com',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
            ),

            const SizedBox(height: 40),

            // Menu Items
            _buildMenuItem(
              context: context,
              icon: Icons.edit,
              title: localizations.editProfile,
              iconColor: const Color(0xFF00BCD4),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const EditProfileScreen(),
                  ),
                );
              },
            ),

            _buildMenuItem(
              context: context,
              icon: Icons.lock,
              title: localizations.changePassword,
              iconColor: const Color(0xFF4CAF50),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ChangePasswordScreen(),
                  ),
                );
              },
            ),

            _buildMenuItem(
              context: context,
              icon: Icons.location_on,
              title: 'تفعيل الموقع',
              iconColor: const Color(0xFF2196F3),
              hasSwitch: true,
              switchValue: false,
              onTap: () {},
            ),

            _buildMenuItem(
              context: context,
              icon: Icons.email,
              title: 'إشعارات البريد الإلكتروني',
              iconColor: const Color(0xFFFF9800),
              hasSwitch: true,
              switchValue: true,
              onTap: () {},
            ),

            _buildMenuItem(
              context: context,
              icon: Icons.support_agent,
              title: 'الدعم الفني',
              iconColor: const Color(0xFF009688),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const SupportPage()),
                );
              },
            ),

            _buildMenuItem(
              context: context,
              icon: Icons.settings,
              title: 'الإعدادات',
              iconColor: const Color(0xFFFF5722),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SettingsScreen(),
                  ),
                );
              },
            ),

            _buildMenuItem(
              context: context,
              icon: Icons.logout,
              title: 'تسجيل الخروج',
              iconColor: const Color(0xFFF44336),
              onTap: () => _showLogoutDialog(context, authController),
            ),
          ],
        ),
      );
    });
  }

  void _showLogoutDialog(BuildContext context, AuthController authController) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(Icons.logout, color: Colors.red[600], size: 28),
              const SizedBox(width: 12),
              const Text(
                'تسجيل الخروج',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: const Text(
            'هل أنت متأكد من أنك تريد تسجيل الخروج من التطبيق؟',
            style: TextStyle(fontSize: 16),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'إلغاء',
                style: TextStyle(color: Colors.grey[600], fontSize: 16),
              ),
            ),
            ElevatedButton(
              onPressed: () => _performLogout(context, authController),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red[600],
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('تسجيل الخروج', style: TextStyle(fontSize: 16)),
            ),
          ],
        );
      },
    );
  }

  void _performLogout(
    BuildContext context,
    AuthController authController,
  ) async {
    // إغلاق حوار التأكيد
    final navigator = Navigator.of(context);
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    navigator.pop();

    try {
      // تسجيل الخروج باستخدام AuthController
      await authController.logout();
      // العودة لشاشة تسجيل الدخول
      navigator.pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (route) => false,
      );

      // إظهار رسالة تأكيد
      scaffoldMessenger.showSnackBar(
        SnackBar(
          content: const Text('تم تسجيل الخروج بنجاح'),
          backgroundColor: Colors.green[600],
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      scaffoldMessenger.showSnackBar(
        const SnackBar(
          content: Text('فشل في تسجيل الخروج'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildStatItem(String title, String value, IconData icon) {
    final colorController = Get.find<ColorController>();

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: colorController.primaryColor.value.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: colorController.primaryColor.value,
            size: 24,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildMenuItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required Color iconColor,
    bool hasSwitch = false,
    bool switchValue = false,
    required VoidCallback onTap,
  }) {
    return Container(
      // أو Card لعرض أفضل
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: Theme.of(context).brightness == Brightness.light
            ? [
                BoxShadow(
                  color: Colors.grey.withValues(alpha: 0.08),
                  spreadRadius: 1,
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: iconColor, size: 20),
        ),
        title: Text(title, style: Theme.of(context).textTheme.titleMedium),
        trailing: hasSwitch
            ? Switch(
                value: switchValue,
                onChanged: (value) {},
                activeColor: Theme.of(context).primaryColor,
              )
            : Icon(
                Icons.arrow_forward_ios,
                color: Theme.of(
                  context,
                ).iconTheme.color?.withValues(alpha: 0.5),
                size: 16,
              ),
        onTap: onTap,
      ),
    );
  }
}
