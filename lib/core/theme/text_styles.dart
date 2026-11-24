import 'package:flutter/material.dart';
import 'colors.dart';

class AppText {
  AppText._();

  static const String _font = 'Poppins';

  static const TextStyle display = TextStyle(
      fontFamily: _font, fontSize: 32, fontWeight: FontWeight.w600,
      color: AppColors.textHeading);

  // Screen / welcome heading (Heading 1 in the typography sheet)
  static const TextStyle h1 = TextStyle(
      fontFamily: _font, fontSize: 24, fontWeight: FontWeight.w600,
      height: 28 / 24, color: AppColors.textHeading);

  // Navigation title (Heading 2)
  static const TextStyle h2 = TextStyle(
      fontFamily: _font, fontSize: 20, fontWeight: FontWeight.w600,
      height: 28 / 20, color: AppColors.textHeading);

  // Section heading
  static const TextStyle h3 = TextStyle(
      fontFamily: _font, fontSize: 16, fontWeight: FontWeight.w600,
      height: 24 / 16, color: AppColors.textHeading);

  // Paragraph styles: sizes from the design, regular/bold split estimated
  static const TextStyle paragraphLarge = TextStyle(
      fontFamily: _font, fontSize: 16, fontWeight: FontWeight.w400,
      height: 24 / 16, color: AppColors.textPrimary);
  static const TextStyle paragraphLargeBold = TextStyle(
      fontFamily: _font, fontSize: 16, fontWeight: FontWeight.w600,
      height: 24 / 16, color: AppColors.textPrimary);

  static const TextStyle paragraphMedium = TextStyle(
      fontFamily: _font, fontSize: 14, fontWeight: FontWeight.w400,
      height: 21 / 14, color: AppColors.textPrimary);
  static const TextStyle paragraphMediumBold = TextStyle(
      fontFamily: _font, fontSize: 14, fontWeight: FontWeight.w600,
      height: 21 / 14, color: AppColors.textPrimary);

  static const TextStyle paragraphSmall = TextStyle(
      fontFamily: _font, fontSize: 12, fontWeight: FontWeight.w400,
      height: 16 / 12, color: AppColors.textSecondary);
  static const TextStyle paragraphSmallBold = TextStyle(
      fontFamily: _font, fontSize: 12, fontWeight: FontWeight.w600,
      height: 16 / 12, color: AppColors.textSecondary);

  // Input text and placeholder: Poppins Medium 14/21
  static const TextStyle input = TextStyle(
      fontFamily: _font, fontSize: 14, fontWeight: FontWeight.w500,
      height: 21 / 14, color: AppColors.textPrimary);

  // Primary button label: Poppins Medium 16/24
  static const TextStyle button = TextStyle(
      fontFamily: _font, fontSize: 16, fontWeight: FontWeight.w500,
      height: 24 / 16, color: AppColors.onPrimary);

  // Small link / field label: SemiBold 12/16
  static const TextStyle link = TextStyle(
      fontFamily: _font, fontSize: 12, fontWeight: FontWeight.w600,
      height: 16 / 12, color: AppColors.primaryDeep);

  // Notification badge: Medium 10/17
  static const TextStyle badge = TextStyle(
      fontFamily: _font, fontSize: 10, fontWeight: FontWeight.w500,
      height: 17 / 10, color: AppColors.onPrimary);
}