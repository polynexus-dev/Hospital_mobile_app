import 'package:fpdart/fpdart.dart';
import 'package:health192_patient/core/error/failures.dart';
import 'package:health192_patient/core/network/network_info.dart';
import 'package:health192_patient/features/teleconsult/data/datasources/teleconsult_remote_datasource.dart';
import 'package:health192_patient/features/teleconsult/domain/repositories/teleconsult_repository.dart';

class TeleconsultRepositoryImpl implements TeleconsultRepository {
  final TeleconsultRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  TeleconsultRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, Map<String, dynamic>>> initiateSession(int appointmentId) async {
    if (!await networkInfo.isConnected) return const Left(NetworkFailure());
    try {
      final res = await remoteDataSource.initiateSession(appointmentId);
      return Right(res);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> getVideoRoomToken(String sessionId) async {
    if (!await networkInfo.isConnected) return const Left(NetworkFailure());
    try {
      final res = await remoteDataSource.getVideoRoomToken(sessionId);
      return Right(res);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
