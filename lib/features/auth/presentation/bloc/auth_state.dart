import 'package:equatable/equatable.dart';
import 'package:health192_patient/features/auth/domain/entities/user_entity.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthOtpSentSuccess extends AuthState {
  final String mobile;
  final String? debugOtp;
  const AuthOtpSentSuccess(this.mobile, {this.debugOtp});

  @override
  List<Object?> get props => [mobile, debugOtp];
}

class AuthAuthenticated extends AuthState {
  final UserEntity user;
  final bool isConsentAccepted;
  final bool isOnboardingCompleted;

  const AuthAuthenticated({
    required this.user,
    required this.isConsentAccepted,
    required this.isOnboardingCompleted,
  });

  @override
  List<Object?> get props => [user, isConsentAccepted, isOnboardingCompleted];
}

class AuthProfileIncomplete extends AuthState {
  final UserEntity user;
  const AuthProfileIncomplete(this.user);

  @override
  List<Object?> get props => [user];
}

class AuthConsentRequired extends AuthState {
  final UserEntity user;
  const AuthConsentRequired(this.user);

  @override
  List<Object?> get props => [user];
}

class AuthOnboardingRequired extends AuthState {}

class AuthUnauthenticated extends AuthState {}

class AuthFailureState extends AuthState {
  final String message;
  const AuthFailureState(this.message);

  @override
  List<Object?> get props => [message];
}
