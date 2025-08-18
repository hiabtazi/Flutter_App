// lib/services/auth_service.dart

import 'package:appwrite/appwrite.dart';
import 'package:appwrite/enums.dart';
import 'package:appwrite/models.dart' as models;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'appwrite_client.dart';

final authServiceProvider = Provider<AuthService>((ref) {
  final account = ref.watch(appwriteAccountProvider);
  return AuthService(account);
});

class AuthService {
  final Account _account;
  AuthService(this._account);

  // --- Use Case 1: تسجيل الدخول بالإيميل ---
  Future<models.Session> login({
    required String email,
    required String password,
  }) async {
    try {
      final session = await _account.createEmailPasswordSession(
        email: email,
        password: password,
      );
      return session;
    } on AppwriteException catch (e) {
      throw Exception(e.message ?? 'Une erreur inconnue est survenue');
    } catch (e) {
      throw Exception('Une erreur inattendue est survenue: $e');
    }
  }

  // --- Use Case 2: التحقق من الجلسة الحالية ---
  Future<models.Session?> getCurrentSession() async {
    try {
      final session = await _account.getSession(sessionId: 'current');
      return session;
    } on AppwriteException {
      return null;
    } catch (_) {
      return null;
    }
  }

  // --- Use Case 3: تسجيل الخروج ---
  Future<void> logout() async {
    try {
      await _account.deleteSession(sessionId: 'current');
    } catch (_) {
      // تجاهل الأخطاء
    }
  }

  // --- Use Case 4: تسجيل الدخول بـ Google ---
  Future<void> loginWithGoogle() async {
    try {
      await _account.createOAuth2Session(
        provider: OAuthProvider.google,
        success: 'http://localhost:3000',
        failure: 'http://localhost:3000',
      );
    } on AppwriteException catch (e) {
      throw Exception(
          e.message ?? 'Une erreur est survenue lors de la connexion avec Google');
    }
  }
  
  // --- Use Case 5: إنشاء حساب جديد (Signup) ---
  Future<models.User> signUp({
    required String email,
    required String password,
    String? name, // Name is optional in create method
  }) async {
    try {
      final user = await _account.create(
        userId: ID.unique(),
        email: email,
        password: password,
        name: name,
      );
      return user;
    } on AppwriteException catch (e) {
      throw Exception(e.message ?? 'Impossible de créer le compte');
    }
  }

  // --- Use Case 6: طلب OTP ---
  Future<models.Token> createEmailToken({required String userId, required String email}) async {
    try {
      final token = await _account.createEmailToken(
        userId: userId,
        email: email,
      );
      return token;
    } on AppwriteException catch (e) {
      throw Exception(e.message ?? 'Impossible d\'envoyer le code de vérification');
    }
  }

  // --- Use Case 7: التحقق من OTP وإنشاء الجلسة ---
  Future<models.Session> createSessionWithToken({
    required String userId,
    required String secret,
  }) async {
    try {
      final session = await _account.createSession(
        userId: userId,
        secret: secret,
      );
      return session;
    } on AppwriteException catch (e) {
      throw Exception(e.message ?? 'Code de vérification invalide ou expiré');
    }
  }
}