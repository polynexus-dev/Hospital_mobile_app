import 'package:fpdart/fpdart.dart';

import 'package:health192_patient/core/error/failures.dart';
import 'package:health192_patient/features/records/domain/entities/medical_record_entity.dart';
import 'package:health192_patient/features/records/domain/entities/prescription_entity.dart';
import 'package:health192_patient/features/records/domain/entities/upload_report_entity.dart';

abstract class RecordsRepository {
  Future<Either<Failure, List<PrescriptionEntity>>>
  getPrescriptions();

  Future<Either<Failure, PrescriptionEntity>>
  getPrescriptionDetail(String id);

  Future<Either<Failure, List<MedicalRecordEntity>>>
  getUploadedDocuments();

  Future<Either<Failure, UploadReportEntity?>>
  getLatestUploadedReport();

  Future<Either<Failure, List<MedicalRecordEntity>>>
  getReports({
    String? type,
  });

  Future<Either<Failure, String>>
  getReportFile(String id);

  Future<Either<Failure, List<Map<String, dynamic>>>>
  getVisits();

  Future<Either<Failure, UploadReportEntity>>
  uploadDocument({
    required String filePath,
  });
}