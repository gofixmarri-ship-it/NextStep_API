<?php

declare(strict_types=1);

namespace App\Models;

final class User extends BaseModel
{
    public function create(array $data): int
    {
        return $this->insert('users', $data);
    }

    public function findByEmailOrPhone(string $login): ?array
    {
        $stmt = $this->db->prepare('SELECT * FROM users WHERE email = :login OR phone = :login LIMIT 1');
        $stmt->execute(['login' => $login]);
        return $stmt->fetch() ?: null;
    }

    public function find(int $id): ?array
    {
        $stmt = $this->db->prepare('SELECT id, name, email, phone, profile_image, is_admin, created_at, last_login FROM users WHERE id = :id');
        $stmt->execute(['id' => $id]);
        return $stmt->fetch() ?: null;
    }

    public function updateUser(int $id, array $data): bool
    {
        return $this->updateById('users', $id, $data);
    }

    public function setLastLogin(int $id): void
    {
        $this->db->prepare('UPDATE users SET last_login = NOW() WHERE id = :id')->execute(['id' => $id]);
    }

    public function saveRefreshToken(int $id, string $tokenHash, string $expiresAt): void
    {
        $this->db->prepare('UPDATE users SET refresh_token_hash = :hash, refresh_token_expires_at = :expires WHERE id = :id')
            ->execute(['id' => $id, 'hash' => $tokenHash, 'expires' => $expiresAt]);
    }

    public function clearRefreshToken(int $id): void
    {
        $this->db->prepare('UPDATE users SET refresh_token_hash = NULL, refresh_token_expires_at = NULL WHERE id = :id')->execute(['id' => $id]);
    }
}
