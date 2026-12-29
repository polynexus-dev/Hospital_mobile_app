import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:health192_patient/core/error/exceptions.dart';
import 'package:health192_patient/core/error/failures.dart';
import 'package:health192_patient/core/network/network_info.dart';
import 'package:health192_patient/features/appointments/data/datasources/appointments_remote_datasource.dart';
import 'package:health192_patient/features/appointments/domain/entities/appointment_entity.dart';
import 'package:health192_patient/features/appointments/domain/entities/queue_status_entity.dart';
import 'package:health192_patient/features/appointments/domain/repositories/appointments_repository.dart';

class AppointmentsRepositoryImpl implements AppointmentsRepository {
  final AppointmentsRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  AppointmentsRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, AppointmentEntity>> bookAppointment(
    int doctorId,
    String slotTime, {
    int? slotId,
    int? patientId,
    String? reason,
    String? date,
  }) async {
    if (!await networkInfo.isConnected) return const Left(NetworkFailure());
    try {
      final res = await remoteDataSource.bookAppointment(
        doctorId,
        slotTime,
        slotId: slotId,
        patientId: patientId,
        reason: reason,
        date: date,
      );
      return Right(res);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, code: e.code));
    } on DioException catch (e) {
      if (e.error is ServerException) {
        final se = e.error as ServerException;
        return Left(ServerFailure(se.message, code: se.code));
      }
      return Left(ServerFailure(e.message ?? 'Failed to book appointment'));
    } catch (e) {
      return Left(ServerFailure(e.toString().replaceAll('Exception: ', '').replaceAll('Instance of ', '')));
    }
  }

  @override
  Future<Either<Failure, List<AppointmentEntity>>> getAppointments({String status = 'upcoming'}) async {
    if (!await networkInfo.isConnected) return const Left(NetworkFailure());
    try {
      final res = await remoteDataSource.getAppointments(status: status);
      return Right(res);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, code: e.code));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, AppointmentEntity>> getAppointmentDetails(String id) async {
    if (!await networkInfo.isConnected) return const Left(NetworkFailure());
    try {
      final res = await remoteDataSource.getAppointmentDetails(id);
      return Right(res);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, code: e.code));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> rescheduleAppointment(
    String id,
    String newSlotTime, {
    int? newSlotId,
    String? newDate,
  }) async {
    if (!await networkInfo.isConnected) return const Left(NetworkFailure());
    try {
      await remoteDataSource.rescheduleAppointment(
        id,
        newSlotTime,
        newSlotId: newSlotId,
        newDate: newDate,
      );
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, code: e.code));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> cancelAppointment(String id) async {
    if (!await networkInfo.isConnected) return const Left(NetworkFailure());
    try {
      await remoteDataSource.cancelAppointment(id);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, code: e.code));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, QueueStatusEntity>> getQueueStatus(String id) async {
    if (!await networkInfo.isConnected) return const Left(NetworkFailure());
    try {
      final res = await remoteDataSource.getQueueStatus(id);
      return Right(res);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, code: e.code));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> checkinAppointment(String id) async {
    if (!await networkInfo.isConnected) return const Left(NetworkFailure());
    try {
      await remoteDataSource.checkinAppointment(id);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, code: e.code));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
