<?php

declare(strict_types=1);

namespace App\Controllers;

use App\Core\Database;
use App\Core\Request;
use App\Core\Response;

final class AdminController
{
    public function users(Request $request): void
    {
        $stmt = Database::connection()->query('SELECT id, name, email, phone, is_admin, created_at, last_login FROM users ORDER BY created_at DESC');
        Response::success('Users fetched successfully', $stmt->fetchAll());
    }

    public function statistics(Request $request): void
    {
        $db = Database::connection();
        Response::success('Statistics fetched successfully', [
            'users' => (int) $db->query('SELECT COUNT(*) FROM users')->fetchColumn(),
            'tasks' => (int) $db->query('SELECT COUNT(*) FROM tasks')->fetchColumn(),
            'completed_tasks' => (int) $db->query("SELECT COUNT(*) FROM tasks WHERE status = 'completed'")->fetchColumn(),
            'rides' => (int) $db->query('SELECT COUNT(*) FROM rides')->fetchColumn(),
            'steps_total' => (int) $db->query('SELECT COALESCE(SUM(steps),0) FROM steps')->fetchColumn(),
            'active_goals' => (int) $db->query('SELECT COUNT(*) FROM goals WHERE is_active = 1')->fetchColumn(),
        ]);
    }

    public function tasks(Request $request): void
    {
        $stmt = Database::connection()->query('SELECT t.*, u.name AS user_name FROM tasks t JOIN users u ON u.id = t.user_id ORDER BY t.created_at DESC LIMIT 500');
        Response::success('Admin tasks fetched successfully', $stmt->fetchAll());
    }

    public function rides(Request $request): void
    {
        $stmt = Database::connection()->query('SELECT r.*, u.name AS user_name, s.distance_km, s.duration_seconds, s.average_speed_kmh, s.calories_burned FROM rides r JOIN users u ON u.id = r.user_id LEFT JOIN ride_statistics s ON s.ride_id = r.id ORDER BY r.started_at DESC LIMIT 500');
        Response::success('Admin rides fetched successfully', $stmt->fetchAll());
    }
}
