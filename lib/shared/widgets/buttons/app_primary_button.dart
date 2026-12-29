
import 'package:flutter/material.dart';
import 'package:health192_patient/shared/theme/app_colors.dart';
import 'package:health192_patient/shared/theme/app_radius.dart';
import 'package:health192_patient/shared/theme/app_shadows.dart';
import 'package:health192_patient/shared/theme/app_text_styles.dart';
import 'package:health192_patient/shared/widgets/animations/pressable_scale.dart';

class AppPrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;
  final IconData? trailingIcon;
  final double height;
  final Color backgroundColor;
  final Color textColor;
  final double? fontSize;
  final double trailingIconSize;

  const AppPrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.icon,
    this.trailingIcon = Icons.arrow_forward_rounded,
    this.height = 54.0,
    this.backgroundColor = AppColors.primaryDark,
    this.textColor = Colors.white,
    this.fontSize,
    this.trailingIconSize = 18,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDisabled = onPressed == null || isLoading;

    return PressableScale(
      onTap: isDisabled ? null : onPressed,
      child: Container(
        height: height,
        width: double.infinity,
        decoration: BoxDecoration(
          color: isDisabled
              ? backgroundColor.withValues(alpha: 0.5)
              : backgroundColor,
          borderRadius: AppRadius.borderRadiusButton,
          boxShadow: isDisabled ? [] : AppShadows.buttonPrimary,
        ),
        child: Center(
          child: isLoading
              ? SizedBox(
            height: 24,
            width: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              valueColor:
              AlwaysStoppedAnimation<Color>(textColor),
            ),
          )
              : Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(
                    icon,
                    color: textColor,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                ],

                Flexible(
                  child: Text(
                    label,
                    style: AppTextStyles.button(
                      color: textColor,
                    ).copyWith(
                      fontSize: fontSize,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                ),

                if (trailingIcon != null) ...[
                  const SizedBox(width: 10),
                  Icon(
                    trailingIcon,
                    color: textColor,
                    size: trailingIconSize,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
