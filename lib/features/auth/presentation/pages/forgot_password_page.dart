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
import '../../../../core/widgets/pickc_text_field.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _mobileController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  @override
  void dispose() {
    _mobileController.dispose();
    super.dispose();
  }

  void _onSendOtp() {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        setState(() => _isLoading = false);
        context.push(AppRoutes.otp, extra: {'mobile': _mobileController.text.trim()});
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    context.watch<LanguageCubit>();
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: PickCAppBar(title: AppStrings.forgotPassword),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 40),
                const Icon(
                  Icons.lock_reset_outlined,
                  color: AppColors.accentYellow,
                  size: 48,
                ),
                const SizedBox(height: 16),
                Text(
                  AppStrings.resetPassword.tr,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  AppStrings.resetPasswordDescription.tr,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 40),
                PickCTextField(
                  label: AppStrings.mobileNumber.tr,
                  hint: '+91 00000 00000',
                  controller: _mobileController,
                  keyboardType: TextInputType.phone,
                  prefixIcon: Icons.phone_outlined,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _onSendOtp(),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return AppStrings.passwordRequired.tr;
                    if (v.trim().length < 10) return AppStrings.mobileNumber.tr;
                    return null;
                  },
                ),
                const SizedBox(height: 32),
                PickCButton(
                  label: AppStrings.sendOtp.tr,
                  onPressed: _onSendOtp,
                  isLoading: _isLoading,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
