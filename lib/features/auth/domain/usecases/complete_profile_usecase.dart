import 'package:fpdart/fpdart.dart';
import 'package:health192_patient/core/error/failures.dart';
import 'package:health192_patient/core/usecase/usecase.dart';
import 'package:health192_patient/features/auth/domain/entities/user_entity.dart';
import 'package:health192_patient/features/auth/domain/repositories/auth_repository.dart';

class CompleteProfileUseCase implements UseCase<UserEntity, Map<String, dynamic>> {
  final AuthRepository repository;
  CompleteProfileUseCase(this.repository);

  @override
  Future<Either<Failure, UserEntity>> call(Map<String, dynamic> params) async {
    return await repository.completeProfile(params);
  }
}
