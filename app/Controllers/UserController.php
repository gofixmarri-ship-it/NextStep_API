<?php

declare(strict_types=1);

namespace App\Controllers;

use App\Core\Request;
use App\Core\Response;
use App\Helpers\Validator;
use App\Models\User;

final class UserController
{
    public function profile(Request $request): void
    {
        Response::success('Profile fetched successfully', (new User())->find((int) $request->params['auth_user_id']));
    }

    public function update(Request $request): void
    {
        $data = array_intersect_key($request->input(), array_flip(['name', 'email', 'phone', 'profile_image']));
        Validator::email($data['email'] ?? null);
        if (!$data) {
            Response::error('No profile fields supplied', 422);
        }
        (new User())->updateUser((int) $request->params['auth_user_id'], $data);
        Response::success('Profile updated successfully', (new User())->find((int) $request->params['auth_user_id']));
    }
}
