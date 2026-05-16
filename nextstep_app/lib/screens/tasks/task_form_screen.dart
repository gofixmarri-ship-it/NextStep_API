import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/task_item.dart';
import '../../providers/task_provider.dart';

class TaskFormScreen extends StatefulWidget {
  const TaskFormScreen({super.key});

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final title = TextEditingController();
  final notes = TextEditingController();
  DateTime date = DateTime.now();
  TimeOfDay? taskTime;
  TimeOfDay? reminderTime;
  String repeat = 'none';
  String priority = 'medium';
  bool loading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New task')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(controller: title, decoration: const InputDecoration(labelText: 'Title')),
          const SizedBox(height: 14),
          TextField(controller: notes, maxLines: 3, decoration: const InputDecoration(labelText: 'Notes')),
          const SizedBox(height: 14),
          ListTile(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            tileColor: Theme.of(context).colorScheme.surfaceContainerHighest,
            title: Text(DateFormat.yMMMd().format(date)),
            leading: const Icon(Icons.calendar_today_rounded),
            onTap: () async {
              final picked = await showDatePicker(context: context, firstDate: DateTime.now().subtract(const Duration(days: 1)), lastDate: DateTime(2035), initialDate: date);
              if (picked != null) setState(() => date = picked);
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: OutlinedButton.icon(onPressed: () => _pickTime(true), icon: const Icon(Icons.schedule_rounded), label: Text(taskTime?.format(context) ?? 'Task time'))),
              const SizedBox(width: 10),
              Expanded(child: OutlinedButton.icon(onPressed: () => _pickTime(false), icon: const Icon(Icons.alarm_rounded), label: Text(reminderTime?.format(context) ?? 'Reminder'))),
            ],
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField(initialValue: repeat, decoration: const InputDecoration(labelText: 'Repeat'), items: ['none', 'daily', 'weekly', 'monthly'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v) => setState(() => repeat = v ?? repeat)),
          const SizedBox(height: 14),
          DropdownButtonFormField(initialValue: priority, decoration: const InputDecoration(labelText: 'Priority'), items: ['low', 'medium', 'high'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v) => setState(() => priority = v ?? priority)),
          const SizedBox(height: 24),
          ElevatedButton(onPressed: loading ? null : _save, child: Text(loading ? 'Saving...' : 'Create task')),
        ],
      ),
    );
  }

  Future<void> _pickTime(bool task) async {
    final picked = await showTimePicker(context: context, initialTime: TimeOfDay.now());
    if (picked != null) setState(() => task ? taskTime = picked : reminderTime = picked);
  }

  Future<void> _save() async {
    setState(() => loading = true);
    String? fmt(TimeOfDay? t) => t == null ? null : '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}:00';
    await context.read<TaskProvider>().save(TaskItem(
      title: title.text.trim(),
      notes: notes.text.trim(),
      taskDate: DateFormat('yyyy-MM-dd').format(date),
      taskTime: fmt(taskTime),
      reminderTime: fmt(reminderTime),
      repeatType: repeat,
      priority: priority,
    ));
    if (mounted) Navigator.pop(context);
  }
}
