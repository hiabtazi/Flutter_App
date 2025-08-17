// lib/components/app_toast.dart

import 'package:flutter/material.dart';

// enum لتحديد أنواع التوست المختلفة
enum ToastType { success, error, warning, info }

class AppToast extends StatelessWidget {
  final ToastType type;
  final String message;

  const AppToast({
    super.key,
    required this.type,
    required this.message,
  });

  // دالة لتحديد اللون الرئيسي (للأيقونة)
  Color _getAccentColor() {
    switch (type) {
      case ToastType.success:
        return const Color(0xFF28A745); // أخضر
      case ToastType.error:
        return const Color(0xFFDC3545); // أحمر
      case ToastType.warning:
        return const Color(0xFFFFC107); // أصفر
      case ToastType.info:
        return const Color(0xFF17A2B8); // أزرق
    }
  }

  // دالة لتحديد الأيقونة
  IconData _getIconData() {
    switch (type) {
      case ToastType.success:
        return Icons.check;
      case ToastType.error:
        return Icons.close_rounded;
      case ToastType.warning:
        return Icons.warning_amber_rounded;
      case ToastType.info:
        return Icons.info_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    // الحاوية البيضاء الرئيسية
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(50.0), // حواف دائرية جداً
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10.0,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // دائرة الأيقونة
          CircleAvatar(
            radius: 14,
            backgroundColor: _getAccentColor(),
            child: Icon(
              _getIconData(),
              color: Colors.white,
              size: 18,
            ),
          ),
          const SizedBox(width: 12.0),
          // الرسالة
          Flexible(
            child: Text(
              message,
              style: const TextStyle(
                color: Colors.black87,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
              softWrap: true,
            ),
          ),
        ],
      ),
    );
  }
}