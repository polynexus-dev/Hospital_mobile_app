
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:health192_patient/core/router/route_names.dart';
import 'package:health192_patient/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:health192_patient/features/auth/presentation/bloc/auth_event.dart';
import 'package:health192_patient/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:health192_patient/features/profile/presentation/bloc/profile_state.dart';
import 'package:health192_patient/features/profile/presentation/pages/my_profile_page.dart';
import 'package:health192_patient/shared/theme/app_colors.dart';
import 'package:health192_patient/shared/theme/app_spacing.dart';
import 'package:health192_patient/shared/theme/app_text_styles.dart';
import 'package:health192_patient/shared/widgets/buttons/app_secondary_button.dart';
import 'package:health192_patient/shared/widgets/feedback/app_dialog.dart';
import 'package:health192_patient/shared/widgets/layout/safe_scaffold.dart';
import 'package:health192_patient/core/di/injection.dart';
import 'package:health192_patient/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:health192_patient/shared/widgets/feedback/app_snackbar.dart';
import 'package:health192_patient/shared/widgets/inputs/app_text_field.dart';
import 'package:health192_patient/shared/widgets/navigation/app_app_bar.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeScaffold(
      appBar: const AppAppBar(
        title: 'Profile & Settings',
        showBack: false,
      ),
      body: BlocBuilder<ProfileBloc, ProfileState>(
        builder: (context, state) {
          String name = 'Patient';

          if (state is ProfileLoaded) {
            name = state.user.fullName.isNotEmpty
                ? state.user.fullName
                : 'Patient';
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 32, 16, 16),
            child: Column(
              children: [
                // Patient Profile Card
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.border,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 19,
                          backgroundColor: AppColors.primaryDark,
                          child: Text(
                            name.isNotEmpty ? name[0].toUpperCase() : 'P',
                            style: AppTextStyles.h1(
                              color: Colors.white,
                            ).copyWith(fontSize: 18),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.h2().copyWith(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // My Profile
                _buildMenuItem(
                  icon: Icons.person_outline_rounded,
                  title: 'My Profile',
                  subtitle: 'Add and manage profile',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (ctx) => const MyProfilePage(),
                      ),
                    );
                  },
                ),

                // Preferences
                _buildMenuItem(
                  icon: Icons.language_rounded,
                  title: 'Preferences',
                  subtitle: 'App Language & Notification settings',
                  onTap: () => context.push(RouteNames.notifications),
                ),

                // Privacy & Nominee Rights
                _buildMenuItem(
                  icon: Icons.security_rounded,
                  title: 'Privacy & Nominee Rights (DPDP)',
                  subtitle: 'Manage statutory nominee under DPDP Act §14',
                  onTap: () => context.push(RouteNames.consent),
                ),

                // Insurance Policies
                _buildMenuItem(
                  icon: Icons.shield_outlined,
                  title: 'Insurance Policies',
                  subtitle: 'Star Health • Policy SH-192-998241',
                  onTap: () => context.push(RouteNames.insuranceClaims),
                ),

                // Support & Grievances
                _buildMenuItem(
                  icon: Icons.help_outline_rounded,
                  title: 'Support & Grievances',
                  subtitle: '24/7 Helpline, Callback & Feedback',
                  onTap: () => _showSupportBottomSheet(context),
                ),

                const SizedBox(height: 22),

                // Logout Button
                SizedBox(
                  width: double.infinity,
                  height: 36,
                  child: AppSecondaryButton(
                    label: 'Log Out',
                    icon: Icons.logout_rounded,
                    iconAfterLabel: true,
                    textColor: AppColors.error,
                    borderColor: AppColors.errorLight,
                    onPressed: () {
                      AppDialog.show(
                        context,
                        title: 'Log Out',
                        message:
                        'Are you sure you want to log out of 192 Health System?',
                        confirmText: 'Log Out',
                        isDestructive: true,
                        onConfirm: () {
                          context
                              .read<AuthBloc>()
                              .add(AuthLogoutRequested());
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // Uniform Menu Card
  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.border,
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            height: 56,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.gradientStart,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Icon(
                      icon,
                      color: AppColors.primary,
                      size: 19,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodyMedium().copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Colors.black,
                          ),
                        ),
                        Text(
                          subtitle,
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodySmall().copyWith(
                            fontSize: 9.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textMuted,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Support Bottom Sheet
  void _showSupportBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Support & Feedback',
                style: AppTextStyles.h3(),
              ),
              const SizedBox(height: AppSpacing.sm),
              ListTile(
                leading: const Icon(
                  Icons.phone_callback_rounded,
                  color: AppColors.primary,
                ),
                title: const Text('Request Immediate Callback'),
                subtitle: const Text(
                  'Our patient care desk will call you back',
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _showCallbackDialog(context);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.rate_review_rounded,
                  color: AppColors.warning,
                ),
                title: const Text('Submit Visit Feedback'),
                subtitle: const Text(
                  'Rate your experience and share comments',
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _showFeedbackDialog(context);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.policy_rounded,
                  color: AppColors.success,
                ),
                title: const Text(
                  'Statutory DPDP & Grievance Officer',
                ),
                subtitle: const Text(
                  'Contact statutory nodal officers',
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  context.push(RouteNames.consent);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Callback Dialog
  void _showCallbackDialog(BuildContext context) {
    final reasonCtrl = TextEditingController(
      text: 'Need help with booking',
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Request Callback'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Enter reason for callback:'),
            const SizedBox(height: 12),
            AppTextField(
              controller: reasonCtrl,
              label: 'Reason',
              hintText: 'e.g., Need help with booking',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final reason = reasonCtrl.text.trim();
              if (reason.isEmpty) return;

              Navigator.pop(ctx);

              final res = await getIt<NotificationsRepository>()
                  .raiseCallback(reason);

              res.fold(
                    (f) => AppSnackBar.showError(context, f.message),
                    (_) => AppSnackBar.showSuccess(
                  context,
                  'Callback requested! Our team will call you shortly.',
                ),
              );
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }

  // Feedback Dialog
  void _showFeedbackDialog(BuildContext context) {
    final commentCtrl = TextEditingController(
      text: 'Great experience',
    );

    int rating = 5;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Submit Feedback'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  final starVal = index + 1;

                  return IconButton(
                    icon: Icon(
                      starVal <= rating
                          ? Icons.star_rounded
                          : Icons.star_border_rounded,
                      color: Colors.amber,
                      size: 32,
                    ),
                    onPressed: () {
                      setDialogState(() => rating = starVal);
                    },
                  );
                }),
              ),
              const SizedBox(height: 12),
              AppTextField(
                controller: commentCtrl,
                label: 'Comments',
                hintText: 'Share your feedback...',
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final comment = commentCtrl.text.trim();

                Navigator.pop(ctx);

                final res = await getIt<NotificationsRepository>()
                    .submitFeedback(1, rating, comment);

                res.fold(
                      (f) => AppSnackBar.showError(context, f.message),
                      (_) => AppSnackBar.showSuccess(
                    context,
                    'Thank you for your feedback!',
                  ),
                );
              },
              child: const Text('Submit'),
            ),
          ],
        ),
      ),
    );
  }
}

