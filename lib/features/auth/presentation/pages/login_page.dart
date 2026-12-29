import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:health192_patient/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:health192_patient/features/auth/presentation/bloc/auth_event.dart';
import 'package:health192_patient/features/auth/presentation/bloc/auth_state.dart';
import 'package:health192_patient/shared/theme/app_colors.dart';
import 'package:health192_patient/shared/theme/app_gradients.dart';
import 'package:health192_patient/shared/theme/app_radius.dart';
import 'package:health192_patient/shared/theme/app_shadows.dart';
import 'package:health192_patient/shared/theme/app_text_styles.dart';
import 'package:health192_patient/shared/widgets/buttons/app_primary_button.dart';
import 'package:health192_patient/shared/widgets/feedback/app_snackbar.dart';
import 'package:health192_patient/shared/widgets/inputs/app_phone_field.dart';
import 'package:health192_patient/shared/widgets/layout/responsive_builder.dart';
import 'package:health192_patient/shared/widgets/status/app_badge.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _phoneController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _keepMeSignedIn = true;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  // Validate the mobile number and request an OTP through AuthBloc.
  void _onContinuePressed() {
    if (_formKey.currentState?.validate() ?? false) {
      final phone = _phoneController.text.trim();
      final fullMobile = phone.startsWith('+') ? phone : '+91$phone';

      context.read<AuthBloc>().add(AuthSendOtpRequested(fullMobile));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: BlocListener<AuthBloc, AuthState>(
          // Show an error message when authentication fails.
          listener: (context, state) {
            if (state is AuthFailureState) {
              AppSnackBar.showError(context, state.message);
            }
          },
          child: ResponsiveBuilder(
            mobile: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _buildHeaderLogo(),
                  const SizedBox(height: 24),
                  _buildHeroPanel(),
                  const SizedBox(height: 24),
                  _buildFormCard(context),
                  const SizedBox(height: 32),
                  _buildBottomCopyright(),
                ],
              ),
            ),
            desktop: Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 1040),
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    _buildHeaderLogo(),
                    const SizedBox(height: 40),
                    Expanded(
                      child: Container(
                        decoration: const BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: AppRadius.borderRadiusCard,
                          boxShadow: AppShadows.softCard,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _buildHeroPanel(),
                            ),
                            Expanded(
                              child: _buildFormCard(context),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    _buildBottomCopyright(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderLogo() {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(
            Icons.add_rounded,
            color: Colors.white,
            size: 24,
          ),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '192',
              style: AppTextStyles.title(
                color: AppColors.primaryDark,
              ).copyWith(
                fontWeight: FontWeight.bold,
                height: 1.1,
              ),
            ),
            Text(
              'HEALTH SYSTEM',
              style: AppTextStyles.labelTiny(
                color: AppColors.primary,
              ).copyWith(
                fontSize: 9,
                letterSpacing: 1.2,
                height: 1.1,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildHeroPanel() {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: AppGradients.medicalHero,
        borderRadius: AppRadius.borderRadiusCard,
        border: Border.all(
          color: AppColors.border,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppBadge(
            label: 'Patient & Clinical Access',
          ),
          const SizedBox(height: 24),
          RichText(
            text: TextSpan(
              style: AppTextStyles.h1(
                color: AppColors.textPrimary,
              ),
              children: [
                const TextSpan(
                  text: 'Your Health & Wellness,\n',
                ),
                TextSpan(
                  text: 'Always Connected.',
                  style: AppTextStyles.h1(
                    color: AppColors.primaryAccentText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Access medical records, appointments, test results, and virtual consultations in one secure place.',
            style: AppTextStyles.subtitle(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 32),
          Center(
            child: SvgPicture.asset(
              'assets/svg/doctor_illustration.svg',
              height: 160,
            ),
          ),
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.check_circle_outline_rounded,
                size: 16,
                color: AppColors.primary,
              ),
              const SizedBox(width: 6),
              Text(
                'Secure, encrypted access',
                style: AppTextStyles.bodySmall(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFormCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.borderRadiusCard,
        border: Border.all(
          color: AppColors.border,
          width: 1,
        ),
        boxShadow: AppShadows.softCard,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Sign in to your account',
              style: AppTextStyles.h2(),
            ),
            const SizedBox(height: 6),
            Text(
              'Please enter your mobile number to receive an OTP.',
              style: AppTextStyles.bodySmall(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 24),

            // Validate the entered mobile number before allowing the user to continue.
            AppPhoneField(
              controller: _phoneController,
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return 'Please enter a mobile number';
                }

                if (val.trim().length < 10) {
                  return 'Enter a valid 10-digit mobile number';
                }

                return null;
              },
            ),

            const SizedBox(height: 16),

            // Wrap the session options so they move to the next line on narrow screens.
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              runSpacing: 8,
              spacing: 12,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 20,
                      height: 20,
                      child: Checkbox(
                        value: _keepMeSignedIn,
                        activeColor: AppColors.primaryDark,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                        onChanged: (val) {
                          setState(
                                () => _keepMeSignedIn = val ?? true,
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Keep me signed in',
                      style: AppTextStyles.bodySmall(),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.lock_outline_rounded,
                      size: 14,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Encrypted session',
                      style: AppTextStyles.bodySmall(),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Build the continue button according to the current authentication state.
            BlocBuilder<AuthBloc, AuthState>(
              builder: (context, state) {
                return AppPrimaryButton(
                  label: 'Continue',
                  isLoading: state is AuthLoading,
                  onPressed: _onContinuePressed,
                );
              },
            ),

            const SizedBox(height: 20),
            Center(
              child: Text(
                'Trouble signing in? Contact your hospital\'s IT or administrator.',
                style: AppTextStyles.bodySmall(
                  color: AppColors.textMuted,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Keep the copyright information responsive on smaller screen widths.
  Widget _buildBottomCopyright() {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      runSpacing: 8,
      spacing: 12,
      children: [
        Text(
          '© 2026 192. All rights reserved.',
          style: AppTextStyles.bodySmall(
            color: AppColors.textMuted,
          ),
        ),
        Text(
          'Patient portal',
          style: AppTextStyles.bodySmall(
            color: AppColors.textMuted,
          ),
        ),
      ],
    );
  }
}