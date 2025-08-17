// lib/pages/login/login_view_model.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'login_repository.dart';
import '../../services/toast_manager.dart';
import '../home/home_page.dart';

final loginViewModelProvider =
    StateNotifierProvider<LoginViewModel, bool>((ref) {
  final loginRepository = ref.watch(loginRepositoryProvider);
  return LoginViewModel(loginRepository);
});

class LoginViewModel extends StateNotifier<bool> {
  final LoginRepository _loginRepository;
  LoginViewModel(this._loginRepository) : super(false);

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

  // --- دالة جديدة ---
  Future<void> loginWithGoogle(BuildContext context) async {
    state = true;
    try {
      await _loginRepository.loginWithGoogle();
      // لا يوجد توجيه هنا، لأن Appwrite سيتولى إعادة التحميل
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