import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:health192_patient/core/usecase/usecase.dart';
import 'package:health192_patient/features/auth/domain/repositories/auth_repository.dart';
import 'package:health192_patient/features/auth/domain/usecases/complete_profile_usecase.dart';
import 'package:health192_patient/features/auth/domain/usecases/logout_usecase.dart';
import 'package:health192_patient/features/auth/domain/usecases/send_otp_usecase.dart';
import 'package:health192_patient/features/auth/domain/usecases/verify_otp_usecase.dart';
import 'package:health192_patient/features/auth/presentation/bloc/auth_event.dart';
import 'package:health192_patient/features/auth/presentation/bloc/auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final SendOtpUseCase sendOtpUseCase;
  final VerifyOtpUseCase verifyOtpUseCase;
  final CompleteProfileUseCase completeProfileUseCase;
  final LogoutUseCase logoutUseCase;
  final AuthRepository repository;

  AuthBloc({
    required this.sendOtpUseCase,
    required this.verifyOtpUseCase,
    required this.completeProfileUseCase,
    required this.logoutUseCase,
    required this.repository,
  }) : super(AuthInitial()) {
    on<AuthCheckRequested>(_onAuthCheckRequested, transformer: restartable());
    on<AuthSendOtpRequested>(_onSendOtpRequested, transformer: droppable());
    on<AuthVerifyOtpRequested>(_onVerifyOtpRequested, transformer: droppable());
    on<AuthCompleteProfileRequested>(_onCompleteProfileRequested, transformer: droppable());
    on<AuthConsentAcceptedRequested>(_onConsentAcceptedRequested);
    on<AuthOnboardingCompletedRequested>(_onOnboardingCompletedRequested);
    on<AuthLogoutRequested>(_onLogoutRequested);
  }

  Future<void> _onAuthCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final onboardingRes = await repository.isOnboardingCompleted();
    final isOnboardingDone = onboardingRes.getOrElse((_) => false);

    if (!isOnboardingDone) {
      emit(AuthOnboardingRequired());
      return;
    }

    final profileRes = await repository.getProfile();
    await profileRes.fold(
      (failure) async {
        emit(AuthUnauthenticated());
      },
      (user) async {
        if (!user.isProfileComplete) {
          emit(AuthProfileIncomplete(user));
          return;
        }

        final consentRes = await repository.isConsentAccepted();
        final isConsentDone = consentRes.getOrElse((_) => false);

        if (!isConsentDone) {
          emit(AuthConsentRequired(user));
          return;
        }

        emit(AuthAuthenticated(
          user: user,
          isConsentAccepted: true,
          isOnboardingCompleted: true,
        ));
      },
    );
  }

  Future<void> _onSendOtpRequested(
    AuthSendOtpRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final result = await sendOtpUseCase(event.mobile);
    result.fold(
      (failure) => emit(AuthFailureState(failure.message)),
      (otp) => emit(AuthOtpSentSuccess(event.mobile, debugOtp: otp)),
    );
  }

  Future<void> _onVerifyOtpRequested(
    AuthVerifyOtpRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final result = await verifyOtpUseCase(VerifyOtpParams(
      mobile: event.mobile,
      otp: event.otp,
    ));

    await result.fold(
      (failure) async => emit(AuthFailureState(failure.message)),
      (data) async {
        if (!data.user.isProfileComplete) {
          emit(AuthProfileIncomplete(data.user));
          return;
        }

        final consentRes = await repository.isConsentAccepted();
        final isConsentDone = consentRes.getOrElse((_) => false);

        if (!isConsentDone) {
          emit(AuthConsentRequired(data.user));
          return;
        }

        emit(AuthAuthenticated(
          user: data.user,
          isConsentAccepted: true,
          isOnboardingCompleted: true,
        ));
      },
    );
  }

  Future<void> _onCompleteProfileRequested(
    AuthCompleteProfileRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final result = await completeProfileUseCase(event.profileData);

    await result.fold(
      (failure) async => emit(AuthFailureState(failure.message)),
      (user) async {
        final consentRes = await repository.isConsentAccepted();
        final isConsentDone = consentRes.getOrElse((_) => false);

        if (!isConsentDone) {
          emit(AuthConsentRequired(user));
          return;
        }

        emit(AuthAuthenticated(
          user: user,
          isConsentAccepted: true,
          isOnboardingCompleted: true,
        ));
      },
    );
  }

  Future<void> _onConsentAcceptedRequested(
    AuthConsentAcceptedRequested event,
    Emitter<AuthState> emit,
  ) async {
    await repository.acceptConsent();
    add(AuthCheckRequested());
  }

  Future<void> _onOnboardingCompletedRequested(
    AuthOnboardingCompletedRequested event,
    Emitter<AuthState> emit,
  ) async {
    await repository.setOnboardingCompleted();
    emit(AuthUnauthenticated());
  }

  Future<void> _onLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    await logoutUseCase(const NoParams());
    emit(AuthUnauthenticated());
  }
}
