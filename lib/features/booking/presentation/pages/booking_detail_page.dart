import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/bloc/language/language_cubit.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/l10n/app_translations.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../core/utils/app_router.dart';
import '../../../../core/widgets/pickc_app_bar.dart';
import '../../../../core/widgets/pickc_button.dart';
import '../../../../core/widgets/pickc_card.dart';
import '../../data/models/booking.dart';
import '../bloc/booking_bloc.dart';
import '../bloc/booking_event.dart';
import '../bloc/booking_state.dart';

class BookingDetailPage extends StatelessWidget {
  const BookingDetailPage({super.key, this.booking});

  final Booking? booking;

  @override
  Widget build(BuildContext context) {
    final b = booking;

    return BlocListener<BookingBloc, BookingState>(
      listener: (context, state) {
        if (state is BookingActionSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.accentGreen,
            ),
          );
          if (state.message == 'Booking confirmed') {
            context.go(AppRoutes.activeTrip,
                extra: {'booking': booking, 'otp': state.otp});
          }
        } else if (state is BookingActionFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.accentRed,
            ),
          );
        }
      },
      child: BlocBuilder<BookingBloc, BookingState>(
        builder: (context, state) {
          final isLoading = state is BookingLoading;
          context.watch<LanguageCubit>();
          return Scaffold(
            backgroundColor: AppColors.bgPrimary,
            appBar: PickCAppBar(title: AppStrings.bookingDetails),
            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    // Booking number badge
                    if (b?.bookingNo.isNotEmpty == true)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: AppColors.accentYellow.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                              color: AppColors.accentYellow.withValues(alpha: 0.3)),
                        ),
                        child: Text(
                          'Booking #${b!.bookingNo}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.accentYellow,
                          ),
                        ),
                      ),

                    // Pickup / Drop card
                    PickCCard(
                      child: Column(
                        children: [
                          _LocationRow(
                            icon: Icons.radio_button_checked,
                            iconColor: AppColors.accentGreen,
                            label: AppStrings.from.tr,
                            address: b?.locationFrom ?? '—',
                          ),
                          const Padding(
                            padding: EdgeInsets.only(left: 11),
                            child: SizedBox(
                              height: 24,
                              child: VerticalDivider(
                                color: AppColors.divider,
                                width: 1,
                                thickness: 1,
                              ),
                            ),
                          ),
                          _LocationRow(
                            icon: Icons.location_on,
                            iconColor: AppColors.accentRed,
                            label: AppStrings.to.tr,
                            address: b?.locationTo ?? '—',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Details card
                    PickCCard(
                      child: Column(
                        children: [
                          PickCInfoRow(
                            label: 'Cargo',
                            value: b?.cargoDescription ?? '—',
                            icon: Icons.inventory_2_outlined,
                          ),
                          if (b?.payLoad != null) ...[
                            const Divider(height: 16, color: AppColors.divider),
                            PickCInfoRow(
                              label: 'Weight / Load',
                              value: b!.payLoad!,
                              icon: Icons.scale_outlined,
                            ),
                          ],
                          if (b?.vehicleType != null) ...[
                            const Divider(height: 16, color: AppColors.divider),
                            PickCInfoRow(
                              label: 'Vehicle Type',
                              value: b!.vehicleType!,
                              icon: Icons.local_shipping_outlined,
                            ),
                          ],
                          if (b?.bookingDate.isNotEmpty == true) ...[
                            const Divider(height: 16, color: AppColors.divider),
                            PickCInfoRow(
                              label: 'Booking Date',
                              value: b!.bookingDate,
                              icon: Icons.calendar_today_outlined,
                            ),
                          ],
                          if (b?.customerMobile != null) ...[
                            const Divider(height: 16, color: AppColors.divider),
                            PickCInfoRow(
                              label: 'Customer Mobile',
                              value: b!.customerMobile!,
                              icon: Icons.phone_outlined,
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Action buttons
                    if (b != null && !b.isConfirm) ...[
                      PickCButton(
                        label: 'ACCEPT BOOKING',
                        isLoading: isLoading,
                        icon: Icons.check_circle_outline,
                        onPressed: () async {
                          final storage = context.read<StorageService>();
                          final userId = await storage.getUserId() ?? '';
                          if (context.mounted) {
                            context.read<BookingBloc>().add(BookingAccepted(
                                  bookingNo: b.bookingNo,
                                  driverID: userId,
                                  vehicleNo: b.vehicleNo ?? '',
                                ));
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      PickCButton(
                        label: 'REJECT',
                        variant: PickCButtonVariant.secondary,
                        isLoading: isLoading,
                        onPressed: () async {
                          final storage = context.read<StorageService>();
                          final userId = await storage.getUserId() ?? '';
                          if (context.mounted) {
                            context.read<BookingBloc>().add(BookingRejected(
                                  bookingNo: b.bookingNo,
                                  driverID: userId,
                                  reason: 'Driver rejected',
                                ));
                            context.pop();
                          }
                        },
                      ),
                    ] else ...[
                      PickCButton(
                        label: AppStrings.navigateToPickup.tr,
                        onPressed: () =>
                            context.go(AppRoutes.activeTrip, extra: {'booking': b}),
                        icon: Icons.navigation_outlined,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _LocationRow extends StatelessWidget {
  const _LocationRow({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.address,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String address;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: iconColor, size: 22),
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
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                address,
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
