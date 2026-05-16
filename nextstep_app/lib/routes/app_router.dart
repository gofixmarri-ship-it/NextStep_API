import 'package:flutter/material.dart';

import '../screens/analytics/analytics_screen.dart';
import '../screens/auth/forgot_password_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/cycling/cycling_screen.dart';
import '../screens/dashboard/dashboard_screen.dart';
import '../screens/goals/goals_screen.dart';
import '../screens/health/health_profile_screen.dart';
import '../screens/onboarding/onboarding_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/reminders/reminders_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../screens/splash/splash_screen.dart';
import '../screens/steps/steps_screen.dart';
import '../screens/tasks/task_form_screen.dart';
import '../screens/tasks/tasks_screen.dart';

class AppRoute {
  static const splash = '/';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const dashboard = '/dashboard';
  static const health = '/health';
  static const tasks = '/tasks';
  static const taskForm = '/tasks/form';
  static const reminders = '/reminders';
  static const cycling = '/cycling';
  static const steps = '/steps';
  static const goals = '/goals';
  static const analytics = '/analytics';
  static const profile = '/profile';
  static const settings = '/settings';
}

class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    Widget page = switch (settings.name) {
      AppRoute.splash => const SplashScreen(),
      AppRoute.onboarding => const OnboardingScreen(),
      AppRoute.login => const LoginScreen(),
      AppRoute.register => const RegisterScreen(),
      AppRoute.forgotPassword => const ForgotPasswordScreen(),
      AppRoute.dashboard => const DashboardScreen(),
      AppRoute.health => const HealthProfileScreen(),
      AppRoute.tasks => const TasksScreen(),
      AppRoute.taskForm => const TaskFormScreen(),
      AppRoute.reminders => const RemindersScreen(),
      AppRoute.cycling => const CyclingScreen(),
      AppRoute.steps => const StepsScreen(),
      AppRoute.goals => const GoalsScreen(),
      AppRoute.analytics => const AnalyticsScreen(),
      AppRoute.profile => const ProfileScreen(),
      AppRoute.settings => const SettingsScreen(),
      _ => const DashboardScreen(),
    };
    return MaterialPageRoute(builder: (_) => page, settings: settings);
  }
}
