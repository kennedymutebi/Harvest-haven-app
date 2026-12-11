import 'package:flutter/material.dart';
import 'package:harvest_haven_mobile/core/theme/app_dimens.dart';
import 'package:harvest_haven_mobile/core/theme/colors.dart';
import 'package:harvest_haven_mobile/core/theme/text_styles.dart';
import 'package:harvest_haven_mobile/core/widgets/app_button.dart';
import 'package:harvest_haven_mobile/features/targets/presentation/widgets/confetti_check_badge.dart';

/// Confirmation screen shown after creating a savings target, matching Figma
/// `Transfer Money#3.png`.
class TargetCreatedPage extends StatelessWidget {
  const TargetCreatedPage({
    super.key,
    required this.targetName,
    required this.onClose,
  });

  final String targetName;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final displayTitle = targetName.trim().isEmpty
        ? 'Savings target has been set'
        : '${targetName.trim()} target has been set';

    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppDimens.screenPadding),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: (constraints.maxHeight - AppDimens.screenPadding * 2)
                    .clamp(0.0, double.infinity),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SizedBox(height: AppDimens.s24),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const ConfettiCheckBadge(size: 160),
                      const SizedBox(height: AppDimens.s24),
                      Text(
                        displayTitle,
                        textAlign: TextAlign.center,
                        style: AppText.h1.copyWith(
                          color: AppColors.textHeading,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(
                      top: AppDimens.s32,
                      bottom: AppDimens.s16,
                    ),
                    child: AppButton(label: 'Close', onPressed: onClose),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
