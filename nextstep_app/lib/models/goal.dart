class GoalItem {
  const GoalItem({
    this.id,
    required this.goalType,
    required this.targetValue,
    this.unit,
    this.progress = 0,
    this.currentValue = 0,
  });

  final int? id;
  final String goalType;
  final double targetValue;
  final String? unit;
  final double progress;
  final double currentValue;

  factory GoalItem.fromJson(Map<String, dynamic> json) => GoalItem(
        id: json['id'] == null ? null : int.tryParse(json['id'].toString()),
        goalType: (json['goal_type'] ?? '').toString(),
        targetValue: double.tryParse(json['target_value'].toString()) ?? 0,
        unit: json['unit']?.toString(),
        progress: double.tryParse((json['progress_percentage'] ?? 0).toString()) ?? 0,
        currentValue: double.tryParse((json['current_value'] ?? 0).toString()) ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'goal_type': goalType,
        'target_value': targetValue,
        'unit': unit,
      };
}
