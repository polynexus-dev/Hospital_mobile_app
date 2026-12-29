import 'package:fpdart/fpdart.dart';
import 'package:health192_patient/core/error/failures.dart';
import 'package:health192_patient/features/packages/domain/entities/camp_entity.dart';
import 'package:health192_patient/features/packages/domain/entities/package_entity.dart';

abstract class PackagesRepository {
  Future<Either<Failure, List<PackageEntity>>> getPackages();
  Future<Either<Failure, List<CampEntity>>> getCamps();
  Future<Either<Failure, void>> bookPackage(String packageId, String date);
  Future<Either<Failure, void>> registerCamp(String campId);
}
