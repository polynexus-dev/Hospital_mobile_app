import 'package:fpdart/fpdart.dart';
import 'package:health192_patient/core/error/failures.dart';

abstract class InsuranceRepository {
  Future<Either<Failure, List<Map<String, dynamic>>>> getInsuranceDetails();
  Future<Either<Failure, Map<String, dynamic>>> addInsurancePolicy(String provider, String policyNumber);
  Future<Either<Failure, Map<String, dynamic>>> getPreauthStatus(String preauthId);
}
