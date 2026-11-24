import 'package:flutter/material.dart';

/// All colors come from the Figma file. Change values HERE only.
class AppColors {
  AppColors._();

  // Brand greens
  static const Color primary = Color(0xFF52B788);
  static const Color primaryDark = Color(0xFF40916C);
  static const Color primaryDeep = Color(0xFF2D6A4F); // links, dark surfaces
  static const Color primaryLight = Color(0xFFD8EFE3);

  // Standard primary gradient (buttons, active tabs): top to bottom
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF52B788), Color(0xFFD8EFE3), Color(0xFF40916C)],
    stops: [0.0, 0.2585, 0.6520],
  );

  // Backgrounds and surfaces
  static const Color background = Color(0xFFFFFDFF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color tile = Color(0xFFF8F8F8); // dashboard tiles
  static const Color inactive = Color(0xFFF2F1F9); // inactive tabs, received chat bubbles

  // Text
  static const Color textPrimary = Color(0xFF343434); // body text
  static const Color textHeading = Color(0xFF060F27); // headings, big amounts
  static const Color textSecondary = Color(0xFF828282);
  static const Color textMuted = Color(0xFF979797);
  static const Color placeholder = Color(0xFFCACACA);
  static const Color onPrimary = Color(0xFFFFFFFF);

  // Borders
  static const Color border = Color(0xFFCBCBCB); // inputs
  static const Color divider = Color(0xFFECECEC);
  static const Color cardBorder = Color(0xFFE5E7EB);
  static const Color gridline = Color(0xFFEBECF1);

  // Semantic
  static const Color success = Color(0xFF34C759); // positive amounts
  static const Color danger = Color(0xFFEE2737); // withdrawals
  static const Color badge = Color(0xFFFF4267); // notification badge
  static const Color warning = Color(0xFFF7A219); // progress ring
  static const Color link = Color(0xFF3629B7); // purple links and amounts

  // ESTIMATED: confirm from the Figma button states
  static const Color buttonPressed = Color(0xFF1B5440);
  static const Color buttonDisabled = Color(0xFF6B9783);
}