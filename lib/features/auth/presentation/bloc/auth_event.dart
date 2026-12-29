import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AuthCheckRequested extends AuthEvent {}

class AuthSendOtpRequested extends AuthEvent {
  final String mobile;
  const AuthSendOtpRequested(this.mobile);

  @override
  List<Object?> get props => [mobile];
}

class AuthVerifyOtpRequested extends AuthEvent {
  final String mobile;
  final String otp;
  const AuthVerifyOtpRequested({required this.mobile, required this.otp});

  @override
  List<Object?> get props => [mobile, otp];
}

class AuthCompleteProfileRequested extends AuthEvent {
  final Map<String, dynamic> profileData;
  const AuthCompleteProfileRequested(this.profileData);

  @override
  List<Object?> get props => [profileData];
}

class AuthConsentAcceptedRequested extends AuthEvent {}

class AuthOnboardingCompletedRequested extends AuthEvent {}

class AuthLogoutRequested extends AuthEvent {}
