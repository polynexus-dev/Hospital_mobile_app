import 'package:fpdart/fpdart.dart';
import 'package:health192_patient/core/error/failures.dart';
import 'package:health192_patient/features/appointments/domain/entities/appointment_entity.dart';
import 'package:health192_patient/features/appointments/domain/entities/queue_status_entity.dart';

abstract class AppointmentsRepository {
  Future<Either<Failure, AppointmentEntity>> bookAppointment(
    int doctorId,
    String slotTime, {
    int? slotId,
    int? patientId,
    String? reason,
    String? date,
  });
  Future<Either<Failure, List<AppointmentEntity>>> getAppointments({String status = 'upcoming'});
  Future<Either<Failure, AppointmentEntity>> getAppointmentDetails(String id);
  Future<Either<Failure, void>> rescheduleAppointment(
    String id,
    String newSlotTime, {
    int? newSlotId,
    String? newDate,
  });
  Future<Either<Failure, void>> cancelAppointment(String id);
  Future<Either<Failure, QueueStatusEntity>> getQueueStatus(String id);
  Future<Either<Failure, void>> checkinAppointment(String id);
}
