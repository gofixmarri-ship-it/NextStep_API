<?php

declare(strict_types=1);

namespace App\Controllers;

use App\Core\Request;
use App\Core\Response;
use App\Helpers\Validator;
use App\Models\Reminder;
use App\Services\ReminderService;

final class ReminderController
{
    public function create(Request $request): void
    {
        $data = $request->input();
        Validator::required($data, ['reminder_datetime', 'notification_type']);
        Validator::in('notification_type', $data['notification_type'], ['task_reminder', 'cycling_goal', 'hydration', 'motivation']);
        $id = (new Reminder())->create([
            'user_id' => (int) $request->params['auth_user_id'],
            'task_id' => $data['task_id'] ?? null,
            'reminder_datetime' => $data['reminder_datetime'],
            'notification_type' => $data['notification_type'],
            'message' => $data['message'] ?? null,
            'is_triggered' => (int) ($data['is_triggered'] ?? 0),
        ]);
        Response::success('Reminder created successfully', ['id' => $id], 201);
    }

    public function list(Request $request): void
    {
        $service = new ReminderService();
        $items = array_map(fn ($row) => $service->payload($row), (new Reminder())->list((int) $request->params['auth_user_id']));
        Response::success('Reminders fetched successfully', $items);
    }

    public function update(Request $request): void
    {
        $data = array_intersect_key($request->input(), array_flip(['task_id', 'reminder_datetime', 'notification_type', 'message', 'is_triggered']));
        if (!$data) {
            Response::error('No reminder fields supplied', 422);
        }
        (new Reminder())->updateReminder((int) $request->params['id'], (int) $request->params['auth_user_id'], $data);
        Response::success('Reminder updated successfully');
    }

    public function delete(Request $request): void
    {
        (new Reminder())->deleteReminder((int) $request->params['id'], (int) $request->params['auth_user_id']);
        Response::success('Reminder deleted successfully');
    }
}
