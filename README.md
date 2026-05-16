# CycleFit Task Manager API

Production-ready Core PHP 8.2 REST API backend for a mobile fitness and task manager app. It uses custom task management, local-notification reminder schedules, PDO/MySQL, JWT auth, and MVC structure.

No Google Tasks API, no Firebase Cloud Messaging, and no OTP/email/mobile verification are used.

## Features

- Register, login, logout, forgot password, JWT access tokens, refresh token storage
- User profile and health profile
- BMI, BMR, maintenance calories, body fat estimate, and water intake calculations
- Custom tasks with repeat type, priority, alarm/reminder time, notes, and completion
- Reminder schedule APIs for Flutter local notifications
- Cycling ride tracking with GPS points, Haversine distance, duration, average speed, calories
- Step history with daily, weekly, and monthly endpoints
- Goals, progress percentage, and achievement-ready schema
- Admin APIs for users, statistics, tasks, and rides
- CORS, secure headers, rate limiting, validation, PDO prepared statements

## Structure

```text
app/
  Controllers/
  Core/
  Helpers/
  Middleware/
  Models/
  Services/
config/
database/schema.sql
docs/
postman/
public/
routes/
scripts/
storage/
```

## Setup

1. Install dependencies:

```bash
composer install
```

2. Create `.env`:

```bash
cp .env.example .env
```

3. Set DB credentials and a strong `JWT_SECRET`.

4. Import the schema:

```bash
mysql -u root -p < database/schema.sql
```

5. Run locally:

```bash
composer serve
```

API base URL: `http://127.0.0.1:8000`

## Authentication

Use `POST /api/auth/login` with either email or phone in the `login` field. Protected APIs require:

```http
Authorization: Bearer ACCESS_TOKEN
```

Use `POST /api/auth/refresh` with a refresh token to rotate and receive a new access token. To promote an admin user, update `users.is_admin = 1` directly in MySQL for the trusted account.

All responses follow:

```json
{
  "success": true,
  "message": "Task created successfully",
  "data": {}
}
```

## Reminder And Notification Model

The backend stores reminder schedule data only. The Flutter app fetches `/api/reminders/list` and schedules local mobile notifications using `flutter_local_notifications`. There is intentionally no FCM code.

## Deployment: cPanel

1. Upload the project outside `public_html` when possible, for example `/home/user/cyclefit-api`.
2. Point the domain or subdomain document root to `/home/user/cyclefit-api/public`.
3. Run `composer install --no-dev --optimize-autoloader` locally or through cPanel Terminal.
4. Create the MySQL database/user in cPanel and import `database/schema.sql`.
5. Create `.env` with production DB credentials and `APP_DEBUG=false`.
6. Ensure `storage/` is writable by PHP.
7. If Authorization headers are stripped, keep `public/.htaccess`; it forwards requests to `index.php`.

## Deployment: VPS

Apache:

```apache
<VirtualHost *:80>
    ServerName api.example.com
    DocumentRoot /var/www/cyclefit-api/public
    <Directory /var/www/cyclefit-api/public>
        AllowOverride All
        Require all granted
    </Directory>
</VirtualHost>
```

Nginx:

```nginx
server {
    server_name api.example.com;
    root /var/www/cyclefit-api/public;
    index index.php;

    location / {
        try_files $uri /index.php?$query_string;
    }

    location ~ \.php$ {
        include snippets/fastcgi-php.conf;
        fastcgi_pass unix:/run/php/php8.2-fpm.sock;
    }
}
```

Then:

```bash
composer install --no-dev --optimize-autoloader
chmod -R 775 storage
php scripts/syntax-check.php
```

## API Docs

- Example requests: `docs/example-requests.md`
- Flutter integration: `docs/flutter-integration.md`
- Postman collection: `postman/CycleFit.postman_collection.json`
