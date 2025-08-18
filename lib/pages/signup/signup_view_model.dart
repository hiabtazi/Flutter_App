// lib/pages/signup/signup_view_model.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'signup_repository.dart';
import '../../services/toast_manager.dart';
import '../auth_checker.dart'; // <-- استيراد AuthChecker Provider
import '../otp_verification/otp_verification_page.dart';

// --- تعديل الـ Provider باش يمرر الـ ref للـ ViewModel ---
final signupViewModelProvider =
    StateNotifierProvider<SignUpViewModel, bool>((ref) {
  final signupRepository = ref.watch(signupRepositoryProvider);
  return SignUpViewModel(signupRepository, ref); // <-- تمرير ref هنا
});

class SignUpViewModel extends StateNotifier<bool> {
  final SignUpRepository _signupRepository;
  final Ref _ref; // <-- إضافة Ref

  // --- تعديل الـ Constructor باش يستقبل الـ ref ---
  SignUpViewModel(this._signupRepository, this._ref) : super(false);

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
    required BuildContext context,
  }) async {
    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      ToastManager.showErrorToast(
          context, 'Veuillez remplir tous les champs.');
      return;
    }
    state = true;
    try {
      final user = await _signupRepository.signUp(
          name: name, email: email, password: password);
      await _signupRepository.createEmailToken(
          userId: user.$id, email: email);

      if (context.mounted) {
        ToastManager.showSuccessToast(
            context, 'Compte créé ! Veuillez vérifier votre e-mail.');
        Navigator.of(context).push(MaterialPageRoute(
          builder: (context) => OtpVerificationPage(userId: user.$id),
        ));
      }
    } catch (e) {
      if (context.mounted) {
        ToastManager.showErrorToast(
            context, e.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) state = false;
    }
  }

  Future<void> signUpWithGoogle(BuildContext context) async {
    state = true;
    try {
      await _signupRepository.signUpWithGoogle();
      // --- هنا هو الحل: إعادة تنفيذ الـ Provider ديال التحقق ---
      _ref.invalidate(authStateProvider);
    } catch (e) {
      debugPrint('<<<<<<<<<<< GOOGLE SIGNUP ERROR: $e >>>>>>>>>>>');
      if (context.mounted) {
        ToastManager.showErrorToast(
            context, e.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) state = false;
    }
  }
}