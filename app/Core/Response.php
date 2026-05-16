<?php

declare(strict_types=1);

namespace App\Core;

final class Response
{
    public static function json(array $payload, int $status = 200): never
    {
        http_response_code($status);
        header('Content-Type: application/json; charset=utf-8');
        echo json_encode($payload, JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE);
        exit;
    }

    public static function success(string $message, mixed $data = null, int $status = 200): never
    {
        self::json(['success' => true, 'message' => $message, 'data' => $data ?? new \stdClass()], $status);
    }

    public static function error(string $message, int $status = 400, mixed $data = null): never
    {
        self::json(['success' => false, 'message' => $message, 'data' => $data ?? new \stdClass()], $status);
    }
}
