// lib/pages/otp_verification/otp_verification_view_model.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'otp_verification_repository.dart';
import '../../services/toast_manager.dart';
import '../home/home_page.dart';

final otpVerificationViewModelProvider = StateNotifierProvider<OtpVerificationViewModel, bool>((ref) {
  final repository = ref.watch(otpVerificationRepositoryProvider);
  return OtpVerificationViewModel(repository);
});

class OtpVerificationViewModel extends StateNotifier<bool> {
  final OtpVerificationRepository _repository;
  OtpVerificationViewModel(this._repository) : super(false);

  Future<void> verifyOtp({
    required String userId,
    required String secret,
    required BuildContext context,
  }) async {
    if (secret.isEmpty || secret.length < 6) {
      ToastManager.showErrorToast(context, 'Veuillez entrer un code valide.');
      return;
    }

    state = true;
    try {
      await _repository.createSessionWithToken(userId: userId, secret: secret);
      if (context.mounted) {
        // نستخدم pushAndRemoveUntil لمسح كل الصفحات السابقة (Login, Signup, OTP)
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const HomePage()),
          (route) => false, // هذا الشرط يمسح كل ما سبق
        );
      }
    } catch (e) {
      if (context.mounted) {
        ToastManager.showErrorToast(context, e.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if(mounted) state = false;
    }
  }
}