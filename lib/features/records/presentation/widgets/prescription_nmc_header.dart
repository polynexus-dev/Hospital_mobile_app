import 'package:flutter/material.dart';
import 'package:health192_patient/core/utils/date_time_formatter.dart';
import 'package:health192_patient/features/records/domain/entities/prescription_entity.dart';
import 'package:health192_patient/shared/theme/app_colors.dart';
import 'package:health192_patient/shared/theme/app_spacing.dart';
import 'package:health192_patient/shared/theme/app_text_styles.dart';

class PrescriptionNmcHeader extends StatelessWidget {
  final PrescriptionEntity prescription;

  const PrescriptionNmcHeader({
    super.key,
    required this.prescription,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.gradientStart,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Icon(Icons.local_hospital, color: Colors.white, size: 24),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      prescription.hospitalName,
                      style: AppTextStyles.h3(color: AppColors.primaryDark),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      prescription.hospitalAddress,
                      style: AppTextStyles.caption(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: AppSpacing.lg, color: AppColors.border),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      prescription.doctorName,
                      style: AppTextStyles.title(color: AppColors.textPrimary),
                    ),
                    Text(
                      prescription.doctorQualification,
                      style: AppTextStyles.bodySmall(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'NMC Reg No: ${prescription.nmcRegistrationNo}',
                        style: AppTextStyles.caption(color: AppColors.primaryDark).copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('Date: ${DateTimeFormatter.formatDate(prescription.date)}', style: AppTextStyles.caption(color: AppColors.textSecondary)),
                  const SizedBox(height: 4),
                  Text('Rx ID: ${prescription.id}', style: AppTextStyles.caption(color: AppColors.textMuted)),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildPatientItem('Patient Name', prescription.patientName),
                _buildPatientItem('Age / Gender', prescription.patientAgeGender),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPatientItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.caption(color: AppColors.textSecondary)),
        Text(value, style: AppTextStyles.bodyMedium(color: AppColors.textPrimary)),
      ],
    );
  }
}
