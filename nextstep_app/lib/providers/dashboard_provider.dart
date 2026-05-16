import 'package:flutter/foundation.dart';

import '../models/goal.dart';
import '../models/task_item.dart';
import '../repositories/fitness_repository.dart';
import '../repositories/health_repository.dart';
import '../repositories/task_repository.dart';

class DashboardProvider extends ChangeNotifier {
  DashboardProvider(this._tasks, this._fitness, this._health);
  final TaskRepository _tasks;
  final FitnessRepository _fitness;
  final HealthRepository _health;

  List<TaskItem> todayTasks = [];
  List<GoalItem> goals = [];
  Map<String, dynamic> health = {};
  List<Map<String, dynamic>> steps = [];
  bool loading = false;

  Future<void> load() async {
    loading = true;
    notifyListeners();
    try {
      todayTasks = await _tasks.today();
      goals = await _fitness.goalProgress();
      steps = await _fitness.weeklySteps();
      try {
        health = await _health.calculations();
      } catch (_) {}
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}
