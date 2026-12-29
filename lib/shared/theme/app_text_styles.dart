import 'package:flutter/material.dart';
import 'package:health192_patient/shared/theme/app_colors.dart';
import 'package:health192_patient/shared/theme/app_typography.dart';

abstract class AppTextStyles {
  static TextStyle h1({Color color = AppColors.textPrimary}) => AppTypography.font.copyWith(
        fontSize: AppTypography.fontSizeH1,
        fontWeight: AppTypography.bold,
        color: color,
        height: 1.25,
        letterSpacing: -0.5,
      );

  static TextStyle h2({Color color = AppColors.textPrimary}) => AppTypography.font.copyWith(
        fontSize: AppTypography.fontSizeH2,
        fontWeight: AppTypography.bold,
        color: color,
        height: 1.3,
        letterSpacing: -0.3,
      );

  static TextStyle h3({Color color = AppColors.textPrimary}) => AppTypography.font.copyWith(
        fontSize: AppTypography.fontSizeH3,
        fontWeight: AppTypography.semiBold,
        color: color,
        height: 1.35,
      );

  static TextStyle title({Color color = AppColors.textPrimary}) => AppTypography.font.copyWith(
        fontSize: AppTypography.fontSizeTitle,
        fontWeight: AppTypography.semiBold,
        color: color,
        height: 1.4,
      );

  static TextStyle subtitle({Color color = AppColors.textSecondary}) => AppTypography.font.copyWith(
        fontSize: AppTypography.fontSizeSubtitle,
        fontWeight: AppTypography.regular,
        color: color,
        height: 1.45,
      );

  static TextStyle body({Color color = AppColors.textPrimary}) => AppTypography.font.copyWith(
        fontSize: AppTypography.fontSizeBody,
        fontWeight: AppTypography.regular,
        color: color,
        height: 1.5,
      );

  static TextStyle bodyMedium({Color color = AppColors.textPrimary}) => AppTypography.font.copyWith(
        fontSize: AppTypography.fontSizeBody,
        fontWeight: AppTypography.medium,
        color: color,
        height: 1.5,
      );

  static TextStyle bodySmall({Color color = AppColors.textSecondary}) => AppTypography.font.copyWith(
        fontSize: AppTypography.fontSizeBodySmall,
        fontWeight: AppTypography.regular,
        color: color,
        height: 1.4,
      );

  static TextStyle button({Color color = Colors.white}) => AppTypography.font.copyWith(
        fontSize: AppTypography.fontSizeBody,
        fontWeight: AppTypography.bold,
        color: color,
        letterSpacing: 0.2,
      );

  static TextStyle labelTiny({Color color = AppColors.textSecondary}) => AppTypography.font.copyWith(
        fontSize: AppTypography.fontSizeLabelTiny,
        fontWeight: AppTypography.bold,
        color: color,
        letterSpacing: 0.8,
      );

  static TextStyle caption({Color color = AppColors.textSecondary}) => AppTypography.font.copyWith(
        fontSize: AppTypography.fontSizeBodySmall,
        fontWeight: AppTypography.regular,
        color: color,
      );
}
