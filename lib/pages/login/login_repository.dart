// lib/pages/login/login_repository.dart

import 'package:appwrite/models.dart' as models;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../services/auth_service.dart';

final loginRepositoryProvider = Provider<LoginRepository>((ref) {
  final authService = ref.watch(authServiceProvider);
  return LoginRepository(authService);
});

class LoginRepository {
  final AuthService _authService;

  LoginRepository(this._authService);

  Future<models.Session> login({
    required String email,
    required String password,
  }) {
    return _authService.login(email: email, password: password);
  }

  // --- دالة جديدة ---
  Future<void> loginWithGoogle() {
    return _authService.loginWithGoogle();
  }
}