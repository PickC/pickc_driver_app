import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/l10n/app_translations.dart';
import '../../../../core/utils/app_router.dart';
import '../../../../core/widgets/language_picker.dart';
import '../../../../core/widgets/pickc_bottom_sheet.dart';
import '../../../auth/data/repositories/auth_repository.dart';
import '../../../home/presentation/bloc/home_bloc.dart';
import '../../../home/presentation/bloc/home_state.dart';

class MorePage extends StatelessWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: SafeArea(
        child: BlocBuilder<HomeBloc, HomeState>(
          builder: (context, state) {
            final profile = state is HomeLoaded ? state.profile : null;
            final name = profile?.driverName ?? '';
            final id = profile?.driverID ?? '';
            final initials = _initials(name);

            return Column(
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.fromLTRB(24, 40, 24, 32),
                  child: Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.bgCard,
                          border: Border.all(
                              color: AppColors.accentYellow, width: 1.5),
                        ),
                        child: Center(
                          child: initials.isEmpty
                              ? const Icon(Icons.person,
                                  color: AppColors.textSecondary, size: 32)
                              : Text(
                                  initials,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.accentYellow,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name.isNotEmpty ? name : '—',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              id.isNotEmpty ? 'ID: $id' : '',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close,
                            color: AppColors.textSecondary),
                        onPressed: () => context.pop(),
                      ),
                    ],
                  ),
                ),
                const Divider(color: AppColors.divider, height: 1),
                // Menu items
                Expanded(
                  child: ListView(
                    children: [
                      _MenuItem(
                        icon: Icons.home_outlined,
                        label: AppStrings.home.tr,
                        onTap: () => context.go(AppRoutes.home),
                      ),
                      _MenuItem(
                        icon: Icons.person_outline,
                        label: AppStrings.profile.tr,
                        onTap: () {
                          context.pop();
                          context.push(AppRoutes.profile);
                        },
                      ),
                      _MenuItem(
                        icon: Icons.account_balance_wallet_outlined,
                        label: AppStrings.accounts.tr,
                        onTap: () {
                          context.pop();
                          context.push(AppRoutes.accounts);
                        },
                      ),
                      _MenuItem(
                        icon: Icons.card_giftcard_outlined,
                        label: AppStrings.referEarn.tr,
                        onTap: () {},
                      ),
                      _MenuItem(
                        icon: Icons.local_offer_outlined,
                        label: AppStrings.promos.tr,
                        onTap: () {},
                      ),
                      _MenuItem(
                        icon: Icons.language_outlined,
                        label: AppStrings.language.tr,
                        onTap: () => showLanguagePicker(context),
                      ),
                      _MenuItem(
                        icon: Icons.headset_mic_outlined,
                        label: AppStrings.contactUs.tr,
                        onTap: () {},
                      ),
                      const Divider(color: AppColors.divider, height: 24),
                      _MenuItem(
                        icon: Icons.lock_outline,
                        label: AppStrings.changePassword.tr,
                        onTap: () {
                          context.pop();
                          context.push(AppRoutes.changePassword);
                        },
                      ),
                      _MenuItem(
                        icon: Icons.logout,
                        label: AppStrings.logout.tr,
                        iconColor: AppColors.accentRed,
                        labelColor: AppColors.accentRed,
                        onTap: () async {
                          final confirmed = await showPickCConfirmDialog(
                            context: context,
                            title: AppStrings.logout.tr,
                            message: AppStrings.logoutConfirm.tr,
                            confirmLabel: AppStrings.logout.tr,
                            isDanger: true,
                          );
                          if (confirmed == true && context.mounted) {
                            await context.read<AuthRepository>().logout();
                            if (context.mounted) context.go(AppRoutes.login);
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(' ');
    if (parts.isEmpty || parts[0].isEmpty) return '';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }
}

class _MenuItem extends StatelessWidget {
  const _MenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.iconColor,
    this.labelColor,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? iconColor;
  final Color? labelColor;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: iconColor ?? AppColors.textSecondary, size: 22),
      title: Text(
        label,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: labelColor ?? AppColors.textPrimary,
        ),
      ),
      trailing: Icon(Icons.chevron_right,
          color: iconColor ?? AppColors.textSecondary, size: 20),
      onTap: onTap,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 24, vertical: 2),
    );
  }
}
