<?php

declare(strict_types=1);

namespace App\Middleware;

use App\Core\Request;
use App\Core\Response;
use App\Services\JwtService;

final class AuthMiddleware
{
    public function handle(Request $request): void
    {
        $token = $request->bearerToken();
        if (!$token) {
            Response::error('Authentication token required', 401);
        }

        $payload = JwtService::decode($token);
        if (($payload['type'] ?? null) !== 'access') {
            Response::error('Invalid access token', 401);
        }

        $request->params['auth_user_id'] = (int) $payload['sub'];
        $request->params['auth_is_admin'] = (bool) ($payload['is_admin'] ?? false);
    }
}
