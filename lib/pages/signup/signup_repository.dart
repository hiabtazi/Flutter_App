// lib/pages/signup/signup_repository.dart

import 'package:appwrite/models.dart' as models;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../services/auth_service.dart';

final signupRepositoryProvider = Provider<SignUpRepository>((ref) {
  final authService = ref.watch(authServiceProvider);
  return SignUpRepository(authService);
});

class SignUpRepository {
  final AuthService _authService;
  SignUpRepository(this._authService);

  Future<models.User> signUp({
    required String email,
    required String password,
    String? name,
  }) {
    return _authService.signUp(email: email, password: password, name: name);
  }

  Future<models.Token> createEmailToken(
      {required String userId, required String email}) {
    return _authService.createEmailToken(userId: userId, email: email);
  }

  // --- دالة جديدة ---
  // هادي هي نفس الدالة اللي كاينه في LoginRepository
  // كتعيط على الدالة المشتركة في AuthService
  Future<void> signUpWithGoogle() {
    return _authService.loginWithGoogle();
  }
}