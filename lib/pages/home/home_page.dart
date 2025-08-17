// lib/pages/home/home_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'; // استيراد Riverpod
import '../../services/toast_manager.dart';
import 'home_view_model.dart'; // استيراد ViewModel

// تحويل الصفحة لـ ConsumerStatefulWidget باش تدعم Riverpod و initState
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ToastManager.showSuccessToast(context, 'Connexion réussie !');
    });
  }

  @override
  Widget build(BuildContext context) {
    // جلب الـ ViewModel من Riverpod
    final homeViewModel = ref.watch(homeViewModelProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Page d\'accueil'),
        actions: [
          // --- إضافة زر تسجيل الخروج هنا ---
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              // عند الضغط، استدعاء دالة logout من الـ ViewModel
              homeViewModel.logout(context);
            },
            tooltip: 'Se déconnecter',
          )
        ],
      ),
      body: const Center(
        child: Text(
          'Bienvenue !',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}