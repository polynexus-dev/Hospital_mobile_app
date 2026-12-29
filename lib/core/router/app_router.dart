import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:health192_patient/core/router/route_names.dart';
import 'package:health192_patient/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:health192_patient/features/auth/presentation/bloc/auth_state.dart';
import 'package:health192_patient/features/auth/presentation/pages/complete_profile_page.dart';
import 'package:health192_patient/features/auth/presentation/pages/consent_notice_page.dart';
import 'package:health192_patient/features/auth/presentation/pages/login_page.dart';
import 'package:health192_patient/features/auth/presentation/pages/onboarding_page.dart';
import 'package:health192_patient/features/auth/presentation/pages/otp_verify_page.dart';
import 'package:health192_patient/features/auth/presentation/pages/splash_page.dart';
import 'package:health192_patient/features/appointments/domain/entities/appointment_entity.dart';
import 'package:health192_patient/features/appointments/presentation/pages/appointment_detail_page.dart';
import 'package:health192_patient/features/doctors/domain/entities/doctor_entity.dart';
import 'package:health192_patient/features/doctors/presentation/pages/doctor_detail_page.dart';
import 'package:health192_patient/features/assistant/presentation/pages/ai_assistant_page.dart';
import 'package:health192_patient/features/insurance/presentation/pages/insurance_claims_page.dart';
import 'package:health192_patient/features/notifications/presentation/pages/notifications_page.dart';
import 'package:health192_patient/features/packages/presentation/pages/packages_camps_page.dart';
import 'package:health192_patient/features/payments/presentation/pages/billing_history_page.dart';
import 'package:health192_patient/features/teleconsult/presentation/pages/teleconsult_room_page.dart';
import 'package:health192_patient/shared/showcase/design_system_showcase_page.dart';
import 'package:health192_patient/shared/widgets/navigation/main_shell_page.dart';

GoRouter createRouter(
    AuthBloc authBloc,
    ValueNotifier<bool> splashCompleted,
    ) {
  return GoRouter(
    initialLocation: RouteNames.splash,
    refreshListenable: _BlocRefreshListenable(
      authBloc,
      splashCompleted,
    ),
    redirect: (BuildContext context, GoRouterState state) {
      final authState = authBloc.state;
      final location = state.matchedLocation;

      if (location == RouteNames.designSystem) {
        return null;
      }

      // Keep the splash screen as the first visible screen
      // until the 3-second splash duration is completed.
      if (!splashCompleted.value) {
        return location == RouteNames.splash
            ? null
            : RouteNames.splash;
      }

      if (authState is AuthLoading) {
        return null;
      }

      if (authState is AuthInitial) {
        return location == RouteNames.splash
            ? null
            : RouteNames.splash;
      }

      if (authState is AuthOnboardingRequired) {
        return location == RouteNames.onboarding
            ? null
            : RouteNames.onboarding;
      }

      if (authState is AuthFailureState) {
        return null;
      }

      if (authState is AuthUnauthenticated) {
        if (location == RouteNames.login ||
            location == RouteNames.otpVerify) {
          return null;
        }

        return RouteNames.login;
      }

      if (authState is AuthOtpSentSuccess) {
        return location == RouteNames.otpVerify
            ? null
            : RouteNames.otpVerify;
      }

      if (authState is AuthProfileIncomplete) {
        return location == RouteNames.completeProfile
            ? null
            : RouteNames.completeProfile;
      }

      if (authState is AuthConsentRequired) {
        return location == RouteNames.consent
            ? null
            : RouteNames.consent;
      }

      if (authState is AuthAuthenticated) {
        if (location == RouteNames.splash ||
            location == RouteNames.login ||
            location == RouteNames.otpVerify ||
            location == RouteNames.onboarding ||
            location == RouteNames.completeProfile ||
            location == RouteNames.consent) {
          return RouteNames.mainShell;
        }
      }

      return null;
    },
    routes: [
      GoRoute(
        path: RouteNames.splash,
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: RouteNames.onboarding,
        builder: (context, state) => const OnboardingPage(),
      ),
      GoRoute(
        path: RouteNames.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: RouteNames.otpVerify,
        builder: (context, state) {
          final authState = authBloc.state;

          final mobile = authState is AuthOtpSentSuccess
              ? authState.mobile
              : (state.extra is String ? state.extra as String : '');

          final debugOtp =
          authState is AuthOtpSentSuccess ? authState.debugOtp : null;

          return OtpVerifyPage(
            mobile: mobile,
            debugOtp: debugOtp,
          );
        },
      ),
      GoRoute(
        path: RouteNames.completeProfile,
        builder: (context, state) => const CompleteProfilePage(),
      ),
      GoRoute(
        path: RouteNames.consent,
        builder: (context, state) => const ConsentNoticePage(),
      ),
      GoRoute(
        path: RouteNames.designSystem,
        builder: (context, state) => const DesignSystemShowcasePage(),
      ),
      GoRoute(
        path: RouteNames.mainShell,
        builder: (context, state) => const MainShellPage(),
      ),
      GoRoute(
        path: RouteNames.doctorDetail,
        builder: (context, state) {
          final doctor = state.extra as DoctorEntity;
          return DoctorDetailPage(doctor: doctor);
        },
      ),
      GoRoute(
        path: RouteNames.appointmentDetail,
        builder: (context, state) {
          final appointment = state.extra as AppointmentEntity;
          return AppointmentDetailPage(appointment: appointment);
        },
      ),
      GoRoute(
        path: RouteNames.billingHistory,
        builder: (context, state) => const BillingHistoryPage(),
      ),
      GoRoute(
        path: RouteNames.packagesCamps,
        builder: (context, state) => const PackagesCampsPage(),
      ),
      GoRoute(
        path: RouteNames.teleconsultRoom,
        builder: (context, state) => const TeleconsultRoomPage(),
      ),
      GoRoute(
        path: RouteNames.aiAssistant,
        builder: (context, state) => const AiAssistantPage(),
      ),
      GoRoute(
        path: RouteNames.insuranceClaims,
        builder: (context, state) => const InsuranceClaimsPage(),
      ),
      GoRoute(
        path: RouteNames.notifications,
        builder: (context, state) => const NotificationsPage(),
      ),
    ],
  );
}

class _BlocRefreshListenable extends ChangeNotifier {
  _BlocRefreshListenable(
      AuthBloc bloc,
      ValueNotifier<bool> splashCompleted,
      ) {
    bloc.stream.listen((_) {
      notifyListeners();
    });

    splashCompleted.addListener(notifyListeners);
  }
}