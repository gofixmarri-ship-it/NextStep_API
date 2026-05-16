class TaskItem {
  const TaskItem({
    this.id,
    required this.title,
    this.description,
    required this.taskDate,
    this.taskTime,
    this.reminderTime,
    this.repeatType = 'none',
    this.priority = 'medium',
    this.status = 'pending',
    this.notes,
  });

  final int? id;
  final String title;
  final String? description;
  final String taskDate;
  final String? taskTime;
  final String? reminderTime;
  final String repeatType;
  final String priority;
  final String status;
  final String? notes;

  factory TaskItem.fromJson(Map<String, dynamic> json) {
    return TaskItem(
      id: json['id'] == null ? null : int.parse(json['id'].toString()),
      title: (json['title'] ?? '').toString(),
      description: json['description']?.toString(),
      taskDate: (json['task_date'] ?? '').toString(),
      taskTime: json['task_time']?.toString(),
      reminderTime: json['reminder_time']?.toString(),
      repeatType: (json['repeat_type'] ?? 'none').toString(),
      priority: (json['priority'] ?? 'medium').toString(),
      status: (json['status'] ?? 'pending').toString(),
      notes: json['notes']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'description': description,
        'task_date': taskDate,
        'task_time': taskTime,
        'reminder_time': reminderTime,
        'repeat_type': repeatType,
        'priority': priority,
        'status': status,
        'notes': notes,
      }..removeWhere((_, value) => value == null || value == '');
}
