# NextStep Flutter App

NextStep is a production-oriented Flutter mobile app for the custom PHP REST API in this workspace. It supports Android and iOS, JWT auth, local task alarms, cycling GPS sync, steps, goals, analytics, profile, settings, dark mode, and offline cache fallback.

## Local Backend URL

Default API URL:

```text
http://127.0.0.1:8000
```

For Android emulator, use the host loopback alias:

```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000
```

For iOS simulator or Windows desktop:

```bash
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8000
```

For a physical phone, replace the URL with your computer LAN IP, for example:

```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.20:8000
```

## Setup

From this folder:

```bash
flutter pub get
flutter analyze
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8000
```

Make sure the PHP backend is already running:

```bash
cd ..
composer serve
```

## Map Setup

The cycling screen uses `flutter_map` with OpenStreetMap tiles, so no Google Maps API key is required.

## Notifications

The backend only returns reminder schedule data from `/api/reminders/list`. This app schedules local notifications on-device using `flutter_local_notifications` and `timezone`. Android exact alarms require the permissions already added to `AndroidManifest.xml`.

## Main Screens

- Splash and onboarding
- Login, register, forgot password
- Health profile setup with backend calculations
- Dashboard with task, step, calorie, water, and goal cards
- Task manager with swipe complete/delete and reminder scheduling
- Local reminders list
- Cycling tracker with live OpenStreetMap route and backend GPS sync
- Steps, goals, analytics, profile, and settings

## Build APK

```bash
flutter build apk --release --dart-define=API_BASE_URL=https://your-api-domain.com
```

Output:

```text
build/app/outputs/flutter-apk/app-release.apk
```

For Play Store:

```bash
flutter build appbundle --release --dart-define=API_BASE_URL=https://your-api-domain.com
```

Configure release signing in `android/app/build.gradle.kts` before publishing.

## Build IPA

On macOS:

```bash
flutter build ipa --release --dart-define=API_BASE_URL=https://your-api-domain.com
```

Open `ios/Runner.xcworkspace` in Xcode to configure signing, capabilities, bundle ID, app icon, location usage strings, and notification settings.

## Store Readiness Checklist

- Replace launcher icons with final branded assets.
- Review OpenStreetMap tile usage policy or use your own tile provider for high traffic production releases.
- Set production API URL with HTTPS.
- Configure Android release signing.
- Configure iOS signing and push/local notification capabilities as needed.
- Test exact alarm behavior on Android 13+.
- Test location permissions and background/minimized ride behavior on real devices.
- Verify privacy policy covers location, notifications, profile image, and health data.

## Example API Response

```json
{
  "success": true,
  "message": "Tasks fetched successfully",
  "data": [
    {
      "id": 1,
      "title": "Morning cycling",
      "task_date": "2026-05-17",
      "task_time": "06:30:00",
      "reminder_time": "06:15:00",
      "repeat_type": "daily",
      "priority": "high",
      "status": "pending"
    }
  ]
}
```
