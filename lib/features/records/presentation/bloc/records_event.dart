import 'package:equatable/equatable.dart';

abstract class RecordsEvent extends Equatable {
  const RecordsEvent();

  @override
  List<Object?> get props => [];
}

class PrescriptionsFetchRequested extends RecordsEvent {
  const PrescriptionsFetchRequested();
}

class PrescriptionDetailRequested extends RecordsEvent {
  final String id;

  const PrescriptionDetailRequested(this.id);

  @override
  List<Object?> get props => [id];
}

class ReportsFetchRequested extends RecordsEvent {
  final String? type;

  const ReportsFetchRequested({
    this.type,
  });

  @override
  List<Object?> get props => [type];
}

class VisitsFetchRequested extends RecordsEvent {
  const VisitsFetchRequested();
}

class UploadedDocumentsFetchRequested extends RecordsEvent {
  const UploadedDocumentsFetchRequested();
}

class LatestUploadedReportFetchRequested extends RecordsEvent {
  const LatestUploadedReportFetchRequested();
}

class RecordUploadRequested extends RecordsEvent {
  final String filePath;

  const RecordUploadRequested({
    required this.filePath,
  });

  @override
  List<Object?> get props => [
    filePath,
  ];
}