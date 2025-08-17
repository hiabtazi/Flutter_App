// lib/services/toast_manager.dart

import 'package:another_flushbar/flushbar.dart';
import 'package:flutter/material.dart';
import '../components/app_toast.dart';

class ToastManager {
  static void showSuccessToast(BuildContext context, String message) {
    _showCustomToast(context, message, ToastType.success);
  }

  static void showErrorToast(BuildContext context, String message) {
    _showCustomToast(context, message, ToastType.error);
  }

  static void showWarningToast(BuildContext context, String message) {
    _showCustomToast(context, message, ToastType.warning);
  }

  static void showInfoToast(BuildContext context, String message) {
    _showCustomToast(context, message, ToastType.info);
  }

  static void _showCustomToast(
      BuildContext context, String message, ToastType type) {
    if (!context.mounted) return;

    Flushbar(
      messageText: AppToast(type: type, message: message),
      backgroundColor: Colors.transparent,
      padding: EdgeInsets.zero,
      
      // --- التصحيح هنا: إضافة هامش أفقي لتصغير العرض ---
      margin: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
      
      duration: const Duration(seconds: 4),
      flushbarStyle: FlushbarStyle.FLOATING,
      flushbarPosition: FlushbarPosition.TOP,
      boxShadows: const [],
      isDismissible: true,
    ).show(context);
  }
}