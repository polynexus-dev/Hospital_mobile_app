import 'package:fpdart/fpdart.dart';
import 'package:health192_patient/core/error/failures.dart';
import 'package:health192_patient/core/network/network_info.dart';
import 'package:health192_patient/features/packages/data/datasources/packages_remote_datasource.dart';
import 'package:health192_patient/features/packages/domain/entities/camp_entity.dart';
import 'package:health192_patient/features/packages/domain/entities/package_entity.dart';
import 'package:health192_patient/features/packages/domain/repositories/packages_repository.dart';

class PackagesRepositoryImpl implements PackagesRepository {
  final PackagesRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  PackagesRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<PackageEntity>>> getPackages() async {
    try {
      final res = await remoteDataSource.getPackages();
      return Right(res);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<CampEntity>>> getCamps() async {
    try {
      final res = await remoteDataSource.getCamps();
      return Right(res);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> bookPackage(String packageId, String date) async {
    try {
      await remoteDataSource.bookPackage(packageId, date);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> registerCamp(String campId) async {
    try {
      await remoteDataSource.registerCamp(campId);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
