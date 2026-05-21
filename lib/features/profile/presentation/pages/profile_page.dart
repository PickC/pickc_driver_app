import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/bloc/language/language_cubit.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/l10n/app_translations.dart';
import '../../../../core/utils/app_router.dart';
import '../../../../core/widgets/pickc_app_bar.dart';
import '../../../../core/widgets/pickc_button.dart';
import '../../../../core/widgets/pickc_card.dart';
import '../../../driver/data/models/driver_profile.dart';
import '../../../home/presentation/bloc/home_bloc.dart';
import '../../../home/presentation/bloc/home_state.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    context.watch<LanguageCubit>();
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        final profile =
            state is HomeLoaded ? state.profile : null;

        return Scaffold(
          backgroundColor: AppColors.bgPrimary,
          appBar: PickCAppBar(title: AppStrings.myProfile),
          body: SafeArea(
            child: profile == null
                ? const Center(
                    child: CircularProgressIndicator(
                        color: AppColors.accentYellow),
                  )
                : _ProfileBody(profile: profile),
          ),
        );
      },
    );
  }
}

class _ProfileBody extends StatelessWidget {
  const _ProfileBody({required this.profile});
  final DriverProfile profile;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const SizedBox(height: 16),

          // ── Avatar ──────────────────────────────────────────────────────
          Stack(
            alignment: Alignment.bottomRight,
            children: [
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.bgCard,
                  border: Border.all(color: AppColors.accentYellow, width: 2),
                ),
                child: Center(
                  child: Text(
                    _initials(profile.driverName),
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: AppColors.accentYellow,
                    ),
                  ),
                ),
              ),
              if (profile.isVerified)
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: AppColors.accentGreen,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.verified,
                      size: 16, color: Colors.white),
                ),
            ],
          ),
          const SizedBox(height: 12),

          // ── Name & ID ───────────────────────────────────────────────────
          Text(
            profile.driverName,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'ID: ${profile.driverID}',
                style: const TextStyle(
                    fontSize: 13, color: AppColors.textSecondary),
              ),
              if (profile.isVerified) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.accentGreen.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: AppColors.accentGreen.withValues(alpha: 0.4)),
                  ),
                  child: const Text(
                    'Verified',
                    style: TextStyle(
                        fontSize: 11,
                        color: AppColors.accentGreen,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 24),

          // ── Contact & Vehicle ───────────────────────────────────────────
          PickCCard(
            child: Column(
              children: [
                _InfoRow(
                  label: 'Mobile',
                  value: profile.mobileNo,
                  icon: Icons.phone_outlined,
                ),
                if (profile.phoneNo != null &&
                    profile.phoneNo!.isNotEmpty &&
                    profile.phoneNo != profile.mobileNo) ...[
                  const Divider(height: 16, color: AppColors.divider),
                  _InfoRow(
                    label: 'Alt. Phone',
                    value: profile.phoneNo!,
                    icon: Icons.phone_callback_outlined,
                  ),
                ],
                const Divider(height: 16, color: AppColors.divider),
                _InfoRow(
                  label: 'Vehicle No.',
                  value: profile.vehicleNo,
                  icon: Icons.local_shipping_outlined,
                ),
                if (profile.vehicleTypeName != null &&
                    profile.vehicleTypeName!.isNotEmpty) ...[
                  const Divider(height: 16, color: AppColors.divider),
                  _InfoRow(
                    label: 'Vehicle Type',
                    value: profile.vehicleTypeName!,
                    icon: Icons.category_outlined,
                  ),
                ],
                if (profile.vehicleGroupName != null &&
                    profile.vehicleGroupName!.isNotEmpty) ...[
                  const Divider(height: 16, color: AppColors.divider),
                  _InfoRow(
                    label: 'Vehicle Group',
                    value: profile.vehicleGroupName!,
                    icon: Icons.local_shipping_outlined,
                  ),
                ],
                if (profile.licenseNo != null &&
                    profile.licenseNo!.isNotEmpty) ...[
                  const Divider(height: 16, color: AppColors.divider),
                  _InfoRow(
                    label: 'License No.',
                    value: profile.licenseNo!,
                    icon: Icons.credit_card_outlined,
                  ),
                ],
                if (profile.vehicleRCNo != null &&
                    profile.vehicleRCNo!.isNotEmpty) ...[
                  const Divider(height: 16, color: AppColors.divider),
                  _InfoRow(
                    label: 'Vehicle RC',
                    value: profile.vehicleRCNo!,
                    icon: Icons.article_outlined,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ── Personal Details ─────────────────────────────────────────────
          if (_hasPersonalDetails(profile))
            PickCCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: Text(
                      'Personal Details',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  if (profile.fatherName != null &&
                      profile.fatherName!.isNotEmpty)
                    _InfoRow(
                      label: "Father's Name",
                      value: profile.fatherName!,
                      icon: Icons.person_outline,
                    ),
                  if (profile.dateOfBirth != null) ...[
                    const Divider(height: 16, color: AppColors.divider),
                    _InfoRow(
                      label: 'Date of Birth',
                      value: _formatDate(profile.dateOfBirth!),
                      icon: Icons.cake_outlined,
                    ),
                  ],
                  if (profile.placeOfBirth != null &&
                      profile.placeOfBirth!.isNotEmpty) ...[
                    const Divider(height: 16, color: AppColors.divider),
                    _InfoRow(
                      label: 'Place of Birth',
                      value: profile.placeOfBirth!,
                      icon: Icons.location_city_outlined,
                    ),
                  ],
                  if (profile.nationality != null &&
                      profile.nationality!.isNotEmpty) ...[
                    const Divider(height: 16, color: AppColors.divider),
                    _InfoRow(
                      label: 'Nationality',
                      value: profile.nationality!,
                      icon: Icons.flag_outlined,
                    ),
                  ],
                ],
              ),
            ),
          const SizedBox(height: 16),

          // ── Documents ────────────────────────────────────────────────────
          if (profile.panNo != null && profile.panNo!.isNotEmpty ||
              profile.aadharCardNo != null &&
                  profile.aadharCardNo!.isNotEmpty &&
                  profile.aadharCardNo != 'none')
            PickCCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: Text(
                      'Documents',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  if (profile.panNo != null && profile.panNo!.isNotEmpty)
                    _InfoRow(
                      label: 'PAN No.',
                      value: profile.panNo!,
                      icon: Icons.credit_card_outlined,
                    ),
                  if (profile.aadharCardNo != null &&
                      profile.aadharCardNo!.isNotEmpty &&
                      profile.aadharCardNo != 'none') ...[
                    if (profile.panNo != null && profile.panNo!.isNotEmpty)
                      const Divider(height: 16, color: AppColors.divider),
                    _InfoRow(
                      label: 'Aadhar No.',
                      value: profile.aadharCardNo!,
                      icon: Icons.badge_outlined,
                    ),
                  ],
                ],
              ),
            ),
          const SizedBox(height: 20),

          // ── Actions ──────────────────────────────────────────────────────
          PickCButton(
            label: AppStrings.changePassword.tr,
            onPressed: () => context.push(AppRoutes.changePassword),
            variant: PickCButtonVariant.secondary,
            icon: Icons.lock_outline,
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  bool _hasPersonalDetails(DriverProfile p) =>
      (p.fatherName != null && p.fatherName!.isNotEmpty) ||
      p.dateOfBirth != null ||
      (p.placeOfBirth != null && p.placeOfBirth!.isNotEmpty) ||
      (p.nationality != null && p.nationality!.isNotEmpty);

  String _initials(String name) {
    final parts = name.trim().split(' ');
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  String _formatDate(DateTime dt) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${dt.day.toString().padLeft(2, '0')} ${months[dt.month - 1]} ${dt.year}';
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.bgSurface,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 18, color: AppColors.accentYellow),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.4,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
