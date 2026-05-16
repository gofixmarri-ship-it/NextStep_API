import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import 'cache_service.dart';
import 'secure_storage_service.dart';

class ApiException implements Exception {
  ApiException(this.message, {this.statusCode});
  final String message;
  final int? statusCode;
  @override
  String toString() => message;
}

class ApiClient {
  ApiClient({required this.secureStorage, required this.cache, http.Client? client}) : _client = client ?? http.Client();

  final SecureStorageService secureStorage;
  final CacheService cache;
  final http.Client _client;

  Uri _uri(String path) => Uri.parse('${AppConfig.apiBaseUrl}$path');

  Future<Map<String, dynamic>> get(String path, {bool cacheResponse = true}) async {
    return _send('GET', path, cacheResponse: cacheResponse);
  }

  Future<Map<String, dynamic>> post(String path, Map<String, dynamic> body) async {
    return _send('POST', path, body: body);
  }

  Future<Map<String, dynamic>> put(String path, Map<String, dynamic> body) async {
    return _send('PUT', path, body: body);
  }

  Future<Map<String, dynamic>> delete(String path) async {
    return _send('DELETE', path);
  }

  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Map<String, dynamic>? body,
    bool cacheResponse = false,
    bool retried = false,
  }) async {
    final token = await secureStorage.accessToken;
    final headers = {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };

    http.Response response;
    try {
      response = switch (method) {
        'POST' => await _client.post(_uri(path), headers: headers, body: jsonEncode(body ?? {})),
        'PUT' => await _client.put(_uri(path), headers: headers, body: jsonEncode(body ?? {})),
        'DELETE' => await _client.delete(_uri(path), headers: headers),
        _ => await _client.get(_uri(path), headers: headers),
      };
    } catch (_) {
      final cached = cache.readJson('api:$path');
      if (cached is Map<String, dynamic>) return cached;
      throw ApiException('Cannot connect to server. Check API URL and internet connection.');
    }

    if (response.statusCode == 401 && !retried && await _refreshToken()) {
      return _send(method, path, body: body, cacheResponse: cacheResponse, retried: true);
    }

    final json = jsonDecode(response.body.isEmpty ? '{}' : response.body) as Map<String, dynamic>;
    if (response.statusCode < 200 || response.statusCode >= 300 || json['success'] == false) {
      throw ApiException((json['message'] ?? 'Request failed').toString(), statusCode: response.statusCode);
    }
    if (cacheResponse) await cache.writeJson('api:$path', json);
    return json;
  }

  Future<bool> _refreshToken() async {
    final refresh = await secureStorage.refreshToken;
    if (refresh == null) return false;
    try {
      final response = await _client.post(
        _uri('/api/auth/refresh'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'refresh_token': refresh}),
      );
      if (response.statusCode != 200) return false;
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final data = json['data'] as Map<String, dynamic>;
      await secureStorage.saveTokens(
        accessToken: data['access_token'].toString(),
        refreshToken: data['refresh_token'].toString(),
      );
      return true;
    } catch (_) {
      return false;
    }
  }
}
