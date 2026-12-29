import 'package:dio/dio.dart';

import 'package:health192_patient/core/constants/api_endpoints.dart';
import 'package:health192_patient/core/network/dio_client.dart';

import 'package:health192_patient/features/records/domain/entities/medical_record_entity.dart';
import 'package:health192_patient/features/records/domain/entities/prescription_entity.dart';
import 'package:health192_patient/features/records/domain/entities/upload_report_entity.dart';

abstract class RecordsRemoteDataSource {
  Future<List<PrescriptionEntity>> getPrescriptions();

  Future<PrescriptionEntity> getPrescriptionDetail(
      String id,
      );

  Future<List<MedicalRecordEntity>> getUploadedDocuments();

  Future<UploadReportEntity?> getLatestUploadedReport();

  Future<List<MedicalRecordEntity>> getReports({
    String? type,
  });

  Future<String> getReportFile(
      String id,
      );

  Future<List<Map<String, dynamic>>> getVisits();

  Future<UploadReportEntity> uploadDocument({
    required String filePath,
  });
}

class RecordsRemoteDataSourceImpl
    implements RecordsRemoteDataSource {
  final DioClient dioClient;

  RecordsRemoteDataSourceImpl({
    required this.dioClient,
  });

  @override
  Future<List<PrescriptionEntity>>
  getPrescriptions() async {
    final response = await dioClient.dio.get(
      ApiEndpoints.prescriptions,
    );

    final list =
        response.data as List<dynamic>? ?? [];

    return list
        .whereType<Map<String, dynamic>>()
        .map((e) => _mapPrescription(e))
        .toList();
  }

  @override
  Future<PrescriptionEntity>
  getPrescriptionDetail(
      String id,
      ) async {
    final response = await dioClient.dio.get(
      ApiEndpoints.prescriptionDetail(id),
    );

    return _mapPrescription(
      response.data as Map<String, dynamic>,
    );
  }

  @override
  Future<List<MedicalRecordEntity>>
  getUploadedDocuments() async {
    final response = await dioClient.dio.get(
      ApiEndpoints.documents,
    );

    final list =
        response.data as List<dynamic>? ?? [];

    return list
        .whereType<Map<String, dynamic>>()
        .map((e) => _mapUploadedDocument(e))
        .toList();
  }

  @override
  Future<UploadReportEntity?>
  getLatestUploadedReport() async {
    final response = await dioClient.dio.get(
      ApiEndpoints.documents,
    );

    final list =
        response.data as List<dynamic>? ?? [];

    final documents = list
        .whereType<Map<String, dynamic>>()
        .toList();

    if (documents.isEmpty) {
      return null;
    }

    documents.sort((a, b) {
      final dateA = DateTime.tryParse(
        a['created_at']?.toString() ?? '',
      );

      final dateB = DateTime.tryParse(
        b['created_at']?.toString() ?? '',
      );

      if (dateA == null && dateB == null) {
        return 0;
      }

      if (dateA == null) {
        return -1;
      }

      if (dateB == null) {
        return 1;
      }

      return dateB.compareTo(dateA);
    });

    return _mapUploadReport(documents.first);
  }

  @override
  Future<List<MedicalRecordEntity>>
  getReports({
    String? type,
  }) async {
    final response = await dioClient.dio.get(
      ApiEndpoints.reports,
      queryParameters: {
        'type': type ?? 'lab',
      },
    );

    final list =
        response.data as List<dynamic>? ?? [];

    return list
        .whereType<Map<String, dynamic>>()
        .map((e) => _mapRecord(e))
        .toList();
  }

  @override
  Future<String> getReportFile(
      String id,
      ) async {
    final response = await dioClient.dio.get(
      ApiEndpoints.reportFile(id),
    );

    if (response.data is Map &&
        response.data['file_url'] != null) {
      return _resolveFileUrl(
        response.data['file_url'].toString(),
      );
    }

    return ApiEndpoints.reportFile(id);
  }

  @override
  Future<List<Map<String, dynamic>>>
  getVisits() async {
    final response = await dioClient.dio.get(
      ApiEndpoints.visits,
    );

    final list =
        response.data as List<dynamic>? ?? [];

    return list
        .whereType<Map<String, dynamic>>()
        .toList();
  }

  @override
  Future<UploadReportEntity>
  uploadDocument({
    required String filePath,
  }) async {
    const patientId = '85';

    final fileName =
        filePath.split('/').last;

    final formData = FormData.fromMap({
      'patient': patientId,
      'file': await MultipartFile.fromFile(
        filePath,
        filename: fileName,
      ),
    });

    final response =
    await dioClient.dio.post(
      ApiEndpoints.documents,
      data: formData,
    );

    final data =
    response.data as Map<String, dynamic>;

    return _mapUploadReport(data);
  }

  String _resolveFileUrl(String fileUrl) {
    if (fileUrl.isEmpty) {
      return '';
    }

    if (fileUrl.startsWith('http://') ||
        fileUrl.startsWith('https://')) {
      return fileUrl;
    }

    final baseUrl =
        dioClient.dio.options.baseUrl;

    final baseUri = Uri.parse(baseUrl);

    return baseUri.resolve(fileUrl).toString();
  }

  UploadReportEntity _mapUploadReport(
      Map<String, dynamic> json,
      ) {
    final file =
        json['file']?.toString() ?? '';

    return UploadReportEntity(
      id:
      json['id']?.toString() ?? '',
      patientId:
      json['patient']?.toString() ?? '',
      category:
      json['category']?.toString() ?? '',
      title:
      json['title']?.toString() ?? '',
      file: file,
      fileUrl:
      _resolveFileUrl(file),
      notes:
      json['notes']?.toString() ?? '',
      uploadedBy:
      json['uploaded_by']?.toString() ?? '',
      createdAt:
      json['created_at']?.toString() ?? '',
    );
  }

  PrescriptionEntity _mapPrescription(
      Map<String, dynamic> json,
      ) {
    return PrescriptionEntity(
      id: json['id']?.toString() ?? '',
      date:
      json['date']?.toString() ?? '',
      doctorName:
      json['doctor_name']?.toString() ?? '',
      nmcRegistrationNo:
      json['nmc_registration_no']
          ?.toString() ??
          '',
      doctorQualification:
      json['doctor_qualification']
          ?.toString() ??
          '',
      hospitalName:
      json['hospital_name']
          ?.toString() ??
          '',
      hospitalAddress:
      json['hospital_address']
          ?.toString() ??
          '',
      patientName:
      json['patient_name']
          ?.toString() ??
          '',
      patientAgeGender:
      json['patient_age_gender']
          ?.toString() ??
          '',
      diagnosis:
      json['diagnosis']?.toString() ??
          '',
      medicines:
      (json['medicines']
      as List<dynamic>? ??
          [])
          .whereType<Map<String, dynamic>>()
          .map(
            (medicine) =>
            PrescriptionItemEntity(
              medicineName:
              medicine['medicine_name']
                  ?.toString() ??
                  '',
              dosage:
              medicine['dosage']
                  ?.toString() ??
                  '',
              frequency:
              medicine['frequency']
                  ?.toString() ??
                  '',
              duration:
              medicine['duration']
                  ?.toString() ??
                  '',
              instructions:
              medicine['instructions']
                  ?.toString() ??
                  '',
            ),
      )
          .toList(),
      doctorNotes:
      json['doctor_notes']?.toString() ??
          '',
      digitalSignatureUrl:
      json['digital_signature_url']
          ?.toString() ??
          '',
    );
  }

  MedicalRecordEntity _mapRecord(
      Map<String, dynamic> json,
      ) {
    return MedicalRecordEntity(
      id:
      json['id']?.toString() ?? '',
      title:
      json['title']?.toString() ?? '',
      category:
      json['category']?.toString() ?? '',
      date:
      json['date']?.toString() ?? '',
      doctorName:
      json['doctor_name']?.toString() ?? '',
      hospitalName:
      json['hospital_name']?.toString() ?? '',
      fileUrl:
      _resolveFileUrl(
        json['file_url']?.toString() ?? '',
      ),
      fileSize:
      json['file_size']?.toString() ?? '',
    );
  }

  MedicalRecordEntity _mapUploadedDocument(
      Map<String, dynamic> json,
      ) {
    final title =
        json['title']?.toString().trim() ?? '';

    return MedicalRecordEntity(
      id:
      json['id']?.toString() ?? '',
      title: title.isEmpty
          ? 'Uploaded Document'
          : title,
      category:
      json['category']?.toString() ?? '',
      date:
      json['created_at']?.toString() ?? '',
      doctorName: '',
      hospitalName: '',
      fileUrl:
      _resolveFileUrl(
        json['file']?.toString() ?? '',
      ),
      fileSize: '',
    );
  }
}