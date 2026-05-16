import 'package:flutter/foundation.dart';

import '../models/reminder.dart';
import '../models/task_item.dart';
import '../repositories/task_repository.dart';
import '../services/local_notification_service.dart';

class TaskProvider extends ChangeNotifier {
  TaskProvider(this._repo, this._notifications);
  final TaskRepository _repo;
  final LocalNotificationService _notifications;

  List<TaskItem> tasks = [];
  List<ReminderItem> reminders = [];
  bool loading = false;
  String? error;

  Future<void> load() async {
    loading = true;
    notifyListeners();
    try {
      tasks = await _repo.list();
      reminders = await _repo.reminders();
      await _notifications.syncReminders(reminders);
      error = null;
    } catch (e) {
      error = e.toString();
    }
    loading = false;
    notifyListeners();
  }

  Future<void> save(TaskItem task) async {
    if (task.id == null) {
      await _repo.create(task);
    } else {
      await _repo.update(task);
    }
    await load();
  }

  Future<void> complete(TaskItem task) async {
    if (task.id == null) return;
    await _repo.complete(task.id!);
    await load();
  }

  Future<void> remove(TaskItem task) async {
    if (task.id == null) return;
    await _repo.delete(task.id!);
    await load();
  }
}
