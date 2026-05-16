class HealthProfile {
  const HealthProfile({
    required this.gender,
    required this.age,
    required this.heightCm,
    required this.weightKg,
    this.targetWeight,
    required this.activityLevel,
  });

  final String gender;
  final int age;
  final double heightCm;
  final double weightKg;
  final double? targetWeight;
  final String activityLevel;

  Map<String, dynamic> toJson() => {
        'gender': gender,
        'age': age,
        'height_cm': heightCm,
        'weight_kg': weightKg,
        'target_weight': targetWeight,
        'activity_level': activityLevel,
      };

  factory HealthProfile.fromJson(Map<String, dynamic> json) => HealthProfile(
        gender: (json['gender'] ?? 'male').toString(),
        age: int.parse(json['age'].toString()),
        heightCm: double.parse(json['height_cm'].toString()),
        weightKg: double.parse(json['weight_kg'].toString()),
        targetWeight: json['target_weight'] == null ? null : double.tryParse(json['target_weight'].toString()),
        activityLevel: (json['activity_level'] ?? 'sedentary').toString(),
      );
}
