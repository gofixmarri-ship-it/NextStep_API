import '../models/health_profile.dart';
import '../services/api_client.dart';

class HealthRepository {
  HealthRepository(this._api);
  final ApiClient _api;

  Future<void> save(HealthProfile profile) => _api.post('/api/health/profile', profile.toJson());

  Future<Map<String, dynamic>> calculations() async {
    final json = await _api.get('/api/health/calculations', cacheResponse: true);
    return (json['data'] as Map).cast<String, dynamic>();
  }
}
