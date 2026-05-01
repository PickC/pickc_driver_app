import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../l10n/app_translations.dart';
import 'language_state.dart';

class LanguageCubit extends Cubit<LanguageState> {
  static const _prefKey = 'selected_language';

  LanguageCubit()
      : super(const LanguageState(
          locale: Locale('en', 'US'),
          languageCode: 'en',
        ));

  // Called once at app startup — loads the saved preference.
  Future<void> loadSaved() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_prefKey) ?? 'en';
    _apply(code, save: false);
  }

  // Instantly switches the entire app — no logout needed.
  Future<void> changeLanguage(String code) => _apply(code, save: true);

  Future<void> _apply(String code, {required bool save}) async {
    Locale locale;
    String localeKey;

    switch (code) {
      case 'hi':
        locale = const Locale('hi', 'IN');
        localeKey = 'hi_IN';
      case 'te':
        locale = const Locale('te', 'IN');
        localeKey = 'te_IN';
      default:
        code = 'en';
        locale = const Locale('en', 'US');
        localeKey = 'en_US';
    }

    // Update in-memory lookup so all .tr calls return the new language
    setAppLocale(localeKey);

    if (save) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefKey, code);
    }

    emit(LanguageState(locale: locale, languageCode: code));
  }
}
