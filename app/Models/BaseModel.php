<?php

declare(strict_types=1);

namespace App\Models;

use App\Core\Database;
use PDO;

abstract class BaseModel
{
    protected PDO $db;

    public function __construct()
    {
        $this->db = Database::connection();
    }

    protected function insert(string $table, array $data): int
    {
        $columns = array_keys($data);
        $fields = implode(', ', $columns);
        $placeholders = ':' . implode(', :', $columns);
        $stmt = $this->db->prepare("INSERT INTO {$table} ({$fields}) VALUES ({$placeholders})");
        $stmt->execute($data);
        return (int) $this->db->lastInsertId();
    }

    protected function updateById(string $table, int $id, array $data, ?int $userId = null): bool
    {
        if (!$data) {
            return false;
        }
        $sets = implode(', ', array_map(fn (string $key) => "{$key} = :{$key}", array_keys($data)));
        $sql = "UPDATE {$table} SET {$sets}, updated_at = NOW() WHERE id = :id";
        $params = $data + ['id' => $id];
        if ($userId !== null) {
            $sql .= ' AND user_id = :user_id';
            $params['user_id'] = $userId;
        }
        $stmt = $this->db->prepare($sql);
        return $stmt->execute($params);
    }

    protected function findByIdForUser(string $table, int $id, int $userId): ?array
    {
        $stmt = $this->db->prepare("SELECT * FROM {$table} WHERE id = :id AND user_id = :user_id LIMIT 1");
        $stmt->execute(['id' => $id, 'user_id' => $userId]);
        return $stmt->fetch() ?: null;
    }
}
