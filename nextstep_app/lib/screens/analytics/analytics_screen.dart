import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/dashboard_provider.dart';
import '../../widgets/app_shell.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  @override
  void initState() {
    super.initState();
    final provider = context.read<DashboardProvider>();
    Future.microtask(provider.load);
  }

  @override
  Widget build(BuildContext context) {
    final dash = context.watch<DashboardProvider>();
    return AppShell(
      currentIndex: 3,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Analytics', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 18),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                height: 260,
                child: BarChart(
                  BarChartData(
                    titlesData: const FlTitlesData(topTitles: AxisTitles(), rightTitles: AxisTitles()),
                    borderData: FlBorderData(show: false),
                    barGroups: List.generate(dash.steps.length, (i) {
                      final steps = double.tryParse((dash.steps[i]['steps'] ?? 0).toString()) ?? 0;
                      return BarChartGroupData(x: i, barRods: [BarChartRodData(toY: steps, width: 18)]);
                    }),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Health summary', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
                  const SizedBox(height: 10),
                  Text('BMI: ${dash.health['bmi'] ?? '--'}'),
                  Text('BMR: ${dash.health['bmr'] ?? '--'}'),
                  Text('Maintenance calories: ${dash.health['maintenance_calories'] ?? '--'}'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
