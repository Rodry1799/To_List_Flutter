import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:to_list/controllers/color_controller.dart';
import 'package:to_list/controllers/language_controller.dart';
import 'package:to_list/l10n/app_localizations.dart';
import 'package:to_list/screens/profile/support_page.dart';
import 'package:to_list/screens/setting/color_picker_screen.dart';
import 'package:to_list/screens/profile/terms_and_conditions_page.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final colorController = Get.find<ColorController>();
    final languageController = Get.find<LanguageController>();

    return Obx(() {
      return Scaffold(
        appBar: AppBar(
          title: Text(AppLocalizations.of(context)!.settings),
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, size: 20),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          children: [
            _buildSectionTitle(AppLocalizations.of(context)!.appearance),
            _buildSettingsTile(
              icon: Icons.dark_mode_outlined,
              iconColor: colorController.primaryColor.value,
              title: AppLocalizations.of(context)!.darkMode,
              trailing: Switch(
                value: Get.isDarkMode,
                onChanged: (value) {
                  Get.changeThemeMode(value ? ThemeMode.dark : ThemeMode.light);
                },
                activeThumbColor: Theme.of(context).primaryColor,
              ),
            ),
            _buildSettingsTile(
              icon: Icons.language,
              iconColor: colorController.primaryColor.value,
              title: AppLocalizations.of(context)!.language,
              subtitle: languageController.currentLanguage,
              onTap: () => _showLanguageDialog(
                context,
                languageController,
                AppLocalizations.of(context)!,
              ),
            ),
            _buildSettingsTile(
              icon: Icons.color_lens_outlined,
              iconColor: colorController.primaryColor.value,
              title: AppLocalizations.of(context)!.appColor,
              subtitle: colorController.selectedColorName.value,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ColorPickerScreen(),
                  ),
                );
              },
            ),
            const Divider(height: 40),
            _buildSectionTitle(AppLocalizations.of(context)!.aboutSupport),
            _buildSettingsTile(
              icon: Icons.support_agent,
              iconColor: Colors.teal,
              title: AppLocalizations.of(context)!.support,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const SupportPage()),
                );
              },
            ),
            _buildSettingsTile(
              icon: Icons.gavel,
              iconColor: Colors.indigo,
              title: AppLocalizations.of(context)!.termsConditions,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const TermsAndConditionsPage(),
                  ),
                );
              },
            ),
            _buildSettingsTile(
              icon: Icons.privacy_tip,
              iconColor: Colors.purple,
              title: AppLocalizations.of(context)!.privacyPolicy,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const PrivacyPolicyPage(),
                  ),
                );
              },
            ),
            _buildSettingsTile(
              icon: Icons.info_outline,
              iconColor: Colors.grey,
              title: AppLocalizations.of(context)!.appVersion,
              subtitle: 'v1.0.0',
            ),
            const SizedBox(height: 40),
            Center(
              child: Text(
                '© ${DateTime.now().year} To-List App. ${AppLocalizations.of(context)!.allRightsReserved}.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, left: 8.0, top: 16.0),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          color: Theme.of(context).primaryColor,
          fontWeight: FontWeight.bold,
          fontSize: 12,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    String? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: iconColor),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      subtitle: subtitle != null ? Text(subtitle) : null,
      trailing:
          trailing ??
          (onTap != null
              ? const Icon(Icons.arrow_forward_ios, size: 16)
              : null),
      onTap: onTap,
    );
  }

  void _showLanguageDialog(
    BuildContext context,
    LanguageController languageController,
    AppLocalizations localizations,
  ) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(localizations.selectLanguage),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.language, color: Colors.green),
                title: Text(localizations.arabic),
                trailing: languageController.isArabic
                    ? const Icon(Icons.check, color: Colors.green)
                    : null,
                onTap: () {
                  languageController.changeLanguage('ar');
                  Navigator.of(context).pop();
                },
              ),
              ListTile(
                leading: const Icon(Icons.language, color: Colors.blue),
                title: Text(localizations.english),
                trailing: languageController.isEnglish
                    ? const Icon(Icons.check, color: Colors.green)
                    : null,
                onTap: () {
                  languageController.changeLanguage('en');
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(localizations.cancel),
            ),
          ],
        );
      },
    );
  }
}
