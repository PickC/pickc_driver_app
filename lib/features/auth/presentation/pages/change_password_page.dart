import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/bloc/language/language_cubit.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/l10n/app_translations.dart';
import '../../../../core/widgets/pickc_app_bar.dart';
import '../../../../core/widgets/pickc_button.dart';
import '../../../../core/widgets/pickc_text_field.dart';
import '../../../driver/data/repositories/driver_repository.dart';
import '../../../home/presentation/bloc/home_bloc.dart';
import '../../../home/presentation/bloc/home_state.dart';

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _newPwController = TextEditingController();
  final _confirmPwController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _newPwController.dispose();
    _confirmPwController.dispose();
    super.dispose();
  }

  Future<void> _onChangePassword() async {
    if (!_formKey.currentState!.validate()) return;

    final state = context.read<HomeBloc>().state;
    final driverId = state is HomeLoaded ? state.profile.driverID : null;
    if (driverId == null || driverId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppStrings.driverIdNotAvailable.tr)),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      await context.read<DriverRepository>().changePassword(
            driverId: driverId,
            newPassword: _newPwController.text.trim(),
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppStrings.passwordChanged.tr)),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    context.watch<LanguageCubit>();
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: PickCAppBar(title: AppStrings.changePassword),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                const SizedBox(height: 32),
                PickCTextField(
                  label: AppStrings.newPassword.tr,
                  hint: AppStrings.enterNewPassword.tr,
                  controller: _newPwController,
                  isPassword: true,
                  prefixIcon: Icons.lock_outline,
                  textInputAction: TextInputAction.next,
                  validator: (v) {
                    if (v == null || v.isEmpty) return AppStrings.passwordRequired.tr;
                    if (v.length < 6) return AppStrings.passwordTooShort.tr;
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                PickCTextField(
                  label: AppStrings.confirmPassword.tr,
                  hint: AppStrings.enterConfirmPassword.tr,
                  controller: _confirmPwController,
                  isPassword: true,
                  prefixIcon: Icons.lock_outline,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _onChangePassword(),
                  validator: (v) {
                    if (v == null || v.isEmpty) return AppStrings.passwordRequired.tr;
                    if (v != _newPwController.text) return AppStrings.passwordsDontMatch.tr;
                    return null;
                  },
                ),
                const SizedBox(height: 40),
                PickCButton(
                  label: AppStrings.changePassword.tr,
                  onPressed: _onChangePassword,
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
