import 'package:flutter/material.dart';

class AppDimens {
  AppDimens._();

  // Spacing scale found in the design
  static const double s4 = 4;
  static const double s8 = 8;
  static const double s12 = 12;
  static const double s16 = 16;
  static const double s20 = 20;
  static const double s24 = 24;
  static const double s32 = 32;

  // Geometry
  static const double controlHeight = 44;
  static const double radius = 15; // buttons, inputs, cards
  static const double radiusPanel = 30; // large white auth panel
  static const double cardPadding = 16;
  static const double summaryPadding = 20;
  static const double inputInset = 12;
  static const double screenPadding = 24;

  // Soft card shadow: 0/5, blur 30, black 5%
  static const List<BoxShadow> cardShadow = [
    BoxShadow(
      color: Color(0x0D000000),
      offset: Offset(0, 5),
      blurRadius: 30,
    ),
  ];
}