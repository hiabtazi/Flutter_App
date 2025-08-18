// lib/pages/auth_checker.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/auth_service.dart';
import 'home/home_page.dart';
import 'login/login_page.dart';

// Provider كيجيب الجلسة الحالية بشكل غير متزامن
final authStateProvider = FutureProvider((ref) async {
  final authService = ref.watch(authServiceProvider);
  return authService.getCurrentSession();
});

class AuthChecker extends ConsumerWidget {
  const AuthChecker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    return authState.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (error, stackTrace) => Scaffold(body: Center(child: Text('Error: $error'))),
      data: (session) {
        if (session != null) {
          // إذا كانت هناك جلسة، اذهب لـ HomePage
          return const HomePage();
        } else {
          // إذا لم تكن هناك جلسة، اذهب لـ LoginPage
          return const LoginPage();
        }
      },
    );
  }
}