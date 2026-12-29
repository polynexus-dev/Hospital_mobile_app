
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:health192_patient/shared/theme/app_colors.dart';
import 'package:health192_patient/shared/theme/app_text_styles.dart';

class EmptyState extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget? action;
  final double illustrationSize;
  final double? titleFontSize;
  final double? subtitleFontSize;
  final double illustrationTitleSpacing;
  final double titleSubtitleSpacing;
  final double actionSpacing;

  const EmptyState({
    super.key,
    this.title = 'No records found',
    this.subtitle =
    'You have no items listed in this section at the moment.',
    this.action,
    this.illustrationSize = 140,
    this.titleFontSize,
    this.subtitleFontSize,
    this.illustrationTitleSpacing = 24,
    this.titleSubtitleSpacing = 8,
    this.actionSpacing = 24,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              'assets/svg/doctor_illustration.svg',
              width: illustrationSize,
              height: illustrationSize,
            ),

            SizedBox(height: illustrationTitleSpacing),

            Text(
              title,
              style: AppTextStyles.h3().copyWith(
                fontSize: titleFontSize,
              ),
              textAlign: TextAlign.center,
            ),

            SizedBox(height: titleSubtitleSpacing),

            Text(
              subtitle,
              style: AppTextStyles.bodySmall(
                color: AppColors.textSecondary,
              ).copyWith(
                fontSize: subtitleFontSize,
              ),
              textAlign: TextAlign.center,
            ),

            if (action != null) ...[
              SizedBox(height: actionSpacing),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
