import 'package:flutter/material.dart';
import 'package:harvest_haven_mobile/core/theme/colors.dart';

/// Circle with the illustration inside and colored dots around it.
class AuthIllustration extends StatelessWidget {
  const AuthIllustration({
    super.key,
    required this.assetPath,
    required this.fallbackIcon,
    this.fallbackWidget,
    this.circleColor = const Color(0xFFE4E3FF),
  });

  final String assetPath;
  final IconData fallbackIcon;
  final Widget? fallbackWidget;
  final Color circleColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 240,
      height: 210,
      child: Stack(
        children: [
          Center(
            child: Container(
              width: 170,
              height: 170,
              decoration:
                  BoxDecoration(color: circleColor, shape: BoxShape.circle),
            ),
          ),
          Center(
            child: SizedBox(
              width: 100,
              height: 100,
              child: Image.asset(
                assetPath,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) =>
                    fallbackWidget ??
                    Icon(fallbackIcon, size: 72, color: AppColors.primaryDeep),
              ),
            ),
          ),
          _dot(left: 112, top: 6, size: 10, color: const Color(0xFF3629B7)),
          _dot(right: 14, top: 18, size: 26, color: AppColors.badge),
          _dot(left: 20, top: 74, size: 10, color: const Color(0xFF5ED4BD)),
          _dot(left: 55, bottom: 18, size: 20, color: const Color(0xFFFFAF2A)),
          _dot(right: 38, bottom: 30, size: 10, color: const Color(0xFF0890FE)),
        ],
      ),
    );
  }

  Widget _dot({
    double? left,
    double? right,
    double? top,
    double? bottom,
    required double size,
    required Color color,
  }) {
    return Positioned(
      left: left,
      right: right,
      top: top,
      bottom: bottom,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    );
  }
}
