import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_strings.dart';
import '../l10n/app_translations.dart';

class PickCAppBar extends StatelessWidget implements PreferredSizeWidget {
  const PickCAppBar({
    super.key,
    this.title,
    this.showLogo = false,
    this.actions,
    this.leading,
    this.showBack = true,
    this.centerTitle = false,
    this.backgroundColor,
  });

  final String? title;
  final bool showLogo;
  final List<Widget>? actions;
  final Widget? leading;
  final bool showBack;
  final bool centerTitle;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: backgroundColor ?? AppColors.bgPrimary,
      elevation: 0,
      centerTitle: centerTitle,
      automaticallyImplyLeading: showBack,
      leading: leading,
      title: showLogo ? _buildLogo() : _buildTitle(),
      actions: actions,
    );
  }

  Widget _buildLogo() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          'assets/images/pickclogo.jpg',
          height: 32,
          width: 32,
          errorBuilder: (_, __, ___) => const Icon(
            Icons.local_shipping,
            color: AppColors.accentYellow,
            size: 28,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          AppStrings.appName.tr,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.accentYellow,
          ),
        ),
      ],
    );
  }

  Widget? _buildTitle() {
    if (title == null) return null;
    return Text(
      title!.tr,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
