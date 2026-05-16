<?php

declare(strict_types=1);

namespace App\Controllers;

use App\Core\Database;
use App\Core\Request;
use App\Core\Response;
use App\Helpers\Validator;
use App\Services\CyclingService;
use PDO;

final class CyclingController
{
    public function start(Request $request): void
    {
        $db = Database::connection();
        $stmt = $db->prepare("INSERT INTO rides (user_id, status, started_at) VALUES (:user_id, 'active', NOW())");
        $stmt->execute(['user_id' => (int) $request->params['auth_user_id']]);
        Response::success('Ride started successfully', ['ride_id' => (int) $db->lastInsertId()], 201);
    }

    public function location(Request $request): void
    {
        $data = $request->input();
        Validator::required($data, ['ride_id', 'latitude', 'longitude']);
        $userId = (int) $request->params['auth_user_id'];
        $db = Database::connection();
        $ride = $this->ride($db, (int) $data['ride_id'], $userId);
        if (!$ride || $ride['status'] !== 'active') {
            Response::error('Active ride not found', 404);
        }

        $db->prepare('INSERT INTO ride_locations (ride_id, latitude, longitude, speed, altitude, recorded_at) VALUES (:ride_id, :latitude, :longitude, :speed, :altitude, :recorded_at)')
            ->execute([
                'ride_id' => (int) $data['ride_id'],
                'latitude' => (float) $data['latitude'],
                'longitude' => (float) $data['longitude'],
                'speed' => $data['speed'] ?? null,
                'altitude' => $data['altitude'] ?? null,
                'recorded_at' => $data['timestamp'] ?? date('Y-m-d H:i:s'),
            ]);

        Response::success('Ride location synced successfully');
    }

    public function stop(Request $request): void
    {
        $data = $request->input();
        Validator::required($data, ['ride_id']);
        $userId = (int) $request->params['auth_user_id'];
        $db = Database::connection();
        $ride = $this->ride($db, (int) $data['ride_id'], $userId);
        if (!$ride) {
            Response::error('Ride not found', 404);
        }

        $locations = $this->locations($db, (int) $data['ride_id']);
        $service = new CyclingService();
        $distance = 0.0;
        for ($i = 1; $i < count($locations); $i++) {
            $distance += $service->distanceKm((float) $locations[$i - 1]['latitude'], (float) $locations[$i - 1]['longitude'], (float) $locations[$i]['latitude'], (float) $locations[$i]['longitude']);
        }
        $started = strtotime($ride['started_at']);
        $duration = max(0, time() - $started);
        $avgSpeed = $duration > 0 ? $distance / ($duration / 3600) : 0;
        $calories = $service->calories($distance);

        $db->prepare("UPDATE rides SET status = 'completed', ended_at = NOW(), updated_at = NOW() WHERE id = :id")->execute(['id' => (int) $data['ride_id']]);
        $db->prepare('INSERT INTO ride_statistics (ride_id, distance_km, duration_seconds, average_speed_kmh, calories_burned)
            VALUES (:ride_id, :distance, :duration, :avg_speed, :calories)
            ON DUPLICATE KEY UPDATE distance_km=VALUES(distance_km), duration_seconds=VALUES(duration_seconds), average_speed_kmh=VALUES(average_speed_kmh), calories_burned=VALUES(calories_burned), updated_at=NOW()')
            ->execute([
                'ride_id' => (int) $data['ride_id'],
                'distance' => round($distance, 3),
                'duration' => $duration,
                'avg_speed' => round($avgSpeed, 2),
                'calories' => $calories,
            ]);

        Response::success('Ride stopped successfully', [
            'distance_km' => round($distance, 3),
            'duration_seconds' => $duration,
            'average_speed_kmh' => round($avgSpeed, 2),
            'calories_burned' => $calories,
        ]);
    }

    public function history(Request $request): void
    {
        $stmt = Database::connection()->prepare('SELECT r.*, s.distance_km, s.duration_seconds, s.average_speed_kmh, s.calories_burned FROM rides r LEFT JOIN ride_statistics s ON s.ride_id = r.id WHERE r.user_id = :user_id ORDER BY r.started_at DESC');
        $stmt->execute(['user_id' => (int) $request->params['auth_user_id']]);
        Response::success('Ride history fetched successfully', $stmt->fetchAll());
    }

    public function details(Request $request): void
    {
        $db = Database::connection();
        $ride = $this->ride($db, (int) $request->params['ride_id'], (int) $request->params['auth_user_id']);
        if (!$ride) {
            Response::error('Ride not found', 404);
        }
        $stats = $db->prepare('SELECT * FROM ride_statistics WHERE ride_id = :ride_id');
        $stats->execute(['ride_id' => (int) $request->params['ride_id']]);
        Response::success('Ride details fetched successfully', [
            'ride' => $ride,
            'statistics' => $stats->fetch() ?: null,
            'locations' => $this->locations($db, (int) $request->params['ride_id']),
        ]);
    }

    private function ride(PDO $db, int $rideId, int $userId): ?array
    {
        $stmt = $db->prepare('SELECT * FROM rides WHERE id = :id AND user_id = :user_id LIMIT 1');
        $stmt->execute(['id' => $rideId, 'user_id' => $userId]);
        return $stmt->fetch() ?: null;
    }

    private function locations(PDO $db, int $rideId): array
    {
        $stmt = $db->prepare('SELECT * FROM ride_locations WHERE ride_id = :ride_id ORDER BY recorded_at ASC, id ASC');
        $stmt->execute(['ride_id' => $rideId]);
        return $stmt->fetchAll();
    }
}
