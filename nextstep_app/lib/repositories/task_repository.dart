import '../models/reminder.dart';
import '../models/task_item.dart';
import '../services/api_client.dart';

class TaskRepository {
  TaskRepository(this._api);
  final ApiClient _api;

  Future<List<TaskItem>> list() async {
    final json = await _api.get('/api/tasks/list', cacheResponse: true);
    return ((json['data'] as List?) ?? []).map((e) => TaskItem.fromJson((e as Map).cast<String, dynamic>())).toList();
  }

  Future<List<TaskItem>> today() async {
    final json = await _api.get('/api/tasks/today', cacheResponse: true);
    return ((json['data'] as List?) ?? []).map((e) => TaskItem.fromJson((e as Map).cast<String, dynamic>())).toList();
  }

  Future<void> create(TaskItem task) => _api.post('/api/tasks/create', task.toJson());
  Future<void> update(TaskItem task) => _api.put('/api/tasks/update/${task.id}', task.toJson());
  Future<void> complete(int id) => _api.post('/api/tasks/complete/$id', {});
  Future<void> delete(int id) => _api.delete('/api/tasks/delete/$id');

  Future<List<ReminderItem>> reminders() async {
    final json = await _api.get('/api/reminders/list', cacheResponse: true);
    return ((json['data'] as List?) ?? []).map((e) => ReminderItem.fromJson((e as Map).cast<String, dynamic>())).toList();
  }
}
