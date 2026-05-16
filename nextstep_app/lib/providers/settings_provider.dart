import 'package:flutter/material.dart';

import '../services/cache_service.dart';

class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._cache);
  final CacheService _cache;

  bool darkMode = false;
  bool notifications = true;
  String units = 'metric';

  ThemeMode get themeMode => darkMode ? ThemeMode.dark : ThemeMode.light;

  void load() {
    darkMode = _cache.getBool('dark_mode');
    notifications = _cache.getBool('notifications', fallback: true);
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    darkMode = value;
    await _cache.setBool('dark_mode', value);
    notifyListeners();
  }

  Future<void> setNotifications(bool value) async {
    notifications = value;
    await _cache.setBool('notifications', value);
    notifyListeners();
  }
}
