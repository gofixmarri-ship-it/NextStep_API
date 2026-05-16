import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_initializer.dart';
import '../../models/goal.dart';
import '../../repositories/fitness_repository.dart';

class GoalsScreen extends StatefulWidget {
  const GoalsScreen({super.key});

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
  String type = 'daily_steps';
  final target = TextEditingController();
  List<GoalItem> goals = [];

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Goals')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          DropdownButtonFormField(
            initialValue: type,
            decoration: const InputDecoration(labelText: 'Goal type'),
            items: ['daily_steps', 'cycling_distance', 'calories_burned', 'workout_minutes', 'water_intake'].map((e) => DropdownMenuItem(value: e, child: Text(e.replaceAll('_', ' ')))).toList(),
            onChanged: (v) => setState(() => type = v ?? type),
          ),
          const SizedBox(height: 14),
          TextField(controller: target, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Target')),
          const SizedBox(height: 14),
          ElevatedButton(onPressed: _create, child: const Text('Create goal')),
          const SizedBox(height: 20),
          ...goals.map((goal) => Card(
                child: ListTile(
                  title: Text(goal.goalType.replaceAll('_', ' ')),
                  subtitle: LinearProgressIndicator(value: goal.progress / 100),
                  trailing: Text('${goal.progress.toStringAsFixed(0)}%'),
                ),
              )),
        ],
      ),
    );
  }

  Future<void> _load() async {
    goals = await FitnessRepository(context.read<AppServices>().api).goalProgress();
    if (mounted) setState(() {});
  }

  Future<void> _create() async {
    final repo = FitnessRepository(context.read<AppServices>().api);
    await repo.createGoal(GoalItem(goalType: type, targetValue: double.tryParse(target.text) ?? 0));
    await _load();
  }
}
