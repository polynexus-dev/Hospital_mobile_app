import 'package:fpdart/fpdart.dart';
import 'package:health192_patient/core/error/failures.dart';
import 'package:health192_patient/features/auth/domain/entities/user_entity.dart';

abstract class AuthRepository {
  Future<Either<Failure, String?>> sendOtp(String mobile);
  Future<Either<Failure, ({String accessToken, String refreshToken, UserEntity user})>> verifyOtp(
      String mobile, String otp);
  Future<Either<Failure, UserEntity>> completeProfile(Map<String, dynamic> profileData);
  Future<Either<Failure, UserEntity>> getProfile();
  Future<Either<Failure, void>> logout();
  Future<Either<Failure, void>> registerFcmToken(String token);
  Future<Either<Failure, bool>> isConsentAccepted();
  Future<Either<Failure, void>> acceptConsent();
  Future<Either<Failure, bool>> isOnboardingCompleted();
  Future<Either<Failure, void>> setOnboardingCompleted();
}
