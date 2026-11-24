import 'package:flutter/material.dart';
import 'package:harvest_haven_mobile/core/theme/app_dimens.dart';
import 'package:harvest_haven_mobile/core/theme/colors.dart';
import 'package:harvest_haven_mobile/core/theme/text_styles.dart';
import 'package:harvest_haven_mobile/core/widgets/app_scaffold.dart'
    show AppWave;
import 'package:harvest_haven_mobile/core/widgets/organic_blob.dart';

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key, required this.onNext});

  final VoidCallback onNext;

  /// Illustration only (transparent PNG).
  static const assetPath = 'assets/images/onboarding_illustration.png';

  // Figma parent width the blob specs were measured on
  static const _designWidth = 430.0;

  // ESTIMATED: send the exact hex of the top background
  static const _topBackground = Color(0xFFE6F3E8);
  static const _bottomGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF74B497), Color(0xFF40916C)],
    stops: [0.0, 0.35],
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryDark,
      body: Column(
        children: [
          Expanded(flex: 52, child: _buildTop()),
          Expanded(flex: 48, child: _buildBottom()),
        ],
      ),
    );
  }

  Widget _buildTop() {
    return LayoutBuilder(
      builder: (context, c) {
        final k = c.maxWidth / _designWidth; // scale from Figma pixels
        return Container(
          width: double.infinity,
          clipBehavior: Clip.hardEdge,
          decoration: const BoxDecoration(color: _topBackground),
          child: Stack(
            children: [
              // 1. illustration (behind)
              Positioned.fill(
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(AppDimens.s24),
                    child: Image.asset(
                      assetPath,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.savings_outlined,
                        size: 120,
                        color: AppColors.primaryDeep,
                      ),
                    ),
                  ),
                ),
              ),

              // 2. blob 1: EXACT specs (236x237, left 249, top -43)
              Positioned(
                left: 249 * k,
                top: -43 * k,
                child: OrganicBlob(
                  width: 236 * k,
                  height: 237 * k,
                  scale: k,
                ),
              ),

              // 3. blob 2: ESTIMATED from the screenshot, in front of the jar
              Positioned(
                left: -105 * k,
                top: 165 * k,
                child: OrganicBlob(
                  width: 200 * k,
                  height: 200 * k,
                  scale: k,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBottom() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(gradient: _bottomGradient),
      child: Stack(
        children: [
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: IgnorePointer(child: AppWave()),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppDimens.s32, AppDimens.s32, AppDimens.s32, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Spacer(),
                Text(
                  'Twezimbe Development Group',
                  style: AppText.h1.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: AppDimens.s24),
                Text(
                  'Empowering communities through smart savings '
                  'and financial growth. Your trusted partner in '
                  'building a secure future.',
                  style:
                      AppText.paragraphLarge.copyWith(color: Colors.white),
                ),
                const Spacer(flex: 2),
              ],
            ),
          ),
          Positioned(
            right: AppDimens.s24,
            bottom: AppDimens.s24,
            child: SafeArea(
              top: false,
              child: Material(
                color: Colors.white,
                shape: const CircleBorder(),
                child: InkWell(
                  key: const Key('onboarding_next'),
                  customBorder: const CircleBorder(),
                  onTap: onNext,
                  child: const SizedBox(
                    width: 64,
                    height: 64,
                    child: Icon(Icons.arrow_forward_rounded,
                        size: 28, color: Colors.black),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}