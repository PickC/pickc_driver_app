import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Backgrounds
  static const Color bgPrimary = Color(0xFF0A0A0A);
  static const Color bgCard = Color(0xFF1C1C1E);
  static const Color bgSurface = Color(0xFF2C2C2E);
  static const Color bgOverlay = Color(0x99000000);

  // Brand
  static const Color accentYellow = Color(0xFFF8F206); // PickC brand yellow
  static const Color accentGreen = Color(0xFF34C759);
  static const Color accentRed = Color(0xFFFF3B30);
  static const Color accentBlue = Color(0xFF0D3E69);

  // Text
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF8E8E93);
  static const Color textHint = Color(0xFF636366);
  static const Color textOnYellow = Color(0xFF0A0A0A);
  static const Color textError = Color(0xFFFF3B30);

  // Dividers / Borders
  static const Color divider = Color(0xFF3A3A3C);
  static const Color border = Color(0xFF48484A);

  // Status (matching old app palette)
  static const Color statusConfirmed = Color(0xFFC9BB00);
  static const Color statusCancelled = Color(0xFFFF5D51);
  static const Color statusCompleted = Color(0xFF80FF7C);
  static const Color statusPending = Color(0xFF7085FF);

  // Duty status
  static const Color dutyOn = Color(0xFF34C759);
  static const Color dutyOff = Color(0xFF636366);

  // Map
  static const Color mapRoute = Color(0xFFF8F206);
  static const Color mapRouteAlt = Color(0xFF0D3E69);
}
