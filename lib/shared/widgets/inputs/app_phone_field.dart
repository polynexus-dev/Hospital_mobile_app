import 'package:flutter/material.dart';
import 'package:health192_patient/shared/theme/app_colors.dart';
import 'package:health192_patient/shared/theme/app_radius.dart';
import 'package:health192_patient/shared/theme/app_spacing.dart';
import 'package:health192_patient/shared/theme/app_text_styles.dart';

class AppPhoneField extends StatelessWidget {
  final String? label;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validator;
  final String countryCode;

  const AppPhoneField({
    super.key,
    this.label = 'MOBILE NUMBER',
    this.controller,
    this.onChanged,
    this.validator,
    this.countryCode = '+91',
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
            style: AppTextStyles.labelTiny(),
          ),
          AppSpacing.gapVerticalXs,
        ],

        // Build the reusable mobile number input field with country code and validation.
        TextFormField(
          controller: controller,
          onChanged: onChanged,
          validator: validator,
          keyboardType: TextInputType.phone,
          style: AppTextStyles.body(),
          decoration: InputDecoration(
            hintText: 'Enter 10-digit mobile number',
            hintStyle: AppTextStyles.body(color: AppColors.textMuted),
            filled: true,
            fillColor: AppColors.inputBackground,
            prefixIcon: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              margin: const EdgeInsets.only(right: 8),
              decoration: const BoxDecoration(
                border: Border(
                  right: BorderSide(color: AppColors.border, width: 1),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    '🇮🇳',
                    style: TextStyle(fontSize: 18),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    countryCode,
                    style: AppTextStyles.bodyMedium(),
                  ),
                ],
              ),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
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