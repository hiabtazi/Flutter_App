// lib/pages/otp_verification/otp_verification_repository.dart

import 'package:appwrite/models.dart' as models;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../services/auth_service.dart';

final otpVerificationRepositoryProvider = Provider<OtpVerificationRepository>((ref) {
  final authService = ref.watch(authServiceProvider);
  return OtpVerificationRepository(authService);
});

class OtpVerificationRepository {
  final AuthService _authService;
  OtpVerificationRepository(this._authService);

  Future<models.Session> createSessionWithToken(
      {required String userId, required String secret}) {
    return _authService.createSessionWithToken(userId: userId, secret: secret);
  }
}