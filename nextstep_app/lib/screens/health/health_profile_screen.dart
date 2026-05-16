import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_initializer.dart';
import '../../models/health_profile.dart';
import '../../repositories/health_repository.dart';
import '../../routes/app_router.dart';
import '../../widgets/metric_card.dart';

class HealthProfileScreen extends StatefulWidget {
  const HealthProfileScreen({super.key});

  @override
  State<HealthProfileScreen> createState() => _HealthProfileScreenState();
}

class _HealthProfileScreenState extends State<HealthProfileScreen> {
  String gender = 'male';
  String activity = 'moderate';
  final age = TextEditingController(text: '28');
  final height = TextEditingController(text: '170');
  final weight = TextEditingController(text: '70');
  final target = TextEditingController(text: '68');
  Map<String, dynamic> calculations = {};
  bool loading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Health profile')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'male', label: Text('Male')),
              ButtonSegment(value: 'female', label: Text('Female')),
              ButtonSegment(value: 'other', label: Text('Other')),
            ],
            selected: {gender},
            onSelectionChanged: (v) => setState(() => gender = v.first),
          ),
          const SizedBox(height: 14),
          TextField(controller: age, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Age')),
          const SizedBox(height: 14),
          TextField(controller: height, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Height cm')),
          const SizedBox(height: 14),
          TextField(controller: weight, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Weight kg')),
          const SizedBox(height: 14),
          TextField(controller: target, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Target weight kg')),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            initialValue: activity,
            decoration: const InputDecoration(labelText: 'Activity level'),
            items: ['sedentary', 'light', 'moderate', 'active', 'athlete'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
            onChanged: (value) => setState(() => activity = value ?? activity),
          ),
          const SizedBox(height: 18),
          ElevatedButton(onPressed: loading ? null : _save, child: Text(loading ? 'Saving...' : 'Save and calculate')),
          const SizedBox(height: 20),
          if (calculations.isNotEmpty)
            GridView.count(
              crossAxisCount: 2,
              childAspectRatio: 1.12,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                MetricCard(title: 'BMI', value: '${calculations['bmi']}', icon: Icons.monitor_weight_rounded),
                MetricCard(title: 'BMR', value: '${calculations['bmr']}', icon: Icons.local_fire_department_rounded),
                MetricCard(title: 'Calories', value: '${calculations['maintenance_calories']}', icon: Icons.restaurant_rounded),
                MetricCard(title: 'Water L', value: '${calculations['recommended_water_liters']}', icon: Icons.water_drop_rounded),
              ],
            ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    setState(() => loading = true);
    final services = context.read<AppServices>();
    final repo = HealthRepository(services.api);
    await repo.save(HealthProfile(
      gender: gender,
      age: int.parse(age.text),
      heightCm: double.parse(height.text),
      weightKg: double.parse(weight.text),
      targetWeight: double.tryParse(target.text),
      activityLevel: activity,
    ));
    calculations = await repo.calculations();
    setState(() => loading = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Health profile saved')));
      Navigator.pushReplacementNamed(context, AppRoute.dashboard);
    }
  }
}
