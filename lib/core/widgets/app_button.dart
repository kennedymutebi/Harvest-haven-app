import 'package:flutter/material.dart';
import 'package:harvest_haven_mobile/core/theme/app_dimens.dart';
import 'package:harvest_haven_mobile/core/theme/colors.dart';
import 'package:harvest_haven_mobile/core/theme/text_styles.dart';

/// Primary button. Gradient = default, dark = pressed, faded = disabled
/// (onPressed == null). isLoading keeps the default look and shows a spinner.
class AppButton extends StatefulWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
    this.width,
    this.solidColor,
    this.disabledColor = AppColors.buttonDisabled,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;
  final double? width; // null = full width
  final Color? solidColor;
  final Color disabledColor;

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final disabled = widget.onPressed == null;
    final tappable = !disabled && !widget.isLoading;
    final radius = BorderRadius.circular(AppDimens.radius);
    final useGradient = !disabled && !_pressed && widget.solidColor == null;

    final decoration = BoxDecoration(
      borderRadius: radius,
      gradient: useGradient ? AppColors.primaryGradient : null,
      color: disabled
          ? widget.disabledColor
          : (_pressed ? AppColors.buttonPressed : widget.solidColor),
    );

    final Widget content = widget.isLoading
        ? const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
                strokeWidth: 2, color: AppColors.onPrimary),
          )
        : Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppDimens.s12),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.icon != null) ...[
                    Icon(widget.icon, size: 20, color: AppColors.onPrimary),
                    const SizedBox(width: AppDimens.s8),
                  ],
                  Text(widget.label, style: AppText.button),
                ],
              ),
            ),
          );

    return SizedBox(
      width: widget.width ?? double.infinity,
      height: AppDimens.controlHeight,
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: decoration,
          child: InkWell(
            borderRadius: radius,
            onTap: tappable ? widget.onPressed : null,
            onHighlightChanged: (v) => setState(() => _pressed = v),
            child: Center(child: content),
          ),
        ),
      ),
    );
  }
}

/// Small text link: "Forgot your password ?", "Sign Up".
class AppTextLink extends StatelessWidget {
  const AppTextLink(this.label,
      {super.key, required this.onPressed, this.style});

  final String label;
  final VoidCallback? onPressed;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        padding: EdgeInsets.zero,
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Text(label, style: style ?? AppText.link),
    );
  }
}

/// Round icon button: 44x44 (default) or 32x32.
class AppRoundButton extends StatelessWidget {
  const AppRoundButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.size = 44,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final double size;

  @override
  Widget build(BuildContext context) {
    final disabled = onPressed == null;
    return Material(
      color: Colors.transparent,
      child: Ink(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: disabled ? null : AppColors.primaryGradient,
          color: disabled ? AppColors.buttonDisabled : null,
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: Icon(icon, size: size * 0.5, color: AppColors.onPrimary),
        ),
      ),
    );
  }
}