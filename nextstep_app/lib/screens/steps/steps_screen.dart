import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_initializer.dart';
import '../../repositories/fitness_repository.dart';

class StepsScreen extends StatefulWidget {
  const StepsScreen({super.key});

  @override
  State<StepsScreen> createState() => _StepsScreenState();
}

class _StepsScreenState extends State<StepsScreen> {
  final steps = TextEditingController();
  List<Map<String, dynamic>> weekly = [];

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Step tracker')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(controller: steps, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Today steps')),
          const SizedBox(height: 14),
          ElevatedButton(onPressed: _sync, child: const Text('Sync steps')),
          const SizedBox(height: 24),
          SizedBox(
            height: 220,
            child: LineChart(
              LineChartData(
                gridData: const FlGridData(show: false),
                titlesData: const FlTitlesData(topTitles: AxisTitles(), rightTitles: AxisTitles()),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    isCurved: true,
                    spots: List.generate(weekly.length, (i) => FlSpot(i.toDouble(), double.tryParse((weekly[i]['steps'] ?? 0).toString()) ?? 0)),
                    barWidth: 4,
                    dotData: const FlDotData(show: false),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _load() async {
    final repo = FitnessRepository(context.read<AppServices>().api);
    weekly = await repo.weeklySteps();
    if (mounted) setState(() {});
  }

  Future<void> _sync() async {
    final repo = FitnessRepository(context.read<AppServices>().api);
    await repo.syncSteps(int.tryParse(steps.text) ?? 0, DateTime.now());
    await _load();
  }
}
