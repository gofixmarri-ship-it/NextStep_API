import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../routes/app_router.dart';
import '../../widgets/app_shell.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    return AppShell(
      currentIndex: 4,
      child: Scaffold(
        appBar: AppBar(title: const Text('Profile')),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 48,
                    backgroundImage: user?.profileImage == null ? null : CachedNetworkImageProvider(user!.profileImage!),
                    child: user?.profileImage == null ? const Icon(Icons.person_rounded, size: 52) : null,
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: IconButton.filled(
                      onPressed: () => ImagePicker().pickImage(source: ImageSource.gallery),
                      icon: const Icon(Icons.camera_alt_rounded),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Center(child: Text(user?.name ?? 'NextStep user', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900))),
            Center(child: Text(user?.email ?? user?.phone ?? '')),
            const SizedBox(height: 24),
            Card(child: ListTile(leading: const Icon(Icons.monitor_heart_rounded), title: const Text('Health profile'), onTap: () => Navigator.pushNamed(context, AppRoute.health))),
            Card(child: ListTile(leading: const Icon(Icons.directions_walk_rounded), title: const Text('Step tracker'), onTap: () => Navigator.pushNamed(context, AppRoute.steps))),
            Card(child: ListTile(leading: const Icon(Icons.emoji_events_rounded), title: const Text('Goals'), onTap: () => Navigator.pushNamed(context, AppRoute.goals))),
            Card(child: ListTile(leading: const Icon(Icons.settings_rounded), title: const Text('Settings'), onTap: () => Navigator.pushNamed(context, AppRoute.settings))),
            const SizedBox(height: 18),
            OutlinedButton.icon(
              onPressed: () async {
                await auth.logout();
                if (context.mounted) Navigator.pushNamedAndRemoveUntil(context, AppRoute.login, (_) => false);
              },
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Logout'),
            ),
          ],
        ),
      ),
    );
  }
}
