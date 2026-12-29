import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:health192_patient/core/constants/app_constants.dart';
import 'package:health192_patient/core/router/route_names.dart';
import 'package:health192_patient/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:health192_patient/features/auth/presentation/bloc/auth_event.dart';
import 'package:health192_patient/features/auth/presentation/bloc/auth_state.dart';
import 'package:health192_patient/shared/theme/app_colors.dart';
import 'package:health192_patient/shared/theme/app_radius.dart';
import 'package:health192_patient/shared/theme/app_shadows.dart';
import 'package:health192_patient/shared/theme/app_text_styles.dart';
import 'package:health192_patient/shared/widgets/buttons/app_primary_button.dart';
import 'package:health192_patient/shared/widgets/buttons/app_text_button.dart';
import 'package:health192_patient/shared/widgets/feedback/app_snackbar.dart';
import 'package:health192_patient/shared/widgets/inputs/app_otp_field.dart';
import 'package:health192_patient/shared/widgets/layout/safe_scaffold.dart';
import 'package:health192_patient/shared/widgets/navigation/app_app_bar.dart';

class OtpVerifyPage extends StatefulWidget {
  final String mobile;
  final String? debugOtp;

  const OtpVerifyPage({
    super.key,
    required this.mobile,
    this.debugOtp,
  });

  @override
  State<OtpVerifyPage> createState() => _OtpVerifyPageState();
}

class _OtpVerifyPageState extends State<OtpVerifyPage> {
  String _otp = '';
  late int _timerSeconds;
  Timer? _resendTimer;

  @override
  void initState() {
    super.initState();

    // Start the OTP resend countdown when the verification page opens.
    _startTimer();

    if (widget.debugOtp != null && widget.debugOtp!.isNotEmpty) {
      _otp = widget.debugOtp!;
    }
  }

  // Start or restart the countdown timer used for OTP resend.
  void _startTimer() {
    _timerSeconds = AppConstants.otpResendTimeoutSeconds;
    _resendTimer?.cancel();

    _resendTimer = Timer.periodic(
      const Duration(seconds: 1),
          (timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }

        if (_timerSeconds == 0) {
          timer.cancel();
        } else {
          setState(() => _timerSeconds--);
        }
      },
    );
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    super.dispose();
  }

  // Validate the entered OTP and send the verification request through AuthBloc.
  void _verifyOtp() {
    if (_otp.length == AppConstants.defaultOtpLength) {
      context.read<AuthBloc>().add(
        AuthVerifyOtpRequested(
          mobile: widget.mobile,
          otp: _otp,
        ),
      );
    } else {
      AppSnackBar.showError(
        context,
        'Please enter a 6-digit OTP code',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,

      // Handle the system back action by returning the user to the login page.
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;

        context.go(RouteNames.login);
      },

      child: SafeScaffold(
        appBar: AppAppBar(
          title: 'Verify OTP',
          onBackPressed: () => context.go(RouteNames.login),
        ),
        body: BlocListener<AuthBloc, AuthState>(
          // Display authentication errors and newly generated debug OTP messages.
          listener: (context, state) {
            if (state is AuthFailureState) {
              AppSnackBar.showError(
                context,
                state.message,
              );
            } else if (state is AuthOtpSentSuccess &&
                state.debugOtp != null) {
              AppSnackBar.showInfo(
                context,
                'New OTP sent: ${state.debugOtp}',
              );
            }
          },
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: AppRadius.borderRadiusCard,
                    border: Border.all(
                      color: AppColors.border,
                      width: 1,
                    ),
                    boxShadow: AppShadows.softCard,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Enter Verification Code',
                        style: AppTextStyles.h2(),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Enter the 6-digit code sent to ${widget.mobile}',
                        style: AppTextStyles.bodySmall(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 20),

                      if (widget.debugOtp != null &&
                          widget.debugOtp!.isNotEmpty) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.infoLight,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: AppColors.primary.withValues(
                                alpha: 0.3,
                              ),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.key_rounded,
                                color: AppColors.primary,
                                size: 20,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'DEV OTP: ${widget.debugOtp}',
                                  style: AppTextStyles.bodyMedium(
                                    color: AppColors.primaryDark,
                                  ).copyWith(
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],

                      // Handle OTP entry and automatically verify when all digits are entered.
                      AppOtpField(
                        initialValue: widget.debugOtp,
                        onCompleted: (otp) {
                          _otp = otp;
                          _verifyOtp();
                        },
                        onChanged: (otp) => _otp = otp,
                      ),

                      const SizedBox(height: 24),

                      Center(
                        child: _timerSeconds > 0
                            ? Text(
                          'Resend OTP in 00:${_timerSeconds.toString().padLeft(2, '0')}',
                          style: AppTextStyles.bodySmall(
                            color: AppColors.textMuted,
                          ),
                        )
                            : AppTextButton(
                          label: 'Resend OTP',
                          onPressed: () {
                            // Restart the timer and request a new OTP.
                            _startTimer();

                            context.read<AuthBloc>().add(
                              AuthSendOtpRequested(
                                widget.mobile,
                              ),
                            );
                          },
                        ),
                      ),

                      const SizedBox(height: 28),

                      // Build the verification button according to the current authentication state.
                      BlocBuilder<AuthBloc, AuthState>(
                        builder: (context, state) {
                          return AppPrimaryButton(
                            label: 'Verify & Proceed',
                            isLoading: state is AuthLoading,
                            onPressed: _verifyOtp,
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}