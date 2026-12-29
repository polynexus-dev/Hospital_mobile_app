import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:health192_patient/features/payments/domain/entities/bill_entity.dart';
import 'package:health192_patient/features/payments/presentation/bloc/payments_bloc.dart';
import 'package:health192_patient/features/payments/presentation/bloc/payments_event.dart';
import 'package:health192_patient/features/payments/presentation/bloc/payments_state.dart';
import 'package:health192_patient/shared/theme/app_colors.dart';
import 'package:health192_patient/shared/theme/app_radius.dart';
import 'package:health192_patient/shared/theme/app_spacing.dart';
import 'package:health192_patient/shared/theme/app_text_styles.dart';
import 'package:health192_patient/shared/widgets/buttons/app_primary_button.dart';
import 'package:health192_patient/shared/widgets/cards/app_card.dart';
import 'package:health192_patient/shared/widgets/feedback/app_snackbar.dart';

class PayOnlineSheet extends StatefulWidget {
  final BillEntity bill;

  const PayOnlineSheet({super.key, required this.bill});

  static void show(BuildContext context, BillEntity bill) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => PayOnlineSheet(bill: bill),
    );
  }

  @override
  State<PayOnlineSheet> createState() => _PayOnlineSheetState();
}

class _PayOnlineSheetState extends State<PayOnlineSheet> {
  String _selectedMethod = 'UPI';

  void _onConfirmPayment() {
    context.read<PaymentsBloc>().add(PayBillRequested(
          billId: widget.bill.id,
          paymentMethod: _selectedMethod,
          amount: widget.bill.dueAmount,
        ));
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<PaymentsBloc, PaymentsState>(
      listener: (context, state) {
        if (state is PaymentSuccessState) {
          AppSnackBar.showSuccess(context, state.message);
          Navigator.pop(context);
        } else if (state is PaymentsFailureState) {
          AppSnackBar.showError(context, state.message);
        }
      },
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.card)),
        ),
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text('Instant Online Payment', style: AppTextStyles.h2()),
            const SizedBox(height: AppSpacing.xxs),
            Text('Invoice: ${widget.bill.invoiceNo}', style: AppTextStyles.caption(color: AppColors.textSecondary)),
            const SizedBox(height: AppSpacing.lg),
            AppCard(
              backgroundColor: AppColors.gradientStart,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Amount Due', style: AppTextStyles.caption(color: AppColors.textSecondary)),
                      Text('₹${widget.bill.dueAmount.toStringAsFixed(2)}', style: AppTextStyles.h1(color: AppColors.primaryDark)),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.xs),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.security, color: Colors.white, size: 24),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Select Payment Method', style: AppTextStyles.title()),
            const SizedBox(height: AppSpacing.sm),
            _buildMethodOption('UPI (Google Pay, PhonePe, Paytm)', 'UPI', Icons.qr_code_rounded),
            _buildMethodOption('Credit / Debit Card', 'Card', Icons.credit_card_rounded),
            _buildMethodOption('Net Banking', 'NetBanking', Icons.account_balance_rounded),
            const SizedBox(height: AppSpacing.lg),
            BlocBuilder<PaymentsBloc, PaymentsState>(
              builder: (context, state) {
                return AppPrimaryButton(
                  label: 'Pay ₹${widget.bill.dueAmount.toStringAsFixed(2)} Securely',
                  isLoading: state is PaymentsLoading,
                  onPressed: _onConfirmPayment,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMethodOption(String label, String value, IconData icon) {
    final isSelected = _selectedMethod == value;
    return GestureDetector(
      onTap: () => setState(() => _selectedMethod = value),
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.gradientStart : AppColors.surface,
          borderRadius: AppRadius.borderRadiusCardSmall,
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: isSelected ? AppColors.primary : AppColors.textSecondary),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.bodyMedium(
                  color: isSelected ? AppColors.primaryDark : AppColors.textPrimary,
                ),
              ),
            ),
            Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: isSelected ? AppColors.primary : AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}
