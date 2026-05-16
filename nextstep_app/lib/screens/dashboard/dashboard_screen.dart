import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/dashboard_provider.dart';
import '../../routes/app_router.dart';
import '../../widgets/app_shell.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/metric_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    final provider = context.read<DashboardProvider>();
    Future.microtask(provider.load);
  }

  @override
  Widget build(BuildContext context) {
    final dash = context.watch<DashboardProvider>();
    final totalSteps = dash.steps.fold<int>(0, (sum, e) => sum + (int.tryParse((e['steps'] ?? 0).toString()) ?? 0));
    return AppShell(
      currentIndex: 0,
      child: RefreshIndicator(
        onRefresh: dash.load,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Row(
              children: [
                Expanded(child: Text('Today', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900))),
                IconButton(onPressed: () => Navigator.pushNamed(context, AppRoute.settings), icon: const Icon(Icons.settings_rounded)),
              ],
            ),
            const SizedBox(height: 10),
            GridView.count(
              crossAxisCount: 2,
              childAspectRatio: 1.08,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                MetricCard(title: 'Tasks', value: '${dash.todayTasks.length}', icon: Icons.task_alt_rounded),
                MetricCard(title: 'Steps', value: '$totalSteps', icon: Icons.directions_walk_rounded, color: Colors.teal),
                MetricCard(title: 'Calories', value: '${dash.health['maintenance_calories'] ?? '--'}', icon: Icons.local_fire_department_rounded, color: Colors.orange),
                MetricCard(title: 'Water L', value: '${dash.health['recommended_water_liters'] ?? '--'}', icon: Icons.water_drop_rounded, color: Colors.blue),
              ],
            ),
            const SizedBox(height: 18),
            Text('Goals progress', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            if (dash.goals.isEmpty)
              const EmptyState(icon: Icons.emoji_events_rounded, title: 'No goals yet', message: 'Create a goal to start tracking progress.')
            else
              ...dash.goals.map((goal) => Card(
                    child: ListTile(
                      title: Text(goal.goalType.replaceAll('_', ' ')),
                      subtitle: LinearProgressIndicator(value: goal.progress / 100),
                      trailing: Text('${goal.progress.toStringAsFixed(0)}%'),
                    ),
                  )),
            const SizedBox(height: 18),
            Text('Weekly steps', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
            SizedBox(
              height: 190,
              child: BarChart(
                BarChartData(
                  borderData: FlBorderData(show: false),
                  titlesData: const FlTitlesData(leftTitles: AxisTitles(), topTitles: AxisTitles(), rightTitles: AxisTitles()),
                  barGroups: List.generate(dash.steps.length, (i) {
                    final y = double.tryParse((dash.steps[i]['steps'] ?? 0).toString()) ?? 0;
                    return BarChartGroupData(x: i, barRods: [BarChartRodData(toY: y, width: 14, borderRadius: BorderRadius.circular(6))]);
                  }),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
