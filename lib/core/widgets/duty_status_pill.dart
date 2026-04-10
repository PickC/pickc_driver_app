import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class DutyStatusPill extends StatelessWidget {
  const DutyStatusPill({
    super.key,
    required this.isOnDuty,
    this.onTap,
  });

  final bool isOnDuty;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isOnDuty
              ? AppColors.dutyOn.withValues(alpha: 0.15)
              : AppColors.dutyOff.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isOnDuty ? AppColors.dutyOn : AppColors.dutyOff,
            width: 1.2,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isOnDuty ? AppColors.dutyOn : AppColors.dutyOff,
              ),
            ),
            const SizedBox(width: 6),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 300),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isOnDuty ? AppColors.dutyOn : AppColors.dutyOff,
              ),
              child: Text(isOnDuty ? 'ON' : 'OFF'),
            ),
          ],
        ),
      ),
    );
  }
}
