import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/otp_page.dart';
import '../../features/auth/presentation/pages/forgot_password_page.dart';
import '../../features/auth/presentation/pages/change_password_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/booking/data/models/booking.dart';
import '../../features/booking/presentation/pages/booking_detail_page.dart';
import '../../features/trip/presentation/pages/active_trip_page.dart';
import '../../features/trip/presentation/pages/confirm_payment_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/accounts/presentation/pages/accounts_page.dart';
import '../../features/more/presentation/pages/more_page.dart';

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String otp = '/otp';
  static const String forgotPassword = '/forgot-password';
  static const String changePassword = '/change-password';
  static const String home = '/home';
  static const String bookingDetail = '/booking-detail';
  static const String activeTrip = '/active-trip';
  static const String confirmPayment = '/confirm-payment';
  static const String profile = '/profile';
  static const String accounts = '/accounts';
  static const String more = '/more';
}

final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.splash,
  debugLogDiagnostics: true,
  routes: [
    GoRoute(
      path: AppRoutes.splash,
      builder: (context, state) => const SplashPage(),
    ),
    GoRoute(
      path: AppRoutes.login,
      builder: (context, state) => const LoginPage(),
    ),
    GoRoute(
      path: AppRoutes.otp,
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        return OtpPage(mobile: extra?['mobile'] ?? '');
      },
    ),
    GoRoute(
      path: AppRoutes.forgotPassword,
      builder: (context, state) => const ForgotPasswordPage(),
    ),
    GoRoute(
      path: AppRoutes.changePassword,
      builder: (context, state) => const ChangePasswordPage(),
    ),
    GoRoute(
      path: AppRoutes.home,
      builder: (context, state) => const HomePage(),
    ),
    GoRoute(
      path: AppRoutes.bookingDetail,
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        final booking = extra?['booking'] as Booking?;
        return BookingDetailPage(booking: booking);
      },
    ),
    GoRoute(
      path: AppRoutes.activeTrip,
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        final booking = extra?['booking'] as Booking?;
        final otp = extra?['otp'] as String?;
        return ActiveTripPage(booking: booking, otp: otp);
      },
    ),
    GoRoute(
      path: AppRoutes.confirmPayment,
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        return ConfirmPaymentPage(
          tripId: extra?['tripId'] as String?,
          bookingNo: extra?['bookingNo'] as String?,
          locationFrom: extra?['locationFrom'] as String?,
          locationTo: extra?['locationTo'] as String?,
        );
      },
    ),
    GoRoute(
      path: AppRoutes.profile,
      builder: (context, state) => const ProfilePage(),
    ),
    GoRoute(
      path: AppRoutes.accounts,
      builder: (context, state) => const AccountsPage(),
    ),
    GoRoute(
      path: AppRoutes.more,
      builder: (context, state) => const MorePage(),
    ),
  ],
  errorBuilder: (context, state) => Scaffold(
    backgroundColor: const Color(0xFF0A0A0A),
    body: Center(
      child: Text(
        'Page not found: ${state.uri}',
        style: const TextStyle(color: Colors.white),
      ),
    ),
  ),
);
