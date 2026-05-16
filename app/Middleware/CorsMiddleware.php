<?php

declare(strict_types=1);

namespace App\Middleware;

use App\Core\Env;
use App\Core\Request;

final class CorsMiddleware
{
    public function handle(Request $request): void
    {
        $allowed = (string) Env::get('CORS_ALLOWED_ORIGINS', '*');
        header('Access-Control-Allow-Origin: ' . $allowed);
        header('Access-Control-Allow-Headers: Authorization, Content-Type, X-Requested-With');
        header('Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS');

        if ($request->method() === 'OPTIONS') {
            http_response_code(204);
            exit;
        }
    }
}
