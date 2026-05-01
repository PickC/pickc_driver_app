import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/language/language_cubit.dart';
import '../bloc/language/language_state.dart';
import '../constants/app_colors.dart';
import '../constants/app_strings.dart';
import '../l10n/app_translations.dart';

/// Shows the language bottom sheet and switches language in-memory instantly.
void showLanguagePicker(BuildContext context) {
  showModalBottomSheet(
    context: context,
    backgroundColor: AppColors.bgCard,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => BlocProvider.value(
      value: context.read<LanguageCubit>(),
      child: const _LanguagePickerSheet(),
    ),
  );
}

class _LanguagePickerSheet extends StatelessWidget {
  const _LanguagePickerSheet();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LanguageCubit, LanguageState>(
      builder: (context, state) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(0, 20, 0, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                AppStrings.selectLanguage.tr,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              _LangOption(
                code: 'en',
                label: 'English',
                selected: state.languageCode == 'en',
              ),
              _LangOption(
                code: 'hi',
                label: 'हिन्दी',
                selected: state.languageCode == 'hi',
              ),
              _LangOption(
                code: 'te',
                label: 'తెలుగు',
                selected: state.languageCode == 'te',
              ),
            ],
          ),
        );
      },
    );
  }
}

class _LangOption extends StatelessWidget {
  const _LangOption({
    required this.code,
    required this.label,
    required this.selected,
  });

  final String code;
  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 24),
      title: Text(
        label,
        style: TextStyle(
          fontSize: 16,
          fontWeight: selected ? FontWeight.bold : FontWeight.w400,
          color: selected ? AppColors.accentYellow : AppColors.textPrimary,
        ),
      ),
      trailing: selected
          ? const Icon(Icons.check_circle, color: AppColors.accentYellow)
          : const Icon(Icons.radio_button_unchecked,
              color: AppColors.textSecondary),
      onTap: () {
        context.read<LanguageCubit>().changeLanguage(code);
        Navigator.pop(context);
      },
    );
  }
}
