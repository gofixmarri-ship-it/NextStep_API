import 'package:flutter/foundation.dart';

import '../models/user.dart';
import '../repositories/auth_repository.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._repo);
  final AuthRepository _repo;

  AppUser? user;
  bool loading = false;
  String? error;
  bool bootstrapped = false;

  bool get isLoggedIn => user != null;

  Future<void> restore() async {
    loading = true;
    notifyListeners();
    try {
      user = await _repo.profile();
    } catch (_) {
      user = null;
    }
    bootstrapped = true;
    loading = false;
    notifyListeners();
  }

  Future<bool> login(String login, String password) => _run(() async {
        user = await _repo.login(login, password);
      });

  Future<bool> register(Map<String, dynamic> body) => _run(() async {
        await _repo.register(body);
        user = await _repo.login(body['email'] ?? body['phone'], body['password']);
      });

  Future<bool> forgot(String login, String newPassword) => _run(() => _repo.forgotPassword(login, newPassword));

  Future<void> logout() async {
    await _repo.logout();
    user = null;
    notifyListeners();
  }

  Future<bool> _run(Future<void> Function() action) async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      await action();
      loading = false;
      notifyListeners();
      return true;
    } catch (e) {
      error = e.toString();
      loading = false;
      notifyListeners();
      return false;
    }
  }
}
