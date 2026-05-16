import '../models/user.dart';
import '../services/api_client.dart';
import '../services/secure_storage_service.dart';

class AuthRepository {
  AuthRepository(this._api, this._storage);

  final ApiClient _api;
  final SecureStorageService _storage;

  Future<AppUser> login(String login, String password) async {
    final json = await _api.post('/api/auth/login', {'login': login, 'password': password});
    final data = json['data'] as Map<String, dynamic>;
    await _storage.saveTokens(
      accessToken: data['access_token'].toString(),
      refreshToken: data['refresh_token'].toString(),
    );
    return AppUser.fromJson((data['user'] as Map).cast<String, dynamic>());
  }

  Future<AppUser> register(Map<String, dynamic> body) async {
    final json = await _api.post('/api/auth/register', body);
    return AppUser.fromJson(((json['data'] as Map)['user'] as Map).cast<String, dynamic>());
  }

  Future<void> forgotPassword(String login, String newPassword) {
    return _api.post('/api/auth/forgot-password', {'login': login, 'new_password': newPassword});
  }

  Future<AppUser?> profile() async {
    final token = await _storage.accessToken;
    if (token == null) return null;
    final json = await _api.get('/api/user/profile');
    return AppUser.fromJson((json['data'] as Map).cast<String, dynamic>());
  }

  Future<void> logout() async {
    try {
      await _api.post('/api/auth/logout', {});
    } catch (_) {}
    await _storage.clear();
  }
}
