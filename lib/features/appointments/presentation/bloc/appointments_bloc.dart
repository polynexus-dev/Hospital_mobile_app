import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:health192_patient/features/appointments/domain/repositories/appointments_repository.dart';
import 'package:health192_patient/features/appointments/presentation/bloc/appointments_event.dart';
import 'package:health192_patient/features/appointments/presentation/bloc/appointments_state.dart';

class AppointmentsBloc extends Bloc<AppointmentsEvent, AppointmentsState> {
  final AppointmentsRepository repository;

  // Ensures that only the latest tab-fetch request can update the state.
  int _fetchRequestId = 0;

  AppointmentsBloc({
    required this.repository,
  }) : super(AppointmentsInitial()) {
    on<AppointmentsFetchRequested>(
      _onFetchAppointments,
    );

    on<BookAppointmentRequested>(_onBookAppointment);

    // Fetch complete appointment details from the backend
    // when the appointment details screen requests them.
    on<AppointmentDetailsFetchRequested>(
      _onFetchAppointmentDetails,
    );

    on<AppointmentRescheduleRequested>(_onRescheduleAppointment);
    on<AppointmentCancelRequested>(_onCancelAppointment);
    on<QueueStatusFetchRequested>(_onFetchQueueStatus);
    on<AppointmentCheckinRequested>(_onCheckinAppointment);
  }

  Future<void> _onFetchAppointments(
      AppointmentsFetchRequested event,
      Emitter<AppointmentsState> emit,
      ) async {
    final requestId = ++_fetchRequestId;

    // Loading is tagged with the selected status.
    emit(AppointmentsFetchLoading(event.status));

    final res = await repository.getAppointments(
      status: event.status,
    );

    // Ignore an older response if a newer tab request has started.
    if (requestId != _fetchRequestId || emit.isDone) return;

    res.fold(
          (failure) => emit(
        AppointmentsFetchFailureState(
          message: failure.message,
          status: event.status,
        ),
      ),
          (list) => emit(
        AppointmentsLoaded(
          appointments: list,
          activeStatus: event.status,
        ),
      ),
    );
  }

  Future<void> _onBookAppointment(
      BookAppointmentRequested event,
      Emitter<AppointmentsState> emit,
      ) async {
    emit(AppointmentsLoading());

    final res = await repository.bookAppointment(
      event.doctorId,
      event.slotTime,
      slotId: event.slotId,
      patientId: event.patientId,
      reason: event.reason,
      date: event.date,
    );

    res.fold(
          (failure) => emit(
        AppointmentsFailureState(failure.message),
      ),
          (_) {
        emit(
          const AppointmentActionSuccess(
            'Appointment booked successfully',
          ),
        );

        add(
          const AppointmentsFetchRequested(
            status: 'upcoming',
          ),
        );
      },
    );
  }

  Future<void> _onFetchAppointmentDetails(
      AppointmentDetailsFetchRequested event,
      Emitter<AppointmentsState> emit,
      ) async {
    emit(AppointmentsLoading());

    final res = await repository.getAppointmentDetails(
      event.id,
    );

    res.fold(
          (failure) => emit(
        AppointmentsFailureState(failure.message),
      ),
          (appointment) => emit(
        AppointmentDetailsLoaded(appointment),
      ),
    );
  }

  Future<void> _onRescheduleAppointment(
      AppointmentRescheduleRequested event,
      Emitter<AppointmentsState> emit,
      ) async {
    emit(AppointmentsLoading());

    final res = await repository.rescheduleAppointment(
      event.id,
      event.newSlotTime,
      newSlotId: event.newSlotId,
      newDate: event.newDate,
    );

    res.fold(
          (failure) => emit(
        AppointmentsFailureState(failure.message),
      ),
          (_) {
        emit(
          const AppointmentActionSuccess(
            'Appointment rescheduled successfully',
          ),
        );

        add(
          const AppointmentsFetchRequested(
            status: 'upcoming',
          ),
        );
      },
    );
  }

  Future<void> _onCancelAppointment(
      AppointmentCancelRequested event,
      Emitter<AppointmentsState> emit,
      ) async {
    emit(AppointmentsLoading());

    final res = await repository.cancelAppointment(
      event.id,
    );

    res.fold(
          (failure) => emit(
        AppointmentsFailureState(failure.message),
      ),
          (_) {
        emit(
          const AppointmentActionSuccess(
            'Appointment cancelled',
          ),
        );

        add(
          const AppointmentsFetchRequested(
            status: 'upcoming',
          ),
        );
      },
    );
  }

  Future<void> _onFetchQueueStatus(
      QueueStatusFetchRequested event,
      Emitter<AppointmentsState> emit,
      ) async {
    final res = await repository.getQueueStatus(
      event.id,
    );

    res.fold(
          (failure) => emit(
        AppointmentsFailureState(failure.message),
      ),
          (status) => emit(
        QueueStatusLoaded(status),
      ),
    );
  }

  Future<void> _onCheckinAppointment(
      AppointmentCheckinRequested event,
      Emitter<AppointmentsState> emit,
      ) async {
    final res = await repository.checkinAppointment(
      event.id,
    );

    res.fold(
          (failure) => emit(
        AppointmentsFailureState(failure.message),
      ),
          (_) {
        emit(
          const AppointmentCheckinSuccess(
            'Checked in successfully! Token issued.',
          ),
        );
      },
    );
  }
}
