<?php

declare(strict_types=1);

namespace App\Controllers;

use App\Core\Request;
use App\Core\Response;
use App\Helpers\Validator;
use App\Models\HealthProfile;
use App\Services\HealthCalculationService;

final class HealthController
{
    public function save(Request $request): void
    {
        $data = $request->input();
        Validator::required($data, ['gender', 'age', 'height_cm', 'weight_kg', 'activity_level']);
        Validator::in('activity_level', $data['activity_level'], ['sedentary', 'light', 'moderate', 'active', 'athlete']);
        $payload = array_intersect_key($data, array_flip(['gender', 'age', 'height_cm', 'weight_kg', 'target_weight', 'activity_level']));
        (new HealthProfile())->upsert((int) $request->params['auth_user_id'], $payload);
        $profile = (new HealthProfile())->findForUser((int) $request->params['auth_user_id']);
        Response::success('Health profile saved successfully', $profile, 201);
    }

    public function show(Request $request): void
    {
        $profile = (new HealthProfile())->findForUser((int) $request->params['auth_user_id']);
        Response::success('Health profile fetched successfully', $profile);
    }

    public function calculations(Request $request): void
    {
        $profile = (new HealthProfile())->findForUser((int) $request->params['auth_user_id']);
        if (!$profile) {
            Response::error('Health profile not found', 404);
        }
        Response::success('Health calculations fetched successfully', (new HealthCalculationService())->calculate($profile));
    }
}
