// lib/pages/home/widgets/term_card.dart
import 'package:flutter/material.dart';
import '../../../models/term_model.dart';
import '../../../utils/app_colors.dart';

class TermCard extends StatelessWidget {
  final Term term;
  final bool isUnlocked;
  final VoidCallback onTermTap; // للضغط على اسم المفهوم
  final VoidCallback onLockTap; // للضغط على أيقونة القفل

  const TermCard({
    super.key,
    required this.term,
    required this.isUnlocked,
    required this.onTermTap,
    required this.onLockTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.cardBackgroundLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderColorLight.withOpacity(0.5)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // جعل اسم المفهوم قابل للضغط
          Expanded(
            child: InkWell(
              onTap: onTermTap,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                bottomLeft: Radius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                child: Text(
                  term.term,
                  style: const TextStyle(
                    fontSize: 17,
                    color: AppColors.textLight,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
          
          // جعل أيقونة القفل قابلة للضغط
          IconButton(
            onPressed: onLockTap,
            icon: Icon(
              isUnlocked ? Icons.lock_open_rounded : Icons.lock_rounded,
              color: AppColors.placeholderLight,
              size: 20,
            ),
            tooltip: isUnlocked ? 'Déjà déverrouillé' : 'Déverrouiller le terme',
          ),
        ],
      ),
    );
  }
}