
import 'package:flutter/material.dart';
import 'package:health192_patient/shared/theme/app_colors.dart';
import 'package:health192_patient/shared/theme/app_radius.dart';
import 'package:health192_patient/shared/theme/app_spacing.dart';
import 'package:health192_patient/shared/theme/app_text_styles.dart';

class AppTextField extends StatelessWidget {
  final String? label;
  final String? hintText;
  final String? initialValue;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validator;
  final TextInputType keyboardType;
  final bool obscureText;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final bool readOnly;
  final VoidCallback? onTap;
  final int maxLines;
  final bool compact;

  const AppTextField({
    super.key,
    this.label,
    this.hintText,
    this.initialValue,
    this.controller,
    this.onChanged,
    this.validator,
    this.keyboardType = TextInputType.text,
    this.obscureText = false,
    this.prefixIcon,
    this.suffixIcon,
    this.readOnly = false,
    this.onTap,
    this.maxLines = 1,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null) ...[
          Text(
            label!.toUpperCase(),
            style: AppTextStyles.labelTiny().copyWith(
              fontSize: compact ? 10 : null,
              color: compact ? Colors.black87 : null,
            ),
          ),
          if (compact)
            const SizedBox(height: 4)
          else
            AppSpacing.gapVerticalXs,
        ],
        TextFormField(
          controller: controller,
          initialValue: initialValue,
          onChanged: onChanged,
          validator: validator,
          keyboardType: keyboardType,
          obscureText: obscureText,
          readOnly: readOnly,
          onTap: onTap,
          maxLines: maxLines,
          style: AppTextStyles.body().copyWith(
            fontSize: compact ? 11 : null,
          ),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: AppTextStyles.body(
              color: AppColors.textMuted,
            ).copyWith(
              fontSize: compact ? 11 : null,
            ),
            filled: true,
            fillColor: AppColors.inputBackground,
            prefixIcon: prefixIcon != null
                ? Padding(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 8 : 12,
              ),
              child: IconTheme(
                data: IconThemeData(
                  color: AppColors.textSecondary,
                  size: compact ? 16 : 20,
                ),
                child: prefixIcon!,
              ),
            )
                : null,
            suffixIcon: suffixIcon != null
                ? Padding(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 8 : 12,
              ),
              child: IconTheme(
                data: IconThemeData(
                  color: AppColors.textSecondary,
                  size: compact ? 16 : 20,
                ),
                child: suffixIcon!,
              ),
            )
                : null,
            contentPadding: EdgeInsets.symmetric(
              horizontal: compact ? 12 : 16,
              vertical: compact ? 5 : 14,
            ),
            border: const OutlineInputBorder(
              borderRadius: AppRadius.borderRadiusInput,
              borderSide: BorderSide(
                color: AppColors.border,
                width: 1,
              ),
            ),
            enabledBorder: const OutlineInputBorder(
              borderRadius: AppRadius.borderRadiusInput,
              borderSide: BorderSide(
                color: AppColors.border,
                width: 1,
              ),
            ),
            focusedBorder: const OutlineInputBorder(
              borderRadius: AppRadius.borderRadiusInput,
              borderSide: BorderSide(
                color: AppColors.primary,
                width: 1.5,
              ),
            ),
            errorBorder: const OutlineInputBorder(
              borderRadius: AppRadius.borderRadiusInput,
              borderSide: BorderSide(
                color: AppColors.error,
                width: 1,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

