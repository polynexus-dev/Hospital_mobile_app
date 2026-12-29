import 'package:fpdart/fpdart.dart';
import 'package:health192_patient/core/error/failures.dart';
import 'package:health192_patient/core/usecase/usecase.dart';
import 'package:health192_patient/features/auth/domain/entities/user_entity.dart';
import 'package:health192_patient/features/auth/domain/repositories/auth_repository.dart';

class VerifyOtpParams {
  final String mobile;
  final String otp;
  VerifyOtpParams({required this.mobile, required this.otp});
}

class VerifyOtpUseCase
    implements UseCase<({String accessToken, String refreshToken, UserEntity user}), VerifyOtpParams> {
  final AuthRepository repository;
  VerifyOtpUseCase(this.repository);

  @override
  Future<Either<Failure, ({String accessToken, String refreshToken, UserEntity user})>> call(
      VerifyOtpParams params) async {
    return await repository.verifyOtp(params.mobile, params.otp);
  }
}
