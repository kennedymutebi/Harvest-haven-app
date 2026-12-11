import 'package:flutter/material.dart';
import 'package:harvest_haven_mobile/core/theme/app_dimens.dart';
import 'package:harvest_haven_mobile/core/theme/colors.dart';
import 'package:harvest_haven_mobile/core/theme/text_styles.dart';

/// Screen shell: green header with back + title, white panel (30px top
/// radius) holding the content, optional decorative wave at the bottom.
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    required this.child,
    this.title,
    this.showBack = true,
    this.onBack,
    this.showWave = false,
    this.showBottomBand = false,
    this.bottomNavigationBar,
  });

  final Widget child;
  final String? title;
  final bool showBack;
  final VoidCallback? onBack;
  final bool showWave;
  final bool showBottomBand;
  final Widget? bottomNavigationBar;

  // ESTIMATED header colors, replace with Figma values if different.
  static const _headerGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF52B788), Color(0xFF97D4B5)],
    stops: [0.0, 0.16], // after 16% of the screen it stays the end color
  );

  @override
  Widget build(BuildContext context) {
    final keyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;

    return Scaffold(
      bottomNavigationBar: bottomNavigationBar,
      body: Container(
        decoration: const BoxDecoration(gradient: _headerGradient),
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                  AppDimens.s16,
                  MediaQuery.of(context).padding.top + AppDimens.s16,
                  AppDimens.s16,
                  AppDimens.s32),
              child: SizedBox(
                height: 32,
                child: Row(
                  children: [
                    if (showBack)
                      GestureDetector(
                        onTap: onBack ??
                            () => Navigator.of(context).maybePop(),
                        child: const Icon(Icons.chevron_left,
                            color: Colors.white, size: 32),
                      ),
                    if (title != null) ...[
                      const SizedBox(width: AppDimens.s8),
                      Text(title!,
                          style:
                              AppText.h2.copyWith(color: Colors.white)),
                    ],
                  ],
                ),
              ),
            ),
            Expanded(
              child: Stack(
                children: [
                  if (showBottomBand && !keyboardOpen)
                    const Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: 72,
                      child: ColoredBox(color: AppColors.primaryDeep),
                    ),
                  Positioned.fill(
                    bottom: (showBottomBand && !keyboardOpen) ? 28 : 0,
                    child: Container(
                      width: double.infinity,
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: (showBottomBand && !keyboardOpen)
                            ? BorderRadius.circular(AppDimens.radiusPanel)
                            : const BorderRadius.vertical(
                                top: Radius.circular(AppDimens.radiusPanel),
                              ),
                      ),
                      child: Stack(
                        children: [
                          if (showWave && !keyboardOpen)
                            const Positioned(
                              left: 0,
                              right: 0,
                              bottom: 0,
                              child: IgnorePointer(child: AppWave()),
                            ),
                          Positioned.fill(
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.all(
                                  AppDimens.screenPadding),
                              child: child,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Decorative green wave (about 430 x 110 in the design).
class AppWave extends StatelessWidget {
  const AppWave({super.key});

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: _WaveClipper(),
      child: Container(
        height: 110,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF4CA5A2),
              Color(0xFFD8EFE3),
              Color(0xFF40916C),
            ],
            stops: [0.0, 0.3, 0.65],
          ),
        ),
      ),
    );
  }
}

class _WaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;
    return Path()
      ..moveTo(0, h * 0.55)
      ..cubicTo(w * 0.25, h * 0.62, w * 0.4, h * 0.8, w * 0.6, h * 0.45)
      ..cubicTo(w * 0.75, h * 0.15, w * 0.9, h * 0.05, w, h * 0.25)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}