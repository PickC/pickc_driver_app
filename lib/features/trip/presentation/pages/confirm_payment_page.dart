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

class ConfirmPaymentPage extends StatefulWidget {
  const ConfirmPaymentPage({
    super.key,
    this.tripId,
    this.bookingNo,
    this.locationFrom,
    this.locationTo,
  });

  final String? tripId;
  final String? bookingNo;
  final String? locationFrom;
  final String? locationTo;

  @override
  State<ConfirmPaymentPage> createState() => _ConfirmPaymentPageState();
}

class _ConfirmPaymentPageState extends State<ConfirmPaymentPage> {
  String _selectedPayment = AppStrings.cash;
  bool _isLoading = false;

  void _onConfirm() {
    setState(() => _isLoading = true);
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        setState(() => _isLoading = false);
        context.go(AppRoutes.home);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    context.watch<LanguageCubit>();
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: PickCAppBar(title: AppStrings.tripSummary),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Trip Summary Card
              PickCCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.tripSummary.tr,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    PickCInfoRow(
                      label: AppStrings.distance.tr,
                      value: '12.5 km',
                      icon: Icons.straighten_outlined,
                    ),
                    const Divider(height: 12, color: AppColors.divider),
                    PickCInfoRow(
                      label: AppStrings.duration.tr,
                      value: '45 min',
                      icon: Icons.timer_outlined,
                    ),
                    const Divider(height: 12, color: AppColors.divider),
                    PickCInfoRow(
                      label: AppStrings.cargo.tr,
                      value: 'Electronics',
                      icon: Icons.inventory_2_outlined,
                    ),
                    const Divider(height: 12, color: AppColors.divider),
                    PickCInfoRow(
                      label: AppStrings.from.tr,
                      value: 'Mahalaxmi, Mumbai',
                      icon: Icons.radio_button_checked,
                    ),
                    const Divider(height: 12, color: AppColors.divider),
                    PickCInfoRow(
                      label: AppStrings.to.tr,
                      value: 'Andheri West, Mumbai',
                      icon: Icons.location_on_outlined,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Amount Card
              PickCCard(
                backgroundColor: AppColors.accentYellow.withValues(alpha: 0.08),
                borderColor: AppColors.accentYellow.withValues(alpha: 0.3),
                child: Row(
                  children: [
                    const Text(
                      AppStrings.rupeeSymbol,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: AppColors.accentYellow,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Text(
                      '850',
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.w800,
                        color: AppColors.accentYellow,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      AppStrings.amount.tr,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Payment Type Card
              PickCCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.paymentType.tr,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildPaymentOption(AppStrings.cash),
                    _buildPaymentOption(AppStrings.online),
                    _buildPaymentOption(AppStrings.credit),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              PickCButton(
                label: AppStrings.confirmPayment.tr,
                onPressed: _onConfirm,
                isLoading: _isLoading,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentOption(String type) {
    final bool selected = _selectedPayment == type;
    return InkWell(
      onTap: () => setState(() => _selectedPayment = type),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? AppColors.accentYellow : AppColors.textSecondary,
                  width: 2,
                ),
              ),
              child: selected
                  ? Center(
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.accentYellow,
                        ),
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            Text(
              type.tr,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
