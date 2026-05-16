import '../models/goal.dart';
import '../models/ride.dart';
import '../services/api_client.dart';

class FitnessRepository {
  FitnessRepository(this._api);
  final ApiClient _api;

  Future<int> startRide() async {
    final json = await _api.post('/api/cycling/start', {});
    return int.parse(((json['data'] as Map)['ride_id']).toString());
  }

  Future<void> syncLocation({
    required int rideId,
    required double latitude,
    required double longitude,
    double? speed,
    double? altitude,
  }) {
    return _api.post('/api/cycling/location', {
      'ride_id': rideId,
      'latitude': latitude,
      'longitude': longitude,
      'speed': speed,
      'altitude': altitude,
      'timestamp': DateTime.now().toIso8601String().replaceFirst('T', ' ').split('.').first,
    });
  }

  Future<Map<String, dynamic>> stopRide(int rideId) async {
    final json = await _api.post('/api/cycling/stop', {'ride_id': rideId});
    return (json['data'] as Map).cast<String, dynamic>();
  }

  Future<List<RideSummary>> rideHistory() async {
    final json = await _api.get('/api/cycling/history', cacheResponse: true);
    return ((json['data'] as List?) ?? []).map((e) => RideSummary.fromJson((e as Map).cast<String, dynamic>())).toList();
  }

  Future<void> syncSteps(int steps, DateTime date) {
    return _api.post('/api/steps/sync', {
      'steps': steps,
      'recorded_date': date.toIso8601String().split('T').first,
    });
  }

  Future<List<Map<String, dynamic>>> weeklySteps() async {
    final json = await _api.get('/api/steps/weekly', cacheResponse: true);
    return ((json['data'] as List?) ?? []).map((e) => (e as Map).cast<String, dynamic>()).toList();
  }

  Future<void> createGoal(GoalItem goal) => _api.post('/api/goals/create', goal.toJson());

  Future<List<GoalItem>> goalProgress() async {
    final json = await _api.get('/api/goals/progress', cacheResponse: true);
    return ((json['data'] as List?) ?? []).map((e) => GoalItem.fromJson((e as Map).cast<String, dynamic>())).toList();
  }
}
