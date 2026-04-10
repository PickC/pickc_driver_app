import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';

enum PickCButtonVariant { primary, secondary, danger, ghost }

class PickCButton extends StatelessWidget {
  const PickCButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = PickCButtonVariant.primary,
    this.isLoading = false,
    this.isEnabled = true,
    this.icon,
    this.width,
    this.height = 52,
  });

  final String label;
  final VoidCallback? onPressed;
  final PickCButtonVariant variant;
  final bool isLoading;
  final bool isEnabled;
  final IconData? icon;
  final double? width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final bool canTap = isEnabled && !isLoading && onPressed != null;

    return SizedBox(
      width: width ?? double.infinity,
      height: height,
      child: _buildButton(canTap),
    );
  }

  Widget _buildButton(bool canTap) {
    switch (variant) {
      case PickCButtonVariant.primary:
        return _PrimaryButton(
          label: label,
          onPressed: canTap ? onPressed : null,
          isLoading: isLoading,
          icon: icon,
        );
      case PickCButtonVariant.secondary:
        return _SecondaryButton(
          label: label,
          onPressed: canTap ? onPressed : null,
          isLoading: isLoading,
          icon: icon,
        );
      case PickCButtonVariant.danger:
        return _DangerButton(
          label: label,
          onPressed: canTap ? onPressed : null,
          isLoading: isLoading,
          icon: icon,
        );
      case PickCButtonVariant.ghost:
        return _GhostButton(
          label: label,
          onPressed: canTap ? onPressed : null,
          isLoading: isLoading,
        );
    }
  }
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({
    required this.label,
    required this.onPressed,
    required this.isLoading,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: onPressed == null
            ? AppColors.accentYellow.withValues(alpha: 0.4)
            : AppColors.accentYellow,
        foregroundColor: AppColors.textOnYellow,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        elevation: 0,
      ),
      child: _ButtonContent(label: label, isLoading: isLoading, icon: icon, textStyle: AppTextStyles.buttonPrimary),
    );
  }
}

class _SecondaryButton extends StatelessWidget {
  const _SecondaryButton({
    required this.label,
    required this.onPressed,
    required this.isLoading,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.textPrimary,
        side: BorderSide(
          color: onPressed == null ? AppColors.border.withValues(alpha: 0.4) : AppColors.border,
          width: 1.5,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      child: _ButtonContent(label: label, isLoading: isLoading, icon: icon, textStyle: AppTextStyles.buttonSecondary),
    );
  }
}

class _DangerButton extends StatelessWidget {
  const _DangerButton({
    required this.label,
    required this.onPressed,
    required this.isLoading,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.accentRed,
        foregroundColor: AppColors.textPrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        elevation: 0,
      ),
      child: _ButtonContent(label: label, isLoading: isLoading, icon: icon, textStyle: AppTextStyles.buttonSecondary),
    );
  }
}

class _GhostButton extends StatelessWidget {
  const _GhostButton({
    required this.label,
    required this.onPressed,
    required this.isLoading,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      child: _ButtonContent(label: label, isLoading: isLoading, icon: null, textStyle: AppTextStyles.link),
    );
  }
}

class _ButtonContent extends StatelessWidget {
  const _ButtonContent({
    required this.label,
    required this.isLoading,
    required this.icon,
    required this.textStyle,
  });

  final String label;
  final bool isLoading;
  final IconData? icon;
  final TextStyle textStyle;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return SizedBox(
        height: 20,
        width: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: textStyle.color,
        ),
      );
    }
    if (icon != null) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 8),
          Text(label, style: textStyle),
        ],
      );
    }
    return Text(label, style: textStyle);
  }
}
