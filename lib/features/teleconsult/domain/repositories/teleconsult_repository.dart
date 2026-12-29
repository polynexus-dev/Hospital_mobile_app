import 'package:fpdart/fpdart.dart';
import 'package:health192_patient/core/error/failures.dart';

abstract class TeleconsultRepository {
  Future<Either<Failure, Map<String, dynamic>>> initiateSession(int appointmentId);
  Future<Either<Failure, String>> getVideoRoomToken(String sessionId);
}
