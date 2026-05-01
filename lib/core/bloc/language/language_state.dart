import 'package:flutter/material.dart';

class LanguageState {
  final Locale locale;
  final String languageCode; // 'en' | 'hi' | 'te'

  const LanguageState({required this.locale, required this.languageCode});
}
