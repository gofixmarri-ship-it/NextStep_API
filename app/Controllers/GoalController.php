<?php

declare(strict_types=1);

namespace App\Controllers;

use App\Core\Database;
use App\Core\Request;
use App\Core\Response;
use App\Helpers\Validator;

final class GoalController
{
    private array $types = ['daily_steps', 'cycling_distance', 'calories_burned', 'workout_minutes', 'water_intake'];

    public function create(Request $request): void
    {
        $data = $request->input();
        Validator::required($data, ['goal_type', 'target_value']);
        Validator::in('goal_type', $data['goal_type'], $this->types);
        $db = Database::connection();
        $db->prepare('INSERT INTO goals (user_id, goal_type, target_value, unit, start_date, end_date, is_active) VALUES (:user_id, :goal_type, :target_value, :unit, :start_date, :end_date, :is_active)')
            ->execute([
                'user_id' => (int) $request->params['auth_user_id'],
                'goal_type' => $data['goal_type'],
                'target_value' => (float) $data['target_value'],
                'unit' => $data['unit'] ?? null,
                'start_date' => $data['start_date'] ?? date('Y-m-d'),
                'end_date' => $data['end_date'] ?? null,
                'is_active' => (int) ($data['is_active'] ?? 1),
            ]);
        Response::success('Goal created successfully', ['id' => (int) $db->lastInsertId()], 201);
    }

    public function update(Request $request): void
    {
        $data = array_intersect_key($request->input(), array_flip(['target_value', 'unit', 'start_date', 'end_date', 'is_active']));
        $sets = implode(', ', array_map(fn ($key) => "{$key} = :{$key}", array_keys($data)));
        if (!$sets) {
            Response::error('No goal fields supplied', 422);
        }
        $data += ['id' => (int) $request->params['id'], 'user_id' => (int) $request->params['auth_user_id']];
        Database::connection()->prepare("UPDATE goals SET {$sets}, updated_at = NOW() WHERE id = :id AND user_id = :user_id")->execute($data);
        Response::success('Goal updated successfully');
    }

    public function list(Request $request): void
    {
        $stmt = Database::connection()->prepare('SELECT * FROM goals WHERE user_id = :user_id ORDER BY created_at DESC');
        $stmt->execute(['user_id' => (int) $request->params['auth_user_id']]);
        Response::success('Goals fetched successfully', $stmt->fetchAll());
    }

    public function progress(Request $request): void
    {
        $db = Database::connection();
        $stmt = $db->prepare('SELECT * FROM goals WHERE user_id = :user_id AND is_active = 1');
        $stmt->execute(['user_id' => (int) $request->params['auth_user_id']]);
        $goals = $stmt->fetchAll();
        $progress = [];
        foreach ($goals as $goal) {
            $current = $this->currentValue($db, (int) $request->params['auth_user_id'], $goal['goal_type']);
            $percentage = min(100, round(($current / max(1, (float) $goal['target_value'])) * 100, 2));
            $progress[] = $goal + ['current_value' => $current, 'progress_percentage' => $percentage, 'achieved' => $percentage >= 100];
        }
        Response::success('Goal progress fetched successfully', $progress);
    }

    private function currentValue(\PDO $db, int $userId, string $type): float
    {
        return match ($type) {
            'daily_steps' => (float) $this->scalar($db, 'SELECT COALESCE(SUM(steps),0) FROM steps WHERE user_id = ? AND recorded_date = CURDATE()', [$userId]),
            'cycling_distance' => (float) $this->scalar($db, 'SELECT COALESCE(SUM(s.distance_km),0) FROM rides r JOIN ride_statistics s ON s.ride_id = r.id WHERE r.user_id = ? AND DATE(r.started_at) = CURDATE()', [$userId]),
            'calories_burned' => (float) $this->scalar($db, 'SELECT COALESCE(SUM(calories),0) FROM steps WHERE user_id = ? AND recorded_date = CURDATE()', [$userId]),
            default => 0.0,
        };
    }

    private function scalar(\PDO $db, string $sql, array $params): mixed
    {
        $stmt = $db->prepare($sql);
        $stmt->execute($params);
        return $stmt->fetchColumn();
    }
}
