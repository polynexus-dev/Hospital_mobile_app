import 'package:fpdart/fpdart.dart';
import 'package:health192_patient/core/error/failures.dart';
import 'package:health192_patient/core/usecase/usecase.dart';
import 'package:health192_patient/features/auth/domain/repositories/auth_repository.dart';

class LogoutUseCase implements UseCase<void, NoParams> {
  final AuthRepository repository;
  LogoutUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(NoParams params) async {
    return await repository.logout();
  }
}
