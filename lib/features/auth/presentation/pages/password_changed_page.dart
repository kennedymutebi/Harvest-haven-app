import 'package:flutter/material.dart';
import 'package:harvest_haven_mobile/core/theme/app_dimens.dart';
import 'package:harvest_haven_mobile/core/theme/colors.dart';
import 'package:harvest_haven_mobile/core/theme/text_styles.dart';
import 'package:harvest_haven_mobile/core/widgets/app_scaffold.dart';

class PasswordChangedPage extends StatelessWidget {
  const PasswordChangedPage({super.key, required this.onDone});

  /// Called by the back arrow and the system back button.
  final VoidCallback onDone;

  static const imageAsset = 'assets/images/password_changed.png';

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) onDone();
      },
      child: AppScaffold(
        showBack: true,
        onBack: onDone,
        showWave: true,
        child: Column(
          children: [
            const SizedBox(height: AppDimens.s8),
            SizedBox(
              width: 300,
              height: 260,
              child: Image.asset(
                imageAsset,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const Icon(
                  Icons.verified_user_outlined,
                  size: 120,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(height: AppDimens.s24),
            Text(
              'Change password successfully!',
              textAlign: TextAlign.center,
              style: AppText.h3.copyWith(color: AppColors.primaryDeep),
            ),
            const SizedBox(height: AppDimens.s16),
            const Text(
              'You have successfully changed your password.\n'
              'Please use the new password when you sign in.',
              textAlign: TextAlign.center,
              style: AppText.paragraphMedium,
            ),
            const SizedBox(height: 120), // room for the wave
          ],
        ),
      ),
    );
  }
}