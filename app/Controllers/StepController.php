<?php

declare(strict_types=1);

namespace App\Controllers;

use App\Core\Database;
use App\Core\Request;
use App\Core\Response;
use App\Helpers\Validator;

final class StepController
{
    public function sync(Request $request): void
    {
        $data = $request->input();
        Validator::required($data, ['steps', 'recorded_date']);
        $steps = (int) $data['steps'];
        $distance = $data['distance'] ?? round($steps * 0.000762, 3);
        $calories = $data['calories'] ?? round($steps * 0.04);
        Database::connection()->prepare('INSERT INTO steps (user_id, steps, calories, distance_km, recorded_date)
            VALUES (:user_id, :steps, :calories, :distance, :recorded_date)
            ON DUPLICATE KEY UPDATE steps=VALUES(steps), calories=VALUES(calories), distance_km=VALUES(distance_km), updated_at=NOW()')
            ->execute([
                'user_id' => (int) $request->params['auth_user_id'],
                'steps' => $steps,
                'calories' => $calories,
                'distance' => $distance,
                'recorded_date' => $data['recorded_date'],
            ]);
        Response::success('Steps synced successfully');
    }

    public function today(Request $request): void
    {
        $this->range($request, 'recorded_date = CURDATE()', 'Today steps fetched successfully');
    }

    public function weekly(Request $request): void
    {
        $this->range($request, 'recorded_date >= DATE_SUB(CURDATE(), INTERVAL 6 DAY)', 'Weekly steps fetched successfully');
    }

    public function monthly(Request $request): void
    {
        $this->range($request, 'recorded_date >= DATE_SUB(CURDATE(), INTERVAL 29 DAY)', 'Monthly steps fetched successfully');
    }

    private function range(Request $request, string $where, string $message): void
    {
        $stmt = Database::connection()->prepare("SELECT * FROM steps WHERE user_id = :user_id AND {$where} ORDER BY recorded_date DESC");
        $stmt->execute(['user_id' => (int) $request->params['auth_user_id']]);
        Response::success($message, $stmt->fetchAll());
    }
}
