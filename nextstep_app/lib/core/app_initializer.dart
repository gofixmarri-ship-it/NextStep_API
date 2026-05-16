import '../services/api_client.dart';
import '../services/cache_service.dart';
import '../services/connectivity_service.dart';
import '../services/local_notification_service.dart';
import '../services/secure_storage_service.dart';

class AppServices {
  AppServices({
    required this.api,
    required this.secureStorage,
    required this.cache,
    required this.notifications,
    required this.connectivity,
  });

  final ApiClient api;
  final SecureStorageService secureStorage;
  final CacheService cache;
  final LocalNotificationService notifications;
  final ConnectivityService connectivity;
}

class AppInitializer {
  static Future<AppServices> bootstrap() async {
    final secure = SecureStorageService();
    final cache = CacheService();
    await cache.init();
    final notifications = LocalNotificationService();
    await notifications.init();
    final connectivity = ConnectivityService();
    final api = ApiClient(secureStorage: secure, cache: cache);
    return AppServices(
      api: api,
      secureStorage: secure,
      cache: cache,
      notifications: notifications,
      connectivity: connectivity,
    );
  }
}
