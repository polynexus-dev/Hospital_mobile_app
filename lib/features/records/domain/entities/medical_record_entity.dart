import 'package:equatable/equatable.dart';

class MedicalRecordEntity extends Equatable {
  final String id;
  final String title;
  final String category;
  final String date;
  final String doctorName;
  final String hospitalName;
  final String fileUrl;
  final String fileSize;

  const MedicalRecordEntity({
    required this.id,
    required this.title,
    required this.category,
    required this.date,
    required this.doctorName,
    required this.hospitalName,
    required this.fileUrl,
    required this.fileSize,
  });

  @override
  List<Object?> get props => [
    id,
    title,
    category,
    date,
    doctorName,
    hospitalName,
    fileUrl,
    fileSize,
  ];
}