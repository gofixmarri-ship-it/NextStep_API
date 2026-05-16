<?php

declare(strict_types=1);

namespace App\Helpers;

use App\Core\Response;

final class Validator
{
    public static function required(array $data, array $fields): void
    {
        $missing = [];
        foreach ($fields as $field) {
            if (!isset($data[$field]) || $data[$field] === '') {
                $missing[$field] = 'Required';
            }
        }
        if ($missing) {
            Response::error('Validation failed', 422, $missing);
        }
    }

    public static function in(string $field, mixed $value, array $allowed): void
    {
        if (!in_array($value, $allowed, true)) {
            Response::error("Invalid {$field}", 422, [$field => $allowed]);
        }
    }

    public static function email(?string $email): void
    {
        if ($email && !filter_var($email, FILTER_VALIDATE_EMAIL)) {
            Response::error('Invalid email address', 422);
        }
    }
}
