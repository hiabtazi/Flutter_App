// lib/pages/otp_verification/otp_verification_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'otp_verification_view_model.dart';
import '../../utils/app_colors.dart';

class OtpVerificationPage extends ConsumerWidget {
  final String userId;
  const OtpVerificationPage({super.key, required this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final otpController = TextEditingController();
    final isLoading = ref.watch(otpVerificationViewModelProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textLight),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Vérification de l\'e-mail',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.textLight),
              ),
              const SizedBox(height: 16),
              const Text(
                'Nous avons envoyé un code à 6 chiffres à votre adresse e-mail. Veuillez le saisir ci-dessous.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: AppColors.placeholderLight),
              ),
              const SizedBox(height: 48),

              TextField(
                controller: otpController,
                textAlign: TextAlign.center,
                maxLength: 6,
                style: const TextStyle(fontSize: 24, letterSpacing: 16, fontWeight: FontWeight.bold),
                decoration: InputDecoration(
                  counterText: '', // لإخفاء العداد (e.g., 0/6)
                  hintText: '______',
                  hintStyle: const TextStyle(color: AppColors.borderColorLight, letterSpacing: 16, fontSize: 24),
                  contentPadding: const EdgeInsets.symmetric(vertical: 15),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.borderColorLight),
                    ),
                  enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.borderColorLight),
                    ),
                  focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.textLight, width: 2),
                    ),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 32),

              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.activeBgLight,
                  foregroundColor: AppColors.activeTextLight,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: isLoading ? null : () {
                  ref.read(otpVerificationViewModelProvider.notifier).verifyOtp(
                        userId: userId,
                        secret: otpController.text.trim(),
                        context: context,
                      );
                },
                child: isLoading
                    ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(strokeWidth: 3, color: AppColors.activeTextLight))
                    : const Text('Vérifier', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}