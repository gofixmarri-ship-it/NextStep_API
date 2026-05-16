class ReminderItem {
  const ReminderItem({
    required this.id,
    this.taskId,
    required this.reminderDateTime,
    required this.notificationType,
    required this.title,
    required this.body,
    this.isTriggered = false,
  });

  final int id;
  final int? taskId;
  final String reminderDateTime;
  final String notificationType;
  final String title;
  final String body;
  final bool isTriggered;

  factory ReminderItem.fromJson(Map<String, dynamic> json) {
    final local = (json['local_notification'] as Map?)?.cast<String, dynamic>() ?? {};
    return ReminderItem(
      id: int.parse(json['id'].toString()),
      taskId: json['task_id'] == null ? null : int.tryParse(json['task_id'].toString()),
      reminderDateTime: (json['reminder_datetime'] ?? local['scheduled_at'] ?? '').toString(),
      notificationType: (json['notification_type'] ?? 'task_reminder').toString(),
      title: (local['title'] ?? 'NextStep reminder').toString(),
      body: (local['body'] ?? 'Time for your task').toString(),
      isTriggered: json['is_triggered'] == true || json['is_triggered'].toString() == '1',
    );
  }
}
