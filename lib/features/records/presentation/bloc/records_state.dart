import 'package:equatable/equatable.dart';

import 'package:health192_patient/features/records/domain/entities/medical_record_entity.dart';
import 'package:health192_patient/features/records/domain/entities/prescription_entity.dart';
import 'package:health192_patient/features/records/domain/entities/upload_report_entity.dart';

abstract class RecordsState extends Equatable {
  const RecordsState();

  @override
  List<Object?> get props => [];
}

class RecordsInitial extends RecordsState {}

class RecordsLoading extends RecordsState {}

class PrescriptionsLoaded extends RecordsState {
  final List<PrescriptionEntity> prescriptions;

  const PrescriptionsLoaded(this.prescriptions);

  @override
  List<Object?> get props => [prescriptions];
}

class PrescriptionDetailLoaded extends RecordsState {
  final PrescriptionEntity prescription;

  const PrescriptionDetailLoaded(this.prescription);

  @override
  List<Object?> get props => [prescription];
}

class ReportsLoaded extends RecordsState {
  final List<MedicalRecordEntity> reports;

  const ReportsLoaded(this.reports);

  @override
  List<Object?> get props => [reports];
}

class VisitsLoaded extends RecordsState {
  final List<Map<String, dynamic>> visits;

  const VisitsLoaded(this.visits);

  @override
  List<Object?> get props => [visits];
}

class UploadedDocumentsLoaded extends RecordsState {
  final List<MedicalRecordEntity> documents;

  const UploadedDocumentsLoaded(this.documents);

  @override
  List<Object?> get props => [documents];
}

class LatestUploadedReportLoaded extends RecordsState {
  final UploadReportEntity? report;

  const LatestUploadedReportLoaded(this.report);

  @override
  List<Object?> get props => [report];
}

class RecordUploadSuccess extends RecordsState {
  final UploadReportEntity report;

  const RecordUploadSuccess(this.report);

  @override
  List<Object?> get props => [report];
}

class RecordsFailureState extends RecordsState {
  final String message;

  const RecordsFailureState(this.message);

  @override
  List<Object?> get props => [message];
}