class RideSummary {
  const RideSummary({
    required this.id,
    required this.status,
    this.distanceKm = 0,
    this.durationSeconds = 0,
    this.averageSpeed = 0,
    this.calories = 0,
  });

  final int id;
  final String status;
  final double distanceKm;
  final int durationSeconds;
  final double averageSpeed;
  final int calories;

  factory RideSummary.fromJson(Map<String, dynamic> json) => RideSummary(
        id: int.parse(json['id'].toString()),
        status: (json['status'] ?? '').toString(),
        distanceKm: double.tryParse((json['distance_km'] ?? 0).toString()) ?? 0,
        durationSeconds: int.tryParse((json['duration_seconds'] ?? 0).toString()) ?? 0,
        averageSpeed: double.tryParse((json['average_speed_kmh'] ?? 0).toString()) ?? 0,
        calories: int.tryParse((json['calories_burned'] ?? 0).toString()) ?? 0,
      );
}
