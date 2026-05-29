import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/user_data_manager.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationSettingsScreen extends StatelessWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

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
        title: Text(
          'Notification Settings',
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: UserDataManager.userStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          Map<String, dynamic> settings = {};
          if (snapshot.hasData && snapshot.data!.exists) {
            var data = snapshot.data!.data() as Map<String, dynamic>;
            settings = data['settings'] ?? {};
          }

          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              _buildSwitchItem(
                context,
                'Push Notifications',
                'Receive alerts on your device',
                settings['push'] ?? false,
                'push',
              ),
              _buildDivider(context),
              _buildSwitchItem(
                context,
                'Email Notifications',
                'Receive updates via email',
                settings['email'] ?? false,
                'email',
              ),
              _buildDivider(context),
              _buildSwitchItem(
                context,
                'Promotional Offers',
                'Get notified about sales and deals',
                settings['promo'] ?? false,
                'promo',
              ),
              _buildDivider(context),
              _buildSwitchItem(
                context,
                'Order Updates',
                'Track your orders in real-time',
                settings['order'] ?? false,
                'order',
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSwitchItem(
    BuildContext context,
    String title,
    String subtitle,
    bool value,
    String key,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: SwitchListTile(
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: isDark ? Colors.white : Colors.black,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            color: isDark ? Colors.white38 : Colors.grey,
            fontSize: 13,
          ),
        ),
        value: value,
        activeThumbColor: AppColors.primary,
        contentPadding: EdgeInsets.zero,
        onChanged: (bool newValue) {
          UserDataManager.updateNotificationSetting(key, newValue);
          ScaffoldMessenger.of(context).clearSnackBars();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                newValue ? '$title enabled!' : '$title disabled!',
                style: const TextStyle(color: Colors.white),
              ),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              backgroundColor: AppColors.primary,
              duration: const Duration(seconds: 1),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDivider(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Divider(
      height: 1,
      color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.05),
    );
  }
}
