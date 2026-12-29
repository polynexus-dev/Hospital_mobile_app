import 'package:equatable/equatable.dart';

abstract class AppointmentsEvent extends Equatable {
  const AppointmentsEvent();

  @override
  List<Object?> get props => [];
}

class AppointmentsFetchRequested extends AppointmentsEvent {
  final String status;

  const AppointmentsFetchRequested({
    this.status = 'upcoming',
  });

  @override
  List<Object?> get props => [status];
}

class BookAppointmentRequested extends AppointmentsEvent {
  final int doctorId;
  final String slotTime;
  final int? slotId;
  final int? patientId;
  final String? reason;
  final String? date;

  const BookAppointmentRequested({
    required this.doctorId,
    required this.slotTime,
    this.slotId,
    this.patientId,
    this.reason,
    this.date,
  });

  @override
  List<Object?> get props => [
    doctorId,
    slotTime,
    slotId,
    patientId,
    reason,
    date,
  ];
}

class AppointmentDetailsFetchRequested extends AppointmentsEvent {
  final String id;

  const AppointmentDetailsFetchRequested(this.id);

  @override
  List<Object?> get props => [id];
}

class AppointmentRescheduleRequested extends AppointmentsEvent {
  final String id;
  final String newSlotTime;
  final int? newSlotId;
  final String? newDate;

  const AppointmentRescheduleRequested({
    required this.id,
    required this.newSlotTime,
    this.newSlotId,
    this.newDate,
  });

  @override
  List<Object?> get props => [id, newSlotTime, newSlotId, newDate];
}

class AppointmentCancelRequested extends AppointmentsEvent {
  final String id;

  const AppointmentCancelRequested(this.id);

  @override
  List<Object?> get props => [id];
}

class QueueStatusFetchRequested extends AppointmentsEvent {
  final String id;

  const QueueStatusFetchRequested(this.id);

  @override
  List<Object?> get props => [id];
}

class AppointmentCheckinRequested extends AppointmentsEvent {
  final String id;

  const AppointmentCheckinRequested(this.id);

  @override
  List<Object?> get props => [id];
}