import 'package:flutter/material.dart';
import 'package:health192_patient/shared/theme/app_colors.dart';
import 'package:health192_patient/shared/theme/app_radius.dart';
import 'package:health192_patient/shared/theme/app_text_styles.dart';

enum AppStatusType { success, warning, error, info }

class StatusChip extends StatelessWidget {
  final String label;
  final AppStatusType type;

  const StatusChip({
    super.key,
    required this.label,
    this.type = AppStatusType.info,
  });

  // Resolve the background color based on the status type.
  Color get _bg {
    switch (type) {
      case AppStatusType.success:
        return AppColors.successLight;
      case AppStatusType.warning:
        return AppColors.warningLight;
      case AppStatusType.error:
        return AppColors.errorLight;
      case AppStatusType.info:
        return AppColors.infoLight;
    }
  }

  // Resolve the foreground color based on the status type.
  Color get _fg {
    switch (type) {
      case AppStatusType.success:
        return AppColors.success;
      case AppStatusType.warning:
        return AppColors.warning;
      case AppStatusType.error:
        return AppColors.error;
      case AppStatusType.info:
        return AppColors.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Build the reusable status chip with its type-specific colors and styling.
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: _bg,
        borderRadius: AppRadius.borderRadiusPill,
      ),
      child: Text(
        label,
        style: AppTextStyles.bodySmall(color: _fg).copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}