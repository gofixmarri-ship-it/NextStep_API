import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/task_provider.dart';
import '../../widgets/empty_state.dart';

class RemindersScreen extends StatefulWidget {
  const RemindersScreen({super.key});

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  @override
  void initState() {
    super.initState();
    final provider = context.read<TaskProvider>();
    Future.microtask(provider.load);
  }

  @override
  Widget build(BuildContext context) {
    final reminders = context.watch<TaskProvider>().reminders;
    return Scaffold(
      appBar: AppBar(title: const Text('Local reminders')),
      body: reminders.isEmpty
          ? const EmptyState(icon: Icons.notifications_active_rounded, title: 'No reminders', message: 'Task alarms from the API will be scheduled locally on this device.')
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: reminders.length,
              itemBuilder: (_, index) {
                final item = reminders[index];
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.alarm_rounded),
                    title: Text(item.title),
                    subtitle: Text(item.reminderDateTime),
                    trailing: Chip(label: Text(item.notificationType.replaceAll('_', ' '))),
                  ),
                );
              },
            ),
    );
  }
}
