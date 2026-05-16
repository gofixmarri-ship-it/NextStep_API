# Flutter Integration Examples

Dependencies:

```yaml
dependencies:
  http: ^1.2.2
  flutter_local_notifications: ^17.2.3
  geolocator: ^12.0.0
  timezone: ^0.9.4
```

## API Client

```dart
import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiClient {
  ApiClient(this.baseUrl);
  final String baseUrl;
  String? token;

  Map<String, String> get headers => {
    'Content-Type': 'application/json',
    if (token != null) 'Authorization': 'Bearer $token',
  };

  Future<Map<String, dynamic>> post(String path, Map<String, dynamic> body) async {
    final res = await http.post(Uri.parse('$baseUrl$path'), headers: headers, body: jsonEncode(body));
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> get(String path) async {
    final res = await http.get(Uri.parse('$baseUrl$path'), headers: headers);
    return jsonDecode(res.body) as Map<String, dynamic>;
  }
}
```

## Login API

```dart
final api = ApiClient('https://your-domain.com');

Future<void> login() async {
  final response = await api.post('/api/auth/login', {
    'login': 'asha@example.com',
    'password': 'StrongPass123',
  });
  api.token = response['data']['access_token'] as String;
}
```

## Create Task API

```dart
Future<void> createTask(ApiClient api) async {
  await api.post('/api/tasks/create', {
    'title': 'Morning cycling',
    'task_date': '2026-05-17',
    'task_time': '06:30:00',
    'reminder_time': '06:15:00',
    'repeat_type': 'daily',
    'priority': 'high',
  });
}
```

## Fetch Reminders And Schedule Local Notifications

```dart
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

final notifications = FlutterLocalNotificationsPlugin();

Future<void> initNotifications() async {
  tz.initializeTimeZones();
  const android = AndroidInitializationSettings('@mipmap/ic_launcher');
  await notifications.initialize(const InitializationSettings(android: android));
}

tz.TZDateTime parseServerDateTime(String value) {
  final local = DateTime.parse(value.replaceFirst(' ', 'T'));
  return tz.TZDateTime.from(local, tz.local);
}

Future<void> fetchAndScheduleReminders(ApiClient api) async {
  final response = await api.get('/api/reminders/list');
  final reminders = response['data'] as List<dynamic>;
  for (final reminder in reminders) {
    final local = reminder['local_notification'];
    final scheduledAt = parseServerDateTime(local['scheduled_at'] as String);
    if (scheduledAt.isBefore(tz.TZDateTime.now(tz.local))) continue;
    await notifications.zonedSchedule(
      reminder['id'] as int,
      local['title'] as String,
      local['body'] as String,
      scheduledAt,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'cyclefit_task_reminder',
          'CycleFit Reminders',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }
}
```

The backend only stores and returns schedule times. The mobile app owns alarm sound and local notification triggering.

## Cycling GPS Sync

```dart
import 'package:geolocator/geolocator.dart';

Future<int> startRide(ApiClient api) async {
  final response = await api.post('/api/cycling/start', {});
  return response['data']['ride_id'] as int;
}

Future<void> syncLocation(ApiClient api, int rideId) async {
  final position = await Geolocator.getCurrentPosition();
  await api.post('/api/cycling/location', {
    'ride_id': rideId,
    'latitude': position.latitude,
    'longitude': position.longitude,
    'speed': position.speed,
    'altitude': position.altitude,
    'timestamp': DateTime.now().toIso8601String().replaceFirst('T', ' ').split('.').first,
  });
}

Future<void> stopRide(ApiClient api, int rideId) async {
  await api.post('/api/cycling/stop', {'ride_id': rideId});
}
```

## Step Sync

```dart
Future<void> syncSteps(ApiClient api, int steps) async {
  final today = DateTime.now().toIso8601String().split('T').first;
  await api.post('/api/steps/sync', {
    'steps': steps,
    'recorded_date': today,
  });
}
```
