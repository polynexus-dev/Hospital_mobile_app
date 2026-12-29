import 'package:equatable/equatable.dart';
import 'package:health192_patient/features/appointments/domain/entities/appointment_entity.dart';
import 'package:health192_patient/features/appointments/domain/entities/queue_status_entity.dart';

abstract class AppointmentsState extends Equatable {
  const AppointmentsState();

  @override
  List<Object?> get props => [];
}

class AppointmentsInitial extends AppointmentsState {}

// Loading state for a particular appointment tab.
class AppointmentsFetchLoading extends AppointmentsState {
  final String status;

  const AppointmentsFetchLoading(this.status);

  @override
  List<Object?> get props => [status];
}

// Failure state for a particular appointment tab.
class AppointmentsFetchFailureState extends AppointmentsState {
  final String message;
  final String status;

  const AppointmentsFetchFailureState({
    required this.message,
    required this.status,
  });

  @override
  List<Object?> get props => [message, status];
}

// General loading state retained for booking and other actions.
class AppointmentsLoading extends AppointmentsState {}

class AppointmentsLoaded extends AppointmentsState {
  final List<AppointmentEntity> appointments;
  final String activeStatus;

  const AppointmentsLoaded({
    required this.appointments,
    required this.activeStatus,
  });

  @override
  List<Object?> get props => [appointments, activeStatus];
}

class AppointmentDetailsLoaded extends AppointmentsState {
  final AppointmentEntity appointment;

  const AppointmentDetailsLoaded(this.appointment);

  @override
  List<Object?> get props => [appointment];
}

class QueueStatusLoaded extends AppointmentsState {
  final QueueStatusEntity queueStatus;

  const QueueStatusLoaded(this.queueStatus);

  @override
  List<Object?> get props => [queueStatus];
}

class AppointmentActionSuccess extends AppointmentsState {
  final String message;

  const AppointmentActionSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

// Separate success state so check-in opens the Completed tab.
class AppointmentCheckinSuccess extends AppointmentsState {
  final String message;

  const AppointmentCheckinSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class AppointmentsFailureState extends AppointmentsState {
  final String message;

  const AppointmentsFailureState(this.message);

  @override
  List<Object?> get props => [message];
}
