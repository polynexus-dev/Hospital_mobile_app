import 'package:equatable/equatable.dart';

class UploadReportEntity extends Equatable {
  final String id;
  final String patientId;
  final String category;
  final String title;
  final String file;
  final String fileUrl;
  final String notes;
  final String uploadedBy;
  final String createdAt;

  const UploadReportEntity({
    required this.id,
    required this.patientId,
    required this.category,
    required this.title,
    required this.file,
    required this.fileUrl,
    required this.notes,
    required this.uploadedBy,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
    id,
    patientId,
    category,
    title,
    file,
    fileUrl,
    notes,
    uploadedBy,
    createdAt,
  ];
}