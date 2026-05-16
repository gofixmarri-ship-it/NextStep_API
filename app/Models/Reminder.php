<?php

declare(strict_types=1);

namespace App\Models;

final class Reminder extends BaseModel
{
    public function create(array $data): int
    {
        return $this->insert('reminders', $data);
    }

    public function list(int $userId): array
    {
        $stmt = $this->db->prepare('SELECT r.* FROM reminders r WHERE r.user_id = :user_id ORDER BY reminder_datetime ASC');
        $stmt->execute(['user_id' => $userId]);
        return $stmt->fetchAll();
    }

    public function updateReminder(int $id, int $userId, array $data): bool
    {
        return $this->updateById('reminders', $id, $data, $userId);
    }

    public function deleteReminder(int $id, int $userId): bool
    {
        $stmt = $this->db->prepare('DELETE FROM reminders WHERE id = :id AND user_id = :user_id');
        return $stmt->execute(['id' => $id, 'user_id' => $userId]);
    }
}
