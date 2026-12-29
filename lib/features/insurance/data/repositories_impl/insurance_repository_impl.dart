import 'package:fpdart/fpdart.dart';
import 'package:health192_patient/core/error/failures.dart';
import 'package:health192_patient/core/network/network_info.dart';
import 'package:health192_patient/features/insurance/data/datasources/insurance_remote_datasource.dart';
import 'package:health192_patient/features/insurance/domain/repositories/insurance_repository.dart';

class InsuranceRepositoryImpl implements InsuranceRepository {
  final InsuranceRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  InsuranceRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<Map<String, dynamic>>>> getInsuranceDetails() async {
    if (!await networkInfo.isConnected) return const Left(NetworkFailure());
    try {
      final res = await remoteDataSource.getInsuranceDetails();
      return Right(res);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> addInsurancePolicy(String provider, String policyNumber) async {
    if (!await networkInfo.isConnected) return const Left(NetworkFailure());
    try {
      final res = await remoteDataSource.addInsurancePolicy(provider, policyNumber);
      return Right(res);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> getPreauthStatus(String preauthId) async {
    if (!await networkInfo.isConnected) return const Left(NetworkFailure());
    try {
      final res = await remoteDataSource.getPreauthStatus(preauthId);
      return Right(res);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
