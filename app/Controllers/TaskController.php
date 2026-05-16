<?php

declare(strict_types=1);

namespace App\Controllers;

use App\Core\Request;
use App\Core\Response;
use App\Helpers\Validator;
use App\Models\Reminder;
use App\Models\Task;

final class TaskController
{
    public function create(Request $request): void
    {
        $data = $this->validated($request->input(), true);
        $data['user_id'] = (int) $request->params['auth_user_id'];
        $id = (new Task())->create($data);
        if (!empty($data['reminder_time'])) {
            (new Reminder())->create([
                'user_id' => $data['user_id'],
                'task_id' => $id,
                'reminder_datetime' => $data['task_date'] . ' ' . $data['reminder_time'],
                'notification_type' => 'task_reminder',
                'message' => $data['title'],
                'is_triggered' => 0,
            ]);
        }
        Response::success('Task created successfully', ['id' => $id], 201);
    }

    public function update(Request $request): void
    {
        $data = $this->validated($request->input(), false);
        if (!$data) {
            Response::error('No task fields supplied', 422);
        }
        (new Task())->updateTask((int) $request->params['id'], (int) $request->params['auth_user_id'], $data);
        Response::success('Task updated successfully');
    }

    public function delete(Request $request): void
    {
        (new Task())->deleteTask((int) $request->params['id'], (int) $request->params['auth_user_id']);
        Response::success('Task deleted successfully');
    }

    public function complete(Request $request): void
    {
        (new Task())->complete((int) $request->params['id'], (int) $request->params['auth_user_id']);
        Response::success('Task completed successfully');
    }

    public function list(Request $request): void
    {
        Response::success('Tasks fetched successfully', (new Task())->list((int) $request->params['auth_user_id']));
    }

    public function today(Request $request): void
    {
        Response::success('Today tasks fetched successfully', (new Task())->list((int) $request->params['auth_user_id'], 'task_date = CURDATE()'));
    }

    public function upcoming(Request $request): void
    {
        Response::success('Upcoming tasks fetched successfully', (new Task())->list((int) $request->params['auth_user_id'], "task_date >= CURDATE() AND status != 'completed'"));
    }

    private function validated(array $data, bool $create): array
    {
        if ($create) {
            Validator::required($data, ['title', 'task_date']);
        }
        if (isset($data['repeat_type'])) {
            Validator::in('repeat_type', $data['repeat_type'], ['none', 'daily', 'weekly', 'monthly']);
        }
        if (isset($data['priority'])) {
            Validator::in('priority', $data['priority'], ['low', 'medium', 'high']);
        }
        return array_intersect_key($data, array_flip([
            'title', 'description', 'task_date', 'task_time', 'reminder_time', 'repeat_type', 'priority', 'status', 'notes',
        ]));
    }
}
