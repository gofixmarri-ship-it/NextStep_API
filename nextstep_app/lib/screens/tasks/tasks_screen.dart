import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/task_item.dart';
import '../../providers/task_provider.dart';
import '../../routes/app_router.dart';
import '../../widgets/app_shell.dart';
import '../../widgets/empty_state.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  String filter = 'all';

  @override
  void initState() {
    super.initState();
    final provider = context.read<TaskProvider>();
    Future.microtask(provider.load);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();
    final tasks = provider.tasks.where((t) => filter == 'all' || t.status == filter).toList();
    return AppShell(
      currentIndex: 1,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Tasks'),
          actions: [IconButton(onPressed: () => Navigator.pushNamed(context, AppRoute.reminders), icon: const Icon(Icons.notifications_active_rounded))],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => Navigator.pushNamed(context, AppRoute.taskForm),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Task'),
        ),
        body: RefreshIndicator(
          onRefresh: provider.load,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'all', label: Text('All')),
                  ButtonSegment(value: 'pending', label: Text('Open')),
                  ButtonSegment(value: 'completed', label: Text('Done')),
                ],
                selected: {filter},
                onSelectionChanged: (value) => setState(() => filter = value.first),
              ),
              const SizedBox(height: 12),
              if (tasks.isEmpty)
                const SizedBox(height: 420, child: EmptyState(icon: Icons.task_alt_rounded, title: 'Nothing planned', message: 'Add a task with an alarm and NextStep will schedule it locally.'))
              else
                ...tasks.map((task) => _TaskTile(task: task)),
            ],
          ),
        ),
      ),
    );
  }
}

class _TaskTile extends StatelessWidget {
  const _TaskTile({required this.task});
  final TaskItem task;

  @override
  Widget build(BuildContext context) {
    final provider = context.read<TaskProvider>();
    final color = switch (task.priority) {
      'high' => Colors.red,
      'low' => Colors.green,
      _ => Colors.amber,
    };
    return Dismissible(
      key: ValueKey(task.id ?? task.title),
      background: Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 24),
        color: Colors.green,
        child: const Icon(Icons.check_rounded, color: Colors.white),
      ),
      secondaryBackground: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        color: Colors.red,
        child: const Icon(Icons.delete_rounded, color: Colors.white),
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          await provider.complete(task);
        } else {
          await provider.remove(task);
        }
        return false;
      },
      child: Card(
        child: ListTile(
          leading: CircleAvatar(backgroundColor: color.withValues(alpha: .16), child: Icon(Icons.flag_rounded, color: color)),
          title: Text(task.title, style: TextStyle(decoration: task.status == 'completed' ? TextDecoration.lineThrough : null, fontWeight: FontWeight.w700)),
          subtitle: Text('${task.taskDate} ${task.taskTime ?? ''}  ${task.repeatType}'),
          trailing: IconButton(icon: const Icon(Icons.check_circle_outline_rounded), onPressed: () => provider.complete(task)),
        ),
      ),
    );
  }
}
