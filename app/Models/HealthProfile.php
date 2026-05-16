<?php

declare(strict_types=1);

namespace App\Models;

final class HealthProfile extends BaseModel
{
    public function upsert(int $userId, array $data): void
    {
        $data['user_id'] = $userId;
        $columns = array_keys($data);
        $updates = implode(', ', array_map(fn ($c) => "{$c}=VALUES({$c})", array_diff($columns, ['user_id'])));
        $sql = 'INSERT INTO user_health_profiles (' . implode(',', $columns) . ') VALUES (:' . implode(',:', $columns) . ')
                ON DUPLICATE KEY UPDATE ' . $updates . ', updated_at = NOW()';
        $this->db->prepare($sql)->execute($data);
    }

    public function findForUser(int $userId): ?array
    {
        $stmt = $this->db->prepare('SELECT * FROM user_health_profiles WHERE user_id = :user_id LIMIT 1');
        $stmt->execute(['user_id' => $userId]);
        return $stmt->fetch() ?: null;
    }
}
