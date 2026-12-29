import 'package:flutter/material.dart';
import 'package:health192_patient/features/records/domain/entities/prescription_entity.dart';
import 'package:health192_patient/features/records/presentation/widgets/prescription_nmc_header.dart';
import 'package:health192_patient/shared/theme/app_colors.dart';
import 'package:health192_patient/shared/theme/app_radius.dart';
import 'package:health192_patient/shared/theme/app_spacing.dart';
import 'package:health192_patient/shared/theme/app_text_styles.dart';
import 'package:health192_patient/shared/widgets/buttons/app_primary_button.dart';
import 'package:health192_patient/shared/widgets/cards/app_card.dart';
import 'package:health192_patient/shared/widgets/feedback/app_snackbar.dart';
import 'package:health192_patient/shared/widgets/layout/safe_scaffold.dart';
import 'package:health192_patient/shared/widgets/navigation/app_app_bar.dart';

class PrescriptionDetailPage extends StatelessWidget {
  final PrescriptionEntity prescription;

  const PrescriptionDetailPage({
    super.key,
    required this.prescription,
  });

  @override
  Widget build(BuildContext context) {
    return SafeScaffold(
      appBar: AppAppBar(
        title: 'Rx #${prescription.id}',
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined, color: AppColors.primary),
            onPressed: () {
              AppSnackBar.showInfo(context, 'Preparing encrypted share link...');
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PrescriptionNmcHeader(prescription: prescription),
                  const SizedBox(height: AppSpacing.md),

                  // Diagnosis
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Clinical Diagnosis', style: AppTextStyles.caption(color: AppColors.textSecondary)),
                        const SizedBox(height: 4),
                        Text(
                          prescription.diagnosis,
                          style: AppTextStyles.bodyMedium(color: AppColors.textPrimary),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Rx Symbol & Medicines
                  Row(
                    children: [
                      Text('Rx', style: AppTextStyles.h1(color: AppColors.primary)),
                      const SizedBox(width: AppSpacing.xs),
                      Text('Prescribed Medication', style: AppTextStyles.h3()),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),

                  ...prescription.medicines.map((med) => _buildMedicineTile(med)),

                  const SizedBox(height: AppSpacing.md),

                  // Doctor Notes
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Advice & Special Instructions', style: AppTextStyles.caption(color: AppColors.textSecondary)),
                        const SizedBox(height: 4),
                        Text(
                          prescription.doctorNotes,
                          style: AppTextStyles.bodyMedium(color: AppColors.textPrimary),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  // Signature & NMC stamp
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.qr_code_2_rounded, size: 48, color: AppColors.textPrimary),
                          Text('NMC Digitally Verified', style: AppTextStyles.caption(color: AppColors.success)),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Container(
                            height: 36,
                            width: 120,
                            decoration: BoxDecoration(
                              border: Border.all(color: AppColors.border),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Center(
                              child: Text(
                                'Digital Signature',
                                style: AppTextStyles.caption(color: AppColors.textMuted),
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(prescription.doctorName, style: AppTextStyles.bodyMedium()),
                          Text('NMC: ${prescription.nmcRegistrationNo}', style: AppTextStyles.caption()),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: AppPrimaryButton(
              label: 'Download PDF Prescription',
              icon: Icons.download_rounded,
              onPressed: () {
                AppSnackBar.showSuccess(context, 'Downloading PDF to device...');
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMedicineTile(PrescriptionItemEntity med) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.borderRadiusCardSmall,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  med.medicineName,
                  style: AppTextStyles.title(color: AppColors.primaryDark),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  med.dosage,
                  style: AppTextStyles.caption(color: AppColors.primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.schedule, size: 16, color: AppColors.textSecondary),
              const SizedBox(width: 4),
              Text('Frequency: ${med.frequency}', style: AppTextStyles.caption()),
              const Spacer(),
              const Icon(Icons.date_range, size: 16, color: AppColors.textSecondary),
              const SizedBox(width: 4),
              Text('Duration: ${med.duration}', style: AppTextStyles.caption()),
            ],
          ),
          if (med.instructions.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              'Note: ${med.instructions}',
              style: AppTextStyles.caption(color: AppColors.warning),
            ),
          ],
        ],
      ),
    );
  }
}
