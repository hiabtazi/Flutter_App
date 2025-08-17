// lib/services/appwrite_client.dart

import 'package:appwrite/appwrite.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../utils/constants.dart'; // استيراد الثوابت

// Provider لإنشاء وتوفير نسخة واحدة من Appwrite Client
final appwriteClientProvider = Provider<Client>((ref) {
  return Client()
    ..setEndpoint(AppwriteConstants.apiEndpoint)
    ..setProject(AppwriteConstants.projectId);
  // ..setSelfSigned(status: true); // استخدم هذا فقط في بيئة التطوير إذا لزم الأمر
});

// Provider لإنشاء وتوفير خدمة المصادقة (Authentication)
final appwriteAccountProvider = Provider<Account>((ref) {
  final client = ref.watch(appwriteClientProvider);
  return Account(client);
});

// Provider لإنشاء وتوفير خدمة قواعد البيانات (Databases)
final appwriteDatabasesProvider = Provider<Databases>((ref) {
  final client = ref.watch(appwriteClientProvider);
  return Databases(client);
});

// يمكنك إضافة providers أخرى هنا لاحقاً (مثل Storage, Functions)