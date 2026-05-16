<?php

declare(strict_types=1);

namespace App\Controllers;

use App\Core\Request;
use App\Core\Response;
use App\Helpers\Validator;
use App\Models\User;
use App\Services\JwtService;

final class AuthController
{
    public function register(Request $request): void
    {
        $data = $request->input();
        Validator::required($data, ['name', 'password']);
        Validator::email($data['email'] ?? null);
        if (empty($data['email']) && empty($data['phone'])) {
            Response::error('Email or phone is required', 422);
        }

        $userModel = new User();
        if (!empty($data['email']) && $userModel->findByEmailOrPhone($data['email'])) {
            Response::error('Email already registered', 409);
        }
        if (!empty($data['phone']) && $userModel->findByEmailOrPhone($data['phone'])) {
            Response::error('Phone already registered', 409);
        }

        $id = $userModel->create([
            'name' => $data['name'],
            'email' => $data['email'] ?? null,
            'phone' => $data['phone'] ?? null,
            'password' => password_hash($data['password'], PASSWORD_DEFAULT),
            'profile_image' => $data['profile_image'] ?? null,
            'is_admin' => 0,
        ]);

        Response::success('Registration successful', ['user' => $userModel->find($id)], 201);
    }

    public function login(Request $request): void
    {
        $data = $request->input();
        Validator::required($data, ['login', 'password']);
        $model = new User();
        $user = $model->findByEmailOrPhone($data['login']);
        if (!$user || !password_verify($data['password'], $user['password'])) {
            Response::error('Invalid login credentials', 401);
        }

        $access = JwtService::accessToken($user);
        $refresh = JwtService::refreshToken($user);
        $model->saveRefreshToken((int) $user['id'], hash('sha256', $refresh), date('Y-m-d H:i:s', time() + 2592000));
        $model->setLastLogin((int) $user['id']);

        unset($user['password'], $user['refresh_token_hash']);
        Response::success('Login successful', [
            'access_token' => $access,
            'refresh_token' => $refresh,
            'token_type' => 'Bearer',
            'expires_in' => 3600,
            'user' => $model->find((int) $user['id']),
        ]);
    }

    public function logout(Request $request): void
    {
        (new User())->clearRefreshToken((int) $request->params['auth_user_id']);
        Response::success('Logout successful');
    }

    public function refresh(Request $request): void
    {
        $data = $request->input();
        Validator::required($data, ['refresh_token']);
        $payload = JwtService::decode($data['refresh_token']);
        if (($payload['type'] ?? null) !== 'refresh') {
            Response::error('Invalid refresh token', 401);
        }

        $model = new User();
        $stmtUser = \App\Core\Database::connection()->prepare('SELECT * FROM users WHERE id = :id LIMIT 1');
        $stmtUser->execute(['id' => (int) $payload['sub']]);
        $user = $stmtUser->fetch() ?: null;
        $expired = $user && $user['refresh_token_expires_at'] && strtotime($user['refresh_token_expires_at']) < time();
        if (!$user || $expired || empty($user['refresh_token_hash']) || !hash_equals($user['refresh_token_hash'], hash('sha256', $data['refresh_token']))) {
            Response::error('Refresh token revoked', 401);
        }

        $access = JwtService::accessToken($user);
        $refresh = JwtService::refreshToken($user);
        $model->saveRefreshToken((int) $user['id'], hash('sha256', $refresh), date('Y-m-d H:i:s', time() + 2592000));

        Response::success('Token refreshed successfully', [
            'access_token' => $access,
            'refresh_token' => $refresh,
            'token_type' => 'Bearer',
            'expires_in' => 3600,
        ]);
    }

    public function forgotPassword(Request $request): void
    {
        $data = $request->input();
        Validator::required($data, ['login', 'new_password']);
        $model = new User();
        $user = $model->findByEmailOrPhone($data['login']);
        if (!$user) {
            Response::success('If the account exists, password reset instructions are processed');
        }
        $model->updateUser((int) $user['id'], ['password' => password_hash($data['new_password'], PASSWORD_DEFAULT)]);
        Response::success('Password updated successfully');
    }
}
