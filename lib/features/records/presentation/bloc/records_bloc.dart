import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:health192_patient/features/records/domain/entities/upload_report_entity.dart';
import 'package:health192_patient/features/records/domain/repositories/records_repository.dart';
import 'package:health192_patient/features/records/presentation/bloc/records_event.dart';
import 'package:health192_patient/features/records/presentation/bloc/records_state.dart';

class RecordsBloc
    extends Bloc<RecordsEvent, RecordsState> {
  final RecordsRepository repository;

  UploadReportEntity? _lastUploadedReport;

  UploadReportEntity? get lastUploadedReport =>
      _lastUploadedReport;

  RecordsBloc({
    required this.repository,
  }) : super(RecordsInitial()) {
    on<PrescriptionsFetchRequested>(
      _onFetchPrescriptions,
    );

    on<PrescriptionDetailRequested>(
      _onFetchPrescriptionDetail,
    );

    on<ReportsFetchRequested>(
      _onFetchReports,
    );

    on<VisitsFetchRequested>(
      _onFetchVisits,
    );

    on<UploadedDocumentsFetchRequested>(
      _onFetchUploadedDocuments,
    );

    on<LatestUploadedReportFetchRequested>(
      _onFetchLatestUploadedReport,
    );

    on<RecordUploadRequested>(
      _onUploadRecord,
    );
  }

  Future<void> _onFetchPrescriptions(
      PrescriptionsFetchRequested event,
      Emitter<RecordsState> emit,
      ) async {
    emit(RecordsLoading());

    final res =
    await repository.getPrescriptions();

    res.fold(
          (failure) => emit(
        RecordsFailureState(
          failure.message,
        ),
      ),
          (list) => emit(
        PrescriptionsLoaded(list),
      ),
    );
  }

  Future<void> _onFetchPrescriptionDetail(
      PrescriptionDetailRequested event,
      Emitter<RecordsState> emit,
      ) async {
    emit(RecordsLoading());

    final res =
    await repository.getPrescriptionDetail(
      event.id,
    );

    res.fold(
          (failure) => emit(
        RecordsFailureState(
          failure.message,
        ),
      ),
          (prescription) => emit(
        PrescriptionDetailLoaded(
          prescription,
        ),
      ),
    );
  }

  Future<void> _onFetchReports(
      ReportsFetchRequested event,
      Emitter<RecordsState> emit,
      ) async {
    emit(RecordsLoading());

    final res =
    await repository.getReports(
      type: event.type,
    );

    res.fold(
          (failure) => emit(
        RecordsFailureState(
          failure.message,
        ),
      ),
          (list) => emit(
        ReportsLoaded(list),
      ),
    );
  }

  Future<void> _onFetchVisits(
      VisitsFetchRequested event,
      Emitter<RecordsState> emit,
      ) async {
    emit(RecordsLoading());

    final res =
    await repository.getVisits();

    res.fold(
          (failure) => emit(
        RecordsFailureState(
          failure.message,
        ),
      ),
          (list) => emit(
        VisitsLoaded(list),
      ),
    );
  }

  Future<void> _onFetchUploadedDocuments(
      UploadedDocumentsFetchRequested event,
      Emitter<RecordsState> emit,
      ) async {
    emit(RecordsLoading());

    final res =
    await repository.getUploadedDocuments();

    res.fold(
          (failure) => emit(
        RecordsFailureState(
          failure.message,
        ),
      ),
          (list) => emit(
        UploadedDocumentsLoaded(list),
      ),
    );
  }

  Future<void> _onFetchLatestUploadedReport(
      LatestUploadedReportFetchRequested event,
      Emitter<RecordsState> emit,
      ) async {
    emit(RecordsLoading());

    final res =
    await repository.getLatestUploadedReport();

    res.fold(
          (failure) => emit(
        RecordsFailureState(
          failure.message,
        ),
      ),
          (report) {
        _lastUploadedReport = report;

        emit(
          LatestUploadedReportLoaded(report),
        );
      },
    );
  }

  Future<void> _onUploadRecord(
      RecordUploadRequested event,
      Emitter<RecordsState> emit,
      ) async {
    emit(RecordsLoading());

    final res =
    await repository.uploadDocument(
      filePath: event.filePath,
    );

    res.fold(
          (failure) => emit(
        RecordsFailureState(
          failure.message,
        ),
      ),
          (report) {
        _lastUploadedReport = report;

        emit(
          RecordUploadSuccess(report),
        );
      },
    );
  }
}