<?php

declare(strict_types=1);

namespace App\Services;

final class ReminderService
{
    public function payload(array $reminder): array
    {
        return [
            'id' => (int) $reminder['id'],
            'task_id' => $reminder['task_id'] ? (int) $reminder['task_id'] : null,
            'reminder_datetime' => $reminder['reminder_datetime'],
            'notification_type' => $reminder['notification_type'],
            'is_triggered' => (bool) $reminder['is_triggered'],
            'local_notification' => [
                'channel_id' => 'cyclefit_' . $reminder['notification_type'],
                'title' => $this->title($reminder['notification_type']),
                'body' => $reminder['message'] ?: 'CycleFit reminder',
                'scheduled_at' => $reminder['reminder_datetime'],
            ],
        ];
    }

    private function title(string $type): string
    {
        return match ($type) {
            'cycling_goal' => 'Cycling goal',
            'hydration' => 'Hydration reminder',
            'motivation' => 'CycleFit motivation',
            default => 'Task reminder',
        };
    }
}
