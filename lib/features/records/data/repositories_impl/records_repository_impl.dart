import 'package:fpdart/fpdart.dart';

import 'package:health192_patient/core/error/failures.dart';
import 'package:health192_patient/core/network/network_info.dart';

import 'package:health192_patient/features/records/data/datasources/records_remote_datasource.dart';
import 'package:health192_patient/features/records/domain/entities/medical_record_entity.dart';
import 'package:health192_patient/features/records/domain/entities/prescription_entity.dart';
import 'package:health192_patient/features/records/domain/entities/upload_report_entity.dart';
import 'package:health192_patient/features/records/domain/repositories/records_repository.dart';

class RecordsRepositoryImpl implements RecordsRepository {
  final RecordsRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  RecordsRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<PrescriptionEntity>>>
  getPrescriptions() async {
    try {
      final res =
      await remoteDataSource.getPrescriptions();

      return Right(res);
    } catch (e) {
      return Left(
        ServerFailure(e.toString()),
      );
    }
  }

  @override
  Future<Either<Failure, PrescriptionEntity>>
  getPrescriptionDetail(String id) async {
    try {
      final res =
      await remoteDataSource.getPrescriptionDetail(id);

      return Right(res);
    } catch (e) {
      return Left(
        ServerFailure(e.toString()),
      );
    }
  }

  @override
  Future<Either<Failure, List<MedicalRecordEntity>>>
  getUploadedDocuments() async {
    try {
      final res =
      await remoteDataSource.getUploadedDocuments();

      return Right(res);
    } catch (e) {
      return Left(
        ServerFailure(e.toString()),
      );
    }
  }

  @override
  Future<Either<Failure, UploadReportEntity?>>
  getLatestUploadedReport() async {
    try {
      final res =
      await remoteDataSource.getLatestUploadedReport();

      return Right(res);
    } catch (e) {
      return Left(
        ServerFailure(e.toString()),
      );
    }
  }

  @override
  Future<Either<Failure, List<MedicalRecordEntity>>>
  getReports({
    String? type,
  }) async {
    try {
      final res =
      await remoteDataSource.getReports(
        type: type,
      );

      return Right(res);
    } catch (e) {
      return Left(
        ServerFailure(e.toString()),
      );
    }
  }

  @override
  Future<Either<Failure, String>>
  getReportFile(String id) async {
    try {
      final res =
      await remoteDataSource.getReportFile(id);

      return Right(res);
    } catch (e) {
      return Left(
        ServerFailure(e.toString()),
      );
    }
  }

  @override
  Future<Either<Failure, List<Map<String, dynamic>>>>
  getVisits() async {
    try {
      final res =
      await remoteDataSource.getVisits();

      return Right(res);
    } catch (e) {
      return Left(
        ServerFailure(e.toString()),
      );
    }
  }

  @override
  Future<Either<Failure, UploadReportEntity>>
  uploadDocument({
    required String filePath,
  }) async {
    try {
      final res =
      await remoteDataSource.uploadDocument(
        filePath: filePath,
      );

      return Right(res);
    } catch (e) {
      return Left(
        ServerFailure(e.toString()),
      );
    }
  }
}