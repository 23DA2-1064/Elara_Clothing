import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:local_auth/local_auth.dart';
import '../core/app_colors.dart';

import '../core/settings_manager.dart';
import 'personal_information_screen.dart';
import 'package:easy_localization/easy_localization.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;

  final List<Map<String, dynamic>> _languages = [
    {'name': 'English (UK)', 'code': 'en', 'country': 'UK'},
    {'name': 'Spanish', 'code': 'es', 'country': 'ES'},
    {'name': 'Sinhala', 'code': 'si', 'country': 'LK'},
    {'name': 'Tamil', 'code': 'ta', 'country': 'LK'},
    {'name': 'Arabic', 'code': 'ar', 'country': 'SA'},
  ];

  String _getLanguageName(Locale locale) {
    return _languages.firstWhere(
      (l) => l['code'] == locale.languageCode,
      orElse: () => _languages.first,
    )['name'];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return StreamBuilder<SettingsState>(
      stream: SettingsManager.settingsStream,
      initialData: SettingsManager.currentState,
      builder: (context, snapshot) {
        final settings = snapshot.data!;

        return Scaffold(
          backgroundColor: theme.scaffoldBackgroundColor,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: Icon(
                Icons.arrow_back,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
            centerTitle: true,
            title: Text(
              'settings'.tr(),
              style: TextStyle(
                color: isDark ? Colors.white : Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 24),
                _buildSectionHeader('account'.tr()),
                _buildSettingsItem(
                  context,
                  icon: Icons.person_outline,
                  title: 'personal_info'.tr(),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const PersonalInformationScreen(),
                    ),
                  ),
                ),
                _buildSettingsItem(
                  context,
                  icon: Icons.security_outlined,
                  title: 'security'.tr(),
                  onTap: () => _showSupportDialog(
                    context,
                    'security'.tr(),
                    'Your security is our priority. We use industry-standard encryption to protect your data and transactions. Your account is protected by multi-factor authentication and our systems are monitored 24/7 to prevent unauthorized access.',
                  ),
                ),
                _buildSettingsToggle(
                  context,
                  icon: Icons.notifications_none_outlined,
                  title: 'notifications'.tr(),
                  value: _notificationsEnabled,
                  onChanged: (val) {
                    setState(() => _notificationsEnabled = val);
                    _showSuccessSnackBar(context, 'notifications'.tr(), val);
                  },
                ),
                _buildSettingsToggle(
                  context,
                  icon: Icons.fingerprint_outlined,
                  title: 'biometrics'.tr(),
                  value: settings.isBiometricsEnabled,
                  onChanged: (val) async {
                    if (kIsWeb) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Biometrics are only supported on physical Android/iOS devices.')),
                      );
                      return;
                    }
                    if (val) {
                      final LocalAuthentication auth = LocalAuthentication();
                      try {
                        final bool canAuthenticateWithBiometrics = await auth.canCheckBiometrics;
                        final bool canAuthenticate = canAuthenticateWithBiometrics || await auth.isDeviceSupported();
                        
                        if (canAuthenticate) {
                          final bool didAuthenticate = await auth.authenticate(
                            localizedReason: 'Please authenticate to enable biometrics',
                            options: const AuthenticationOptions(
                              stickyAuth: true,
                              biometricOnly: true,
                            ),
                          );
                          if (didAuthenticate) {
                            SettingsManager.setBiometricsEnabled(true);
                            if (context.mounted) {
                              _showSuccessSnackBar(context, 'biometrics'.tr(), true);
                            }
                          }
                        } else {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Biometrics not available on this device')),
                            );
                          }
                        }
                      } catch (e) {
                        if (context.mounted) {
                          String message = 'Error: ${e.toString()}';
                          if (e.toString().contains('MissingPluginException')) {
                            message = 'Security initialization failed. Please STOP the app and RUN it again (do not just hot restart).';
                          }
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(message)),
                          );
                        }
                      }
                    } else {
                      SettingsManager.setBiometricsEnabled(false);
                      _showSuccessSnackBar(context, 'biometrics'.tr(), false);
                    }
                  },
                ),

                const SizedBox(height: 32),
                _buildSectionHeader('app_settings'.tr()),
                _buildSettingsToggle(
                  context,
                  icon: Icons.dark_mode_outlined,
                  title: 'dark_mode'.tr(),
                  value: settings.themeMode == ThemeMode.dark,
                  onChanged: (val) {
                    SettingsManager.setThemeMode(
                      val ? ThemeMode.dark : ThemeMode.light,
                    );
                    _showSuccessSnackBar(context, 'dark_mode'.tr(), val);
                  },
                ),
                _buildSettingsItem(
                  context,
                  icon: Icons.language_outlined,
                  title: 'language'.tr(),
                  trailing: Text(
                    _getLanguageName(context.locale),
                    style: const TextStyle(color: Colors.grey),
                  ),
                  onTap: () => _showLanguageSelector(context),
                ),

                const SizedBox(height: 32),
                _buildSectionHeader('support'.tr()),
                _buildSettingsItem(
                  context,
                  icon: Icons.privacy_tip_outlined,
                  title: 'privacy_policy'.tr(),
                  onTap: () => _showSupportDialog(
                    context,
                    'privacy_policy'.tr(),
                    'At Elara Clothing, we take your privacy seriously. This policy describes how we collect, use, and protect your personal information. \n\n1. Information Collection: We collect information you provide when creating an account, such as your name, email, and address.\n\n2. Use of Information: We use your data to process orders, provide customer support, and improve your shopping experience.\n\n3. Data Security: We implement robust security measures to protect against unauthorized access or disclosure.',
                  ),
                ),
                _buildSettingsItem(
                  context,
                  icon: Icons.description_outlined,
                  title: 'terms_service'.tr(),
                  onTap: () => _showSupportDialog(
                    context,
                    'terms_service'.tr(),
                    'By using the Elara Clothing app, you agree to the following terms:\n\n1. Use of Service: You must be at least 18 years old to use this service.\n\n2. Orders and Payments: All orders are subject to availability and confirmation of the order price.\n\n3. Intellectual Property: The content, branding, and designs in this app are the property of Elara Clothing.',
                  ),
                ),
                _buildSettingsItem(
                  context,
                  icon: Icons.info_outline,
                  title: 'about_app'.tr(),
                  onTap: () => _showSupportDialog(
                    context,
                    'about_app'.tr(),
                    'Elara Clothing is a premium fashion destination for modern styles. We believe in quality, elegance, and providing a seamless shopping experience for our customers. \n\nVersion: 1.0.0\nDeveloped by: Elara Dev Team\n© 2026 Elara Clothing.',
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showLanguageSelector(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'language'.tr(),
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
            const SizedBox(height: 16),
            ..._languages.map((lang) {
              final isSelected =
                  context.locale.languageCode ==
                  lang['code'];
              return ListTile(
                onTap: () {
                  context.setLocale(Locale(lang['code']));
                  Navigator.pop(context);
                },
                leading: Icon(
                  Icons.language,
                  color: isSelected ? AppColors.primary : Colors.grey,
                ),
                title: Text(
                  lang['name'],
                  style: TextStyle(
                    fontWeight: isSelected
                        ? FontWeight.bold
                        : FontWeight.normal,
                    color: isDark ? Colors.white : Colors.black,
                  ),
                ),
                trailing: isSelected
                    ? const Icon(Icons.check_circle, color: AppColors.primary)
                    : null,
              );
            }),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  void _showSuccessSnackBar(BuildContext context, String feature, bool enabled) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_outline, color: Colors.white),
            const SizedBox(width: 12),
            Text(
              '$feature ${enabled ? 'enabled' : 'disabled'} successfully!',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.primary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(24),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showSupportDialog(BuildContext context, String title, String content) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.75,
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  content,
                  style: TextStyle(
                    fontSize: 16,
                    height: 1.6,
                    color: isDark ? Colors.white70 : Colors.black87,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }


  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        title,
        style: const TextStyle(
          color: AppColors.primary,
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
    );
  }

  Widget _buildSettingsItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    Widget? trailing,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return ListTile(
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        icon,
        color: isDark ? Colors.white70 : Colors.black,
        size: 24,
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: isDark ? Colors.white : Colors.black,
        ),
      ),
      trailing: trailing ?? const Icon(Icons.chevron_right, color: Colors.grey),
    );
  }

  Widget _buildSettingsToggle(
    BuildContext context, {
    required IconData icon,
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        icon,
        color: isDark ? Colors.white70 : Colors.black,
        size: 24,
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: isDark ? Colors.white : Colors.black,
        ),
      ),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeThumbColor: AppColors.primary,
      ),
    );
  }
}
