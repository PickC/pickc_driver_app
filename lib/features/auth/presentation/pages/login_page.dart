import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/l10n/app_translations.dart';
import '../../../../core/utils/app_router.dart';
import '../../../../core/utils/map_service.dart';
import '../../../../core/widgets/language_picker.dart';
import '../../../../core/widgets/pickc_button.dart';
import '../../../../core/widgets/pickc_text_field.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _driverIdController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _driverIdController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _onSignIn() async {
    if (!_formKey.currentState!.validate()) return;

    double? lat, lng;
    try {
      final position = await MapService.getCurrentPosition();
      lat = position?.latitude;
      lng = position?.longitude;
    } catch (_) {}

    if (!mounted) return;
    context.read<AuthBloc>().add(
          AuthLoginRequested(
            driverId: _driverIdController.text.trim(),
            password: _passwordController.text,
            latitude: lat,
            longitude: lng,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthAuthenticated) {
          context.go(AppRoutes.home);
        } else if (state is AuthFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.accentRed,
            ),
          );
        }
      },
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          return Scaffold(
            backgroundColor: AppColors.bgPrimary,
            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const SizedBox(height: 60),
                      // Logo
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.accentYellow.withValues(alpha: 0.3),
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.asset(
                            'assets/images/pickclogo.jpg',
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.local_shipping,
                              color: AppColors.accentYellow,
                              size: 40,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        AppStrings.appName.tr,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.accentYellow,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        AppStrings.signIn.tr,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 48),
                      PickCTextField(
                        label: AppStrings.driverId.tr,
                        hint: AppStrings.enterDriverId.tr,
                        controller: _driverIdController,
                        prefixIcon: Icons.badge_outlined,
                        textInputAction: TextInputAction.next,
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? AppStrings.driverIdRequired.tr
                            : null,
                      ),
                      const SizedBox(height: 20),
                      PickCTextField(
                        label: AppStrings.password.tr,
                        hint: AppStrings.enterPassword.tr,
                        controller: _passwordController,
                        isPassword: true,
                        prefixIcon: Icons.lock_outline,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _onSignIn(),
                        validator: (v) => (v == null || v.isEmpty)
                            ? AppStrings.passwordRequired.tr
                            : null,
                      ),
                      const SizedBox(height: 32),
                      PickCButton(
                        label: AppStrings.signIn.tr,
                        onPressed: _onSignIn,
                        isLoading: state is AuthLoading,
                      ),
                      const SizedBox(height: 20),
                      GestureDetector(
                        onTap: () => context.push(AppRoutes.forgotPassword),
                        child: Text(
                          AppStrings.forgotPassword.tr,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.accentYellow,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(height: 40),
                      // ── Language selector ──────────────────────────────
                      TextButton.icon(
                        onPressed: () => showLanguagePicker(context),
                        icon: const Icon(
                          Icons.language,
                          color: AppColors.textSecondary,
                          size: 18,
                        ),
                        label: Text(
                          AppStrings.chooseLanguage.tr,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
