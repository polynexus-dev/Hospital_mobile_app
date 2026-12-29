import 'package:fpdart/fpdart.dart';
import 'package:health192_patient/core/error/failures.dart';

abstract class NotificationsRepository {
  Future<Either<Failure, List<Map<String, dynamic>>>> getNotifications();
  Future<Either<Failure, void>> markNotificationRead(String id);
  Future<Either<Failure, void>> raiseCallback(String reason);
  Future<Either<Failure, void>> submitFeedback(int visitId, int rating, String comment);
  Future<Either<Failure, Map<String, dynamic>>> registerStaffPatient(Map<String, dynamic> data);
}
