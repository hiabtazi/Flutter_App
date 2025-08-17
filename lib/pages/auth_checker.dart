// lib/pages/auth_checker.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/auth_service.dart';
import 'home/home_page.dart';
import 'login/login_page.dart';

// 1. Provider جديد كيجيب الجلسة الحالية بشكل غير متزامن
final authStateProvider = FutureProvider((ref) async {
  final authService = ref.watch(authServiceProvider);
  return authService.getCurrentSession();
});

class AuthChecker extends ConsumerWidget {
  const AuthChecker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 2. مراقبة حالة الـ Provider
    final authState = ref.watch(authStateProvider);

    // 3. استخدام when لعرض الواجهة المناسبة حسب الحالة
    return authState.when(
      // في حالة التحميل (كيقلب على الجلسة)
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      
      // في حالة وجود خطأ
      error: (error, stackTrace) => Scaffold(body: Center(child: Text('Error: $error'))),
      
      // ملي كترجع النتيجة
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