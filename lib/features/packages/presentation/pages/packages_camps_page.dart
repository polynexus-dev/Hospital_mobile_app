import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:health192_patient/features/packages/domain/entities/camp_entity.dart';
import 'package:health192_patient/features/packages/domain/entities/package_entity.dart';
import 'package:health192_patient/features/packages/presentation/bloc/packages_bloc.dart';
import 'package:health192_patient/features/packages/presentation/bloc/packages_event.dart';
import 'package:health192_patient/features/packages/presentation/bloc/packages_state.dart';
import 'package:health192_patient/shared/theme/app_colors.dart';
import 'package:health192_patient/shared/theme/app_radius.dart';
import 'package:health192_patient/shared/theme/app_spacing.dart';
import 'package:health192_patient/shared/theme/app_text_styles.dart';
import 'package:health192_patient/shared/widgets/buttons/app_primary_button.dart';
import 'package:health192_patient/shared/widgets/cards/app_card.dart';
import 'package:health192_patient/shared/widgets/feedback/app_snackbar.dart';
import 'package:health192_patient/shared/widgets/feedback/empty_state.dart';
import 'package:health192_patient/shared/widgets/feedback/error_state.dart';
import 'package:health192_patient/shared/widgets/feedback/shimmer_list.dart';
import 'package:health192_patient/shared/widgets/layout/safe_scaffold.dart';
import 'package:health192_patient/shared/widgets/navigation/app_app_bar.dart';

class PackagesCampsPage extends StatefulWidget {
  const PackagesCampsPage({super.key});

  @override
  State<PackagesCampsPage> createState() => _PackagesCampsPageState();
}

class _PackagesCampsPageState extends State<PackagesCampsPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) {
        _fetchTab();
      }
    });
    _fetchTab();
  }

  void _fetchTab() {
    if (_tabController.index == 0) {
      context.read<PackagesBloc>().add(const PackagesFetchRequested());
    } else {
      context.read<PackagesBloc>().add(const CampsFetchRequested());
    }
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
        title: 'Health Packages & Camps',
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primary,
          tabs: const [
            Tab(text: 'Full Body Packages'),
            Tab(text: 'Free Health Camps'),
          ],
        ),
      ),
      body: BlocListener<PackagesBloc, PackagesState>(
        listener: (context, state) {
          if (state is PackageActionSuccess) {
            AppSnackBar.showSuccess(context, state.message);
          } else if (state is PackagesFailureState) {
            AppSnackBar.showError(context, state.message);
          }
        },
        child: BlocBuilder<PackagesBloc, PackagesState>(
          builder: (context, state) {
            if (state is PackagesLoading) {
              return const ShimmerList();
            }

            if (state is PackagesFailureState) {
              return ErrorState(
                title: 'Could not load data',
                message: state.message,
                onRetry: _fetchTab,
              );
            }

            if (state is PackagesLoaded) {
              if (state.packages.isEmpty) {
                return const EmptyState(
                  title: 'No Health Packages Available',
                  subtitle: 'Check back soon for new wellness offers.',
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.md),
                itemCount: state.packages.length,
                separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
                itemBuilder: (context, index) => _buildPackageCard(state.packages[index]),
              );
            }

            if (state is CampsLoaded) {
              if (state.camps.isEmpty) {
                return const EmptyState(
                  title: 'No Free Camps Scheduled',
                  subtitle: 'New community health camps will be announced here.',
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.md),
                itemCount: state.camps.length,
                separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
                itemBuilder: (context, index) => _buildCampCard(state.camps[index]),
              );
            }

            return const ShimmerList();
          },
        ),
      ),
    );
  }

  Widget _buildPackageCard(PackageEntity pkg) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.successLight,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${pkg.discountPercent.toInt()}% OFF',
                  style: AppTextStyles.caption(color: AppColors.success).copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text('${pkg.testCount} Parameters Included', style: AppTextStyles.caption(color: AppColors.primary)),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(pkg.title, style: AppTextStyles.h3()),
          const SizedBox(height: 2),
          Text(pkg.description, style: AppTextStyles.bodySmall(color: AppColors.textSecondary)),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: pkg.includedTests.take(5).map((t) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.gradientStart,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(t, style: AppTextStyles.caption(color: AppColors.textPrimary)),
              );
            }).toList(),
          ),
          const Divider(height: AppSpacing.lg),
          Row(
            children: [
              Text('₹${pkg.originalPrice.toInt()}', style: AppTextStyles.bodySmall(color: AppColors.textMuted).copyWith(decoration: TextDecoration.lineThrough)),
              const SizedBox(width: AppSpacing.xs),
              Text('₹${pkg.discountedPrice.toInt()}', style: AppTextStyles.h2(color: AppColors.primary)),
              const Spacer(),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryDark,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.button)),
                ),
                onPressed: () {
                  context.read<PackagesBloc>().add(BookPackageRequested(
                        packageId: pkg.id,
                        date: '2026-10-05',
                      ));
                },
                child: const Text('Book Package', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCampCard(CampEntity camp) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.errorLight,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text('FREE CAMP', style: AppTextStyles.caption(color: AppColors.error).copyWith(fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(camp.organizer, style: AppTextStyles.caption(color: AppColors.textSecondary), overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(camp.title, style: AppTextStyles.h3()),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              const Icon(Icons.event, size: 16, color: AppColors.primary),
              const SizedBox(width: 4),
              Text('${camp.date} (${camp.time})', style: AppTextStyles.caption()),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.location_on_outlined, size: 16, color: AppColors.primary),
              const SizedBox(width: 4),
              Expanded(child: Text(camp.location, style: AppTextStyles.caption())),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          AppPrimaryButton(
            label: 'Register Free Gate Pass',
            icon: Icons.qr_code,
            onPressed: () {
              context.read<PackagesBloc>().add(RegisterCampRequested(camp.id));
            },
          ),
        ],
      ),
    );
  }
}
