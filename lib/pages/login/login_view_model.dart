// lib/pages/login/login_view_model.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'login_repository.dart';
import '../../services/toast_manager.dart';
import '../auth_checker.dart'; // <-- استيراد AuthChecker Provider
import '../home/home_page.dart';

// --- تعديل الـ Provider باش يمرر الـ ref للـ ViewModel ---
final loginViewModelProvider =
    StateNotifierProvider<LoginViewModel, bool>((ref) {
  final loginRepository = ref.watch(loginRepositoryProvider);
  return LoginViewModel(loginRepository, ref); // <-- تمرير ref هنا
});

class LoginViewModel extends StateNotifier<bool> {
  final LoginRepository _loginRepository;
  final Ref _ref; // <-- إضافة Ref

  // --- تعديل الـ Constructor باش يستقبل الـ ref ---
  LoginViewModel(this._loginRepository, this._ref) : super(false);

  Future<void> login({
    required String email,
    required String password,
    required BuildContext context,
  }) async {
    if (email.isEmpty || password.isEmpty) {
      ToastManager.showErrorToast(
          context, 'L\'email et le mot de passe sont requis.');
      return;
    }

    state = true;
    try {
      await _loginRepository.login(email: email, password: password);
      if (context.mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const HomePage()),
        );
      }
    } catch (e) {
      debugPrint('<<<<<<<<<<< LOGIN ERROR: $e >>>>>>>>>>>');
      if (context.mounted) {
        ToastManager.showErrorToast(
            context, 'Email ou mot de passe incorrect.');
      }
    } finally {
      if (mounted) {
        state = false;
      }
    }
  }

  Future<void> loginWithGoogle(BuildContext context) async {
    state = true;
    try {
      await _loginRepository.loginWithGoogle();
      // --- هنا هو الحل: إعادة تنفيذ الـ Provider ديال التحقق ---
      _ref.invalidate(authStateProvider);
    } catch (e) {
      debugPrint('<<<<<<<<<<< GOOGLE LOGIN ERROR: $e >>>>>>>>>>>');
      if (context.mounted) {
        ToastManager.showErrorToast(
            context, e.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) {
        state = false;
      }
    }
  }
}