import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:health192_patient/core/utils/date_time_formatter.dart';
import 'package:health192_patient/features/payments/domain/entities/bill_entity.dart';
import 'package:health192_patient/features/payments/presentation/bloc/payments_bloc.dart';
import 'package:health192_patient/features/payments/presentation/bloc/payments_event.dart';
import 'package:health192_patient/features/payments/presentation/bloc/payments_state.dart';
import 'package:health192_patient/features/payments/presentation/widgets/pay_online_sheet.dart';
import 'package:health192_patient/shared/theme/app_colors.dart';
import 'package:health192_patient/shared/theme/app_spacing.dart';
import 'package:health192_patient/shared/theme/app_text_styles.dart';
import 'package:health192_patient/shared/widgets/buttons/app_primary_button.dart';
import 'package:health192_patient/shared/widgets/buttons/app_secondary_button.dart';
import 'package:health192_patient/shared/widgets/cards/app_card.dart';
import 'package:health192_patient/shared/widgets/feedback/app_snackbar.dart';
import 'package:health192_patient/shared/widgets/feedback/empty_state.dart';
import 'package:health192_patient/shared/widgets/feedback/error_state.dart';
import 'package:health192_patient/shared/widgets/feedback/shimmer_list.dart';
import 'package:health192_patient/shared/widgets/layout/safe_scaffold.dart';
import 'package:health192_patient/shared/widgets/navigation/app_app_bar.dart';
import 'package:health192_patient/shared/widgets/status/status_chip.dart';

class BillingHistoryPage extends StatefulWidget {
  const BillingHistoryPage({super.key});

  @override
  State<BillingHistoryPage> createState() => _BillingHistoryPageState();
}

class _BillingHistoryPageState extends State<BillingHistoryPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final List<String> _filterStatuses = ['All', 'Paid', 'Pending'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) {
        _fetchBills();
      }
    });
    _fetchBills();
  }

  void _fetchBills() {
    final status = _filterStatuses[_tabController.index];
    context.read<PaymentsBloc>().add(BillsFetchRequested(status: status));
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeScaffold(
      appBar: AppAppBar(
        title: 'Bills & Payments',
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primary,
          tabs: const [
            Tab(text: 'All Bills'),
            Tab(text: 'Paid'),
            Tab(text: 'Pending'),
          ],
        ),
      ),
      body: BlocBuilder<PaymentsBloc, PaymentsState>(
        builder: (context, state) {
          if (state is PaymentsLoading) {
            return const ShimmerList();
          }

          if (state is PaymentsFailureState) {
            return ErrorState(
              title: 'Could not load bills',
              message: state.message,
              onRetry: _fetchBills,
            );
          }

          if (state is BillsLoaded) {
            if (state.bills.isEmpty) {
              return const EmptyState(
                title: 'No Bills Found',
                subtitle: 'Your medical invoices and payment receipts will appear here.',
              );
            }

            return RefreshIndicator(
              onRefresh: () async => _fetchBills(),
              child: ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.md),
                itemCount: state.bills.length,
                separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
                itemBuilder: (context, index) {
                  final bill = state.bills[index];
                  return _buildBillCard(bill);
                },
              ),
            );
          }

          return const ShimmerList();
        },
      ),
    );
  }

  Widget _buildBillCard(BillEntity bill) {
    final isPaid = bill.isPaid;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(bill.category, style: AppTextStyles.title(color: AppColors.primaryDark)),
              StatusChip(
                label: bill.status.toUpperCase(),
                type: isPaid ? AppStatusType.success : AppStatusType.warning,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text('${bill.hospitalName} • Invoice ${bill.invoiceNo}', style: AppTextStyles.caption(color: AppColors.textSecondary)),
          const SizedBox(height: AppSpacing.xs),
          Text('Date: ${DateTimeFormatter.formatDate(bill.date)}', style: AppTextStyles.caption(color: AppColors.textMuted)),
          const Divider(height: AppSpacing.lg),
          ...bill.items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(item.description, style: AppTextStyles.bodySmall()),
                  Text('₹${item.amount.toStringAsFixed(2)}', style: AppTextStyles.bodySmall(color: AppColors.textPrimary)),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total Amount', style: AppTextStyles.bodyMedium()),
              Text('₹${bill.totalAmount.toStringAsFixed(2)}', style: AppTextStyles.h3(color: AppColors.primary)),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (!isPaid)
            AppPrimaryButton(
              label: 'Pay ₹${bill.dueAmount.toStringAsFixed(2)} Online',
              icon: Icons.payment_rounded,
              onPressed: () => PayOnlineSheet.show(context, bill),
            )
          else
            AppSecondaryButton(
              label: 'Download Payment Receipt',
              icon: Icons.download_rounded,
              onPressed: () {
                AppSnackBar.showSuccess(context, 'Receipt saved to Downloads.');
              },
            ),
        ],
      ),
    );
  }
}
