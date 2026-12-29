import 'package:flutter/material.dart';
import 'package:health192_patient/shared/theme/app_colors.dart';
import 'package:health192_patient/shared/theme/app_gradients.dart';
import 'package:health192_patient/shared/theme/app_radius.dart';
import 'package:health192_patient/shared/theme/app_text_styles.dart';

class InfoCard extends StatelessWidget {
  final String title;
  final String description;
  final Widget? illustration;

  const InfoCard({
    super.key,
    required this.title,
    required this.description,
    this.illustration,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: AppGradients.medicalHero,
        borderRadius: AppRadius.borderRadiusCard,
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.h3(color: AppColors.textPrimary)),
                const SizedBox(height: 8),
                Text(description, style: AppTextStyles.bodySmall(color: AppColors.textSecondary)),
              ],
            ),
          ),
          if (illustration != null) ...[
            const SizedBox(width: 16),
            illustration!,
          ],
        ],
      ),
    );
  }
}
