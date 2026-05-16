import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../core/app_initializer.dart';
import '../repositories/auth_repository.dart';
import '../repositories/fitness_repository.dart';
import '../repositories/health_repository.dart';
import '../repositories/task_repository.dart';
import '../services/location_service.dart';
import 'auth_provider.dart';
import 'dashboard_provider.dart';
import 'fitness_provider.dart';
import 'settings_provider.dart';
import 'task_provider.dart';

class AppProviders {
  static List<SingleChildWidget> build(AppServices services) {
    final authRepo = AuthRepository(services.api, services.secureStorage);
    final taskRepo = TaskRepository(services.api);
    final fitnessRepo = FitnessRepository(services.api);
    final healthRepo = HealthRepository(services.api);
    return [
      Provider.value(value: services),
      ChangeNotifierProvider(create: (_) => SettingsProvider(services.cache)..load()),
      ChangeNotifierProvider(create: (_) => AuthProvider(authRepo)..restore()),
      ChangeNotifierProvider(create: (_) => TaskProvider(taskRepo, services.notifications)),
      ChangeNotifierProvider(create: (_) => FitnessProvider(fitnessRepo, LocationService())),
      ChangeNotifierProvider(create: (_) => DashboardProvider(taskRepo, fitnessRepo, healthRepo)),
    ];
  }
}
