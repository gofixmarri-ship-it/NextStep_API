<?php

declare(strict_types=1);

use App\Core\App;
use App\Core\Env;
use App\Core\Response;

require dirname(__DIR__) . '/vendor/autoload.php';

try {
    Env::load(dirname(__DIR__));
    $app = new App();
    require dirname(__DIR__) . '/routes/api.php';
    $app->run();
} catch (Throwable $e) {
    $debug = Env::bool('APP_DEBUG', false);
    Response::json([
        'success' => false,
        'message' => 'Server error',
        'data' => $debug ? ['error' => $e->getMessage(), 'trace' => $e->getTrace()] : new stdClass(),
    ], 500);
}
