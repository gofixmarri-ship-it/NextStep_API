<?php

declare(strict_types=1);

namespace App\Models;

final class Task extends BaseModel
{
    public function create(array $data): int
    {
        return $this->insert('tasks', $data);
    }

    public function updateTask(int $id, int $userId, array $data): bool
    {
        return $this->updateById('tasks', $id, $data, $userId);
    }

    public function deleteTask(int $id, int $userId): bool
    {
        $stmt = $this->db->prepare('DELETE FROM tasks WHERE id = :id AND user_id = :user_id');
        return $stmt->execute(['id' => $id, 'user_id' => $userId]);
    }

    public function complete(int $id, int $userId): bool
    {
        $stmt = $this->db->prepare("UPDATE tasks SET status = 'completed', completed_at = NOW(), updated_at = NOW() WHERE id = :id AND user_id = :user_id");
        return $stmt->execute(['id' => $id, 'user_id' => $userId]);
    }

    public function list(int $userId, ?string $where = null): array
    {
        $sql = 'SELECT * FROM tasks WHERE user_id = :user_id';
        if ($where) {
            $sql .= ' AND ' . $where;
        }
        $sql .= ' ORDER BY task_date ASC, task_time ASC, priority DESC';
        $stmt = $this->db->prepare($sql);
        $stmt->execute(['user_id' => $userId]);
        return $stmt->fetchAll();
    }
}
