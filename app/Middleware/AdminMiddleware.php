<?php

declare(strict_types=1);

namespace App\Middleware;

use App\Core\Request;
use App\Core\Response;

final class AdminMiddleware
{
    public function handle(Request $request): void
    {
        if (empty($request->params['auth_is_admin'])) {
            Response::error('Admin access required', 403);
        }
    }
}
