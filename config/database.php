<?php

return [
    'driver' => 'mysql',
    'host' => $_ENV['DB_HOST'] ?? '127.0.0.1',
    'port' => $_ENV['DB_PORT'] ?? 3306,
    'database' => $_ENV['DB_DATABASE'] ?? 'cyclefit',
    'username' => $_ENV['DB_USERNAME'] ?? '',
    'charset' => 'utf8mb4',
];
