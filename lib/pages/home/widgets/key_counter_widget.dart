// lib/pages/home/widgets/key_counter_widget.dart

import 'package:flutter/material.dart';
import '../../../utils/app_colors.dart';

class KeyCounterWidget extends StatelessWidget {
  final int keyCount;
  const KeyCounterWidget({super.key, required this.keyCount});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Icon(Icons.vpn_key_outlined, size: 28, color: AppColors.textLight),
          Positioned(
            right: 0,
            top: 0,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1.5),
              ),
              constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
              child: Text(
                '$keyCount',
                style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }
}