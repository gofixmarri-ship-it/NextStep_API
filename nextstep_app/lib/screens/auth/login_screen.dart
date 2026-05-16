import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../routes/app_router.dart';
import '../../widgets/brand_logo.dart';
import '../../widgets/loading_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final login = TextEditingController(text: 'test@example.com');
  final password = TextEditingController(text: 'StrongPass123');

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 28),
            const Center(child: Hero(tag: 'logo', child: BrandLogo(size: 86))),
            const SizedBox(height: 28),
            Text('Welcome back', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            Text('Log in with email or phone number.', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
            const SizedBox(height: 28),
            TextField(controller: login, decoration: const InputDecoration(labelText: 'Email or phone', prefixIcon: Icon(Icons.person_rounded))),
            const SizedBox(height: 14),
            TextField(controller: password, obscureText: true, decoration: const InputDecoration(labelText: 'Password', prefixIcon: Icon(Icons.lock_rounded))),
            if (auth.error != null) Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(auth.error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(onPressed: () => Navigator.pushNamed(context, AppRoute.forgotPassword), child: const Text('Forgot password?')),
            ),
            LoadingButton(
              label: 'Login',
              loading: auth.loading,
              onPressed: () async {
                final ok = await auth.login(login.text.trim(), password.text);
                if (ok && context.mounted) Navigator.pushReplacementNamed(context, AppRoute.dashboard);
              },
            ),
            const SizedBox(height: 14),
            OutlinedButton(
              onPressed: () => Navigator.pushNamed(context, AppRoute.register),
              child: const Text('Create account'),
            ),
          ],
        ),
      ),
    );
  }
}
