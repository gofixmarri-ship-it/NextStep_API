import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'providers/settings_provider.dart';
import 'routes/app_router.dart';
import 'theme/app_theme.dart';

class NextStepApp extends StatelessWidget {
  const NextStepApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'NextStep',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: settings.themeMode,
      initialRoute: AppRoute.splash,
      onGenerateRoute: AppRouter.onGenerateRoute,
      builder: (context, routeChild) {
        return Consumer<AuthProvider>(
          builder: (context, auth, providerChild) => AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: routeChild ?? const SizedBox.shrink(),
          ),
        );
      },
    );
  }
}
