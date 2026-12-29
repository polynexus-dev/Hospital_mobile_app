import 'package:flutter/material.dart';
import 'package:health192_patient/shared/theme/app_colors.dart';
import 'package:health192_patient/shared/theme/app_spacing.dart';
import 'package:health192_patient/shared/theme/app_text_styles.dart';
import 'package:health192_patient/shared/widgets/buttons/app_primary_button.dart';
import 'package:health192_patient/shared/widgets/cards/app_card.dart';
import 'package:health192_patient/shared/widgets/feedback/app_snackbar.dart';
import 'package:health192_patient/shared/widgets/layout/safe_scaffold.dart';
import 'package:health192_patient/shared/widgets/navigation/app_app_bar.dart';
import 'package:health192_patient/shared/widgets/status/status_chip.dart';

import 'package:health192_patient/core/di/injection.dart';
import 'package:health192_patient/features/insurance/domain/repositories/insurance_repository.dart';
import 'package:health192_patient/shared/widgets/inputs/app_text_field.dart';

class InsuranceClaimsPage extends StatefulWidget {
  const InsuranceClaimsPage({super.key});

  @override
  State<InsuranceClaimsPage> createState() => _InsuranceClaimsPageState();
}

class _InsuranceClaimsPageState extends State<InsuranceClaimsPage> {
  bool _isLoading = false;
  Map<String, dynamic>? _insuranceData;
  Map<String, dynamic>? _preauthData;

  @override
  void initState() {
    super.initState();
    _fetchInsuranceInfo();
  }

  Future<void> _fetchInsuranceInfo() async {
    setState(() => _isLoading = true);
    final repo = getIt<InsuranceRepository>();

    final insResult = await repo.getInsuranceDetails();
    final preauthResult = await repo.getPreauthStatus('1');

    if (mounted) {
      setState(() {
        _isLoading = false;
        insResult.fold((_) => null, (data) => _insuranceData = data.isNotEmpty ? data.first : null);
        preauthResult.fold((_) => null, (data) => _preauthData = data);
      });
    }
  }

  void _showAddPolicyDialog() {
    final providerCtrl = TextEditingController(text: 'Star Health Insurance');
    final policyCtrl = TextEditingController(text: 'POL-${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: AppSpacing.md,
          right: AppSpacing.md,
          top: AppSpacing.md,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + AppSpacing.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Add Insurance Policy', style: AppTextStyles.h3()),
            const SizedBox(height: AppSpacing.sm),
            AppTextField(
              controller: providerCtrl,
              label: 'Insurance Provider',
              hintText: 'e.g., Star Health, Care, ICICI Lombard',
            ),
            const SizedBox(height: AppSpacing.sm),
            AppTextField(
              controller: policyCtrl,
              label: 'Policy Number',
              hintText: 'e.g., POL-987654321',
            ),
            const SizedBox(height: AppSpacing.md),
            AppPrimaryButton(
              label: 'Save Policy',
              onPressed: () async {
                final provider = providerCtrl.text.trim();
                final policy = policyCtrl.text.trim();
                if (provider.isEmpty || policy.isEmpty) return;

                Navigator.pop(ctx);
                final res = await getIt<InsuranceRepository>().addInsurancePolicy(provider, policy);
                if (mounted) {
                  res.fold(
                    (f) => AppSnackBar.showError(context, f.message),
                    (d) {
                      AppSnackBar.showSuccess(context, 'Insurance policy saved successfully!');
                      _fetchInsuranceInfo();
                    },
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = _insuranceData?['provider']?.toString() ??
        _insuranceData?['insurance_provider']?.toString() ??
        'STAR HEALTH INSURANCE';
    final policyNum = _insuranceData?['policy_number']?.toString() ??
        _insuranceData?['insurance_policy_number']?.toString() ??
        'SH-192-998241';
    final claimStatus = _preauthData?['status']?.toString().toUpperCase() ?? 'APPROVED';

    return SafeScaffold(
      appBar: AppAppBar(
        title: 'Insurance & Cashless Claims',
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchInsuranceInfo,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Display the patient's active insurance policy details.
                  AppCard(
                    backgroundColor: AppColors.primaryDark,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                provider.toUpperCase(),
                                style: AppTextStyles.caption(
                                  color: Colors.white70,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            const Icon(
                              Icons.verified_user_rounded,
                              color: AppColors.success,
                              size: 24,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          'Comprehensive Family Floater',
                          style: AppTextStyles.h3(color: Colors.white),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Policy No: $policyNum',
                          style: AppTextStyles.bodySmall(
                            color: Colors.white70,
                          ),
                        ),
                        const Divider(
                          color: Colors.white24,
                          height: AppSpacing.lg,
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: _buildPolicyStat(
                                'Sum Insured',
                                '₹5,00,000',
                              ),
                            ),
                            Expanded(
                              child: _buildPolicyStat(
                                'Claim Balance',
                                '₹4,85,000',
                              ),
                            ),
                            Expanded(
                              child: _buildPolicyStat(
                                'Validity',
                                'Dec 2027',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  Text(
                    'Active Cashless Pre-Auth Claim',
                    style: AppTextStyles.h3(),
                  ),
                  const SizedBox(height: AppSpacing.sm),

                  // Display the current cashless pre-authorization claim and its progress.
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'IPD Admission Pre-Auth',
                                style: AppTextStyles.title(
                                  color: AppColors.textPrimary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            StatusChip(
                              label: claimStatus,
                              type: claimStatus == 'APPROVED'
                                  ? AppStatusType.success
                                  : AppStatusType.warning,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          'Claim ID: ${_preauthData?['id'] ?? 'PA-2026-10492'} • 192 Central Hospital',
                          style: AppTextStyles.caption(
                            color: AppColors.textSecondary,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const Divider(height: AppSpacing.lg),
                        _buildClaimStep(
                          '1. Hospital Intimation Submitted',
                          true,
                          '2026-09-27 10:30 AM',
                        ),
                        _buildClaimStep(
                          '2. TPA Query & Document Audit',
                          true,
                          '2026-09-27 02:15 PM',
                        ),
                        _buildClaimStep(
                          '3. Pre-Auth Sanctioned (₹45,000)',
                          true,
                          '2026-09-28 11:00 AM',
                        ),
                        _buildClaimStep(
                          '4. Final Discharge Settlement',
                          false,
                          'Pending Discharge',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  AppPrimaryButton(
                    label: 'Add / Update Insurance Policy',
                    icon: Icons.add_moderator,
                    onPressed: _showAddPolicyDialog,
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildPolicyStat(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.caption(
            color: Colors.white60,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        Text(
          value,
          style: AppTextStyles.bodyMedium(
            color: Colors.white,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildClaimStep(
      String title,
      bool isDone,
      String subtitle,
      ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isDone
                ? Icons.check_circle
                : Icons.radio_button_unchecked,
            color: isDone
                ? AppColors.success
                : AppColors.textMuted,
            size: 20,
          ),
          const SizedBox(width: AppSpacing.sm),

          // Give claim text the remaining width so long titles do not overflow.
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.bodySmall(
                    color: isDone
                        ? AppColors.textPrimary
                        : AppColors.textMuted,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  subtitle,
                  style: AppTextStyles.caption(
                    color: AppColors.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}