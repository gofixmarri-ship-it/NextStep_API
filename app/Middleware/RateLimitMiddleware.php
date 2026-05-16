<?php

declare(strict_types=1);

namespace App\Middleware;

use App\Core\Env;
use App\Core\Request;
use App\Core\Response;

final class RateLimitMiddleware
{
    public function handle(Request $request): void
    {
        $dir = dirname(__DIR__, 2) . '/storage/rate-limit';
        if (!is_dir($dir)) {
            mkdir($dir, 0775, true);
        }

        $ip = $_SERVER['REMOTE_ADDR'] ?? 'cli';
        $window = Env::int('RATE_LIMIT_WINDOW_SECONDS', 60);
        $max = Env::int('RATE_LIMIT_MAX_REQUESTS', 120);
        $bucket = floor(time() / max(1, $window));
        $file = $dir . '/' . sha1($ip . '|' . $bucket) . '.json';
        $count = file_exists($file) ? (int) json_decode((string) file_get_contents($file), true) : 0;
        $count++;
        file_put_contents($file, json_encode($count), LOCK_EX);

        if ($count > $max) {
            Response::error('Too many requests', 429);
        }
    }
}
