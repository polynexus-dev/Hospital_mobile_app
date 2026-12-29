import 'package:flutter/material.dart';
import 'package:health192_patient/core/utils/date_time_formatter.dart';
import 'package:health192_patient/shared/theme/app_colors.dart';
import 'package:health192_patient/shared/theme/app_radius.dart';
import 'package:health192_patient/shared/theme/app_text_styles.dart';
import 'package:health192_patient/shared/widgets/animations/pressable_scale.dart';

class RecordTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final String date;
  final IconData icon;
  final VoidCallback? onTap;
  final VoidCallback? onDownload;

  const RecordTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.date,
    this.icon = Icons.description_rounded,
    this.onTap,
    this.onDownload,
  });

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.borderRadiusCardSmall,
          border: Border.all(color: AppColors.border, width: 1),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.gradientStart,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: AppColors.primary, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.bodyMedium()),
                  const SizedBox(height: 2),
                  Text('$subtitle • ${DateTimeFormatter.formatDate(date)}', style: AppTextStyles.bodySmall()),
                ],
              ),
            ),
            if (onDownload != null)
              IconButton(
                icon: const Icon(Icons.download_rounded, color: AppColors.primary),
                onPressed: onDownload,
              )
            else
              const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}
