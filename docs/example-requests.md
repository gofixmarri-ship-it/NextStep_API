# Example API Requests

Base URL: `https://your-domain.com`

All protected endpoints require:

```http
Authorization: Bearer ACCESS_TOKEN
Content-Type: application/json
```

## Register

```http
POST /api/auth/register
```

```json
{
  "name": "Asha Rider",
  "email": "asha@example.com",
  "phone": "+919999999999",
  "password": "StrongPass123"
}
```

## Login

```http
POST /api/auth/login
```

```json
{
  "login": "asha@example.com",
  "password": "StrongPass123"
}
```

## Refresh Token

```http
POST /api/auth/refresh
```

```json
{
  "refresh_token": "REFRESH_TOKEN"
}
```

## Health Profile

```http
POST /api/health/profile
```

```json
{
  "gender": "female",
  "age": 29,
  "height_cm": 164,
  "weight_kg": 62,
  "target_weight": 58,
  "activity_level": "moderate"
}
```

## Create Task

```http
POST /api/tasks/create
```

```json
{
  "title": "Morning cycling",
  "description": "Ride around the park",
  "task_date": "2026-05-17",
  "task_time": "06:30:00",
  "reminder_time": "06:15:00",
  "repeat_type": "daily",
  "priority": "high",
  "notes": "Carry water"
}
```

## Fetch Reminders For Local Notifications

```http
GET /api/reminders/list
```

The backend returns `local_notification` payloads. Flutter schedules them locally. There is no FCM integration.

## Cycling Flow

```http
POST /api/cycling/start
POST /api/cycling/location
POST /api/cycling/stop
```

Location payload:

```json
{
  "ride_id": 1,
  "latitude": 28.6139,
  "longitude": 77.2090,
  "speed": 18.4,
  "altitude": 216,
  "timestamp": "2026-05-17 06:40:00"
}
```

## Step Sync

```http
POST /api/steps/sync
```

```json
{
  "steps": 8500,
  "recorded_date": "2026-05-17"
}
```
