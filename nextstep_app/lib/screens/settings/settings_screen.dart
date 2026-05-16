import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/settings_provider.dart';
import '../../routes/app_router.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          SwitchListTile(
            value: settings.darkMode,
            title: const Text('Dark mode'),
            secondary: const Icon(Icons.dark_mode_rounded),
            onChanged: settings.setDarkMode,
          ),
          SwitchListTile(
            value: settings.notifications,
            title: const Text('Notifications'),
            subtitle: const Text('Local alarms and reminders'),
            secondary: const Icon(Icons.notifications_active_rounded),
            onChanged: settings.setNotifications,
          ),
          ListTile(
            leading: const Icon(Icons.straighten_rounded),
            title: const Text('Units'),
            subtitle: const Text('Metric'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.fingerprint_rounded),
            title: const Text('Biometric login'),
            subtitle: const Text('Ready for local_auth integration'),
            trailing: Switch(value: false, onChanged: (_) {}),
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: () async {
              await context.read<AuthProvider>().logout();
              if (context.mounted) Navigator.pushNamedAndRemoveUntil(context, AppRoute.login, (_) => false);
            },
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}
