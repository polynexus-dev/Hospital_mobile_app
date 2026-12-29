import 'package:fpdart/fpdart.dart';
import 'package:health192_patient/core/error/failures.dart';
import 'package:health192_patient/core/usecase/usecase.dart';
import 'package:health192_patient/features/auth/domain/repositories/auth_repository.dart';

class SendOtpUseCase implements UseCase<String?, String> {
  final AuthRepository repository;
  SendOtpUseCase(this.repository);

  @override
  Future<Either<Failure, String?>> call(String mobile) async {
    return await repository.sendOtp(mobile);
  }
}
