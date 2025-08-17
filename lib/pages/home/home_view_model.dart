// lib/pages/home/home_view_model.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../services/auth_service.dart';
import '../login/login_page.dart';

// Provider لـ HomeViewModel
final homeViewModelProvider = Provider((ref) {
  final authService = ref.watch(authServiceProvider);
  return HomeViewModel(authService);
});

class HomeViewModel {
  final AuthService _authService;
  HomeViewModel(this._authService);

  // دالة لتسجيل الخروج
  Future<void> logout(BuildContext context) async {
    await _authService.logout();
    
    // بعد تسجيل الخروج، نرجعو لصفحة Login
    if (context.mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const LoginPage()),
      );
    }
  }
}