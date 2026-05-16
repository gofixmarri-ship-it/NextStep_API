<?php

declare(strict_types=1);

namespace App\Services;

use App\Core\Env;
use App\Core\Response;
use Firebase\JWT\JWT;
use Firebase\JWT\Key;
use Throwable;

final class JwtService
{
    public static function accessToken(array $user): string
    {
        return self::make($user, 'access', Env::int('JWT_ACCESS_TTL', 3600));
    }

    public static function refreshToken(array $user): string
    {
        return self::make($user, 'refresh', Env::int('JWT_REFRESH_TTL', 2592000));
    }

    public static function decode(string $token): array
    {
        try {
            return (array) JWT::decode($token, new Key((string) Env::get('JWT_SECRET'), 'HS256'));
        } catch (Throwable) {
            Response::error('Invalid or expired token', 401);
        }
    }

    private static function make(array $user, string $type, int $ttl): string
    {
        $now = time();
        return JWT::encode([
            'iss' => Env::get('JWT_ISSUER', 'cyclefit-api'),
            'iat' => $now,
            'nbf' => $now,
            'exp' => $now + $ttl,
            'sub' => (int) $user['id'],
            'type' => $type,
            'is_admin' => (bool) ($user['is_admin'] ?? false),
        ], (string) Env::get('JWT_SECRET'), 'HS256');
    }
}
