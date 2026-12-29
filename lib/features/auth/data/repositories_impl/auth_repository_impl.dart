import 'package:fpdart/fpdart.dart';
import 'package:health192_patient/core/error/exceptions.dart';
import 'package:health192_patient/core/error/failures.dart';
import 'package:health192_patient/core/network/network_info.dart';
import 'package:health192_patient/core/security/secure_token_storage.dart';
import 'package:health192_patient/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:health192_patient/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:health192_patient/features/auth/domain/entities/user_entity.dart';
import 'package:health192_patient/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;
  final SecureTokenStorage tokenStorage;
  final NetworkInfo networkInfo;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.tokenStorage,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, String?>> sendOtp(String mobile) async {
    if (!await networkInfo.isConnected) return const Left(NetworkFailure());
    try {
      final otp = await remoteDataSource.sendOtp(mobile);
      return Right(otp);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, code: e.code));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ({String accessToken, String refreshToken, UserEntity user})>> verifyOtp(
      String mobile, String otp) async {
    if (!await networkInfo.isConnected) return const Left(NetworkFailure());
    try {
      final res = await remoteDataSource.verifyOtp(mobile, otp);
      final accessToken = res['access'] as String;
      final refreshToken = res['refresh'] as String? ?? '';
      
      tokenStorage.setAccessToken(accessToken);
      if (refreshToken.isNotEmpty) {
        await tokenStorage.saveRefreshToken(refreshToken);
      }

      final user = await remoteDataSource.getProfile();
      return Right((accessToken: accessToken, refreshToken: refreshToken, user: user));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, code: e.code));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> completeProfile(Map<String, dynamic> profileData) async {
    if (!await networkInfo.isConnected) return const Left(NetworkFailure());
    try {
      final user = await remoteDataSource.updateProfile(profileData);
      return Right(user);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, code: e.code));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> getProfile() async {
    if (!await networkInfo.isConnected) return const Left(NetworkFailure());
    try {
      final user = await remoteDataSource.getProfile();
      return Right(user);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, code: e.code));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      if (await networkInfo.isConnected) {
        await remoteDataSource.logout();
      }
    } catch (_) {}
    await tokenStorage.clearAllTokens();
    return const Right(null);
  }

  @override
  Future<Either<Failure, void>> registerFcmToken(String token) async {
    if (!await networkInfo.isConnected) return const Left(NetworkFailure());
    try {
      await remoteDataSource.registerDeviceToken(token);
      return const Right(null);
    } catch (_) {
      return const Right(null);
    }
  }

  @override
  Future<Either<Failure, bool>> isConsentAccepted() async {
    try {
      final val = await localDataSource.isConsentAccepted();
      return Right(val);
    } catch (e) {
      return const Right(false);
    }
  }

  @override
  Future<Either<Failure, void>> acceptConsent() async {
    try {
      await localDataSource.acceptConsent();
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> isOnboardingCompleted() async {
    try {
      final val = await localDataSource.isOnboardingCompleted();
      return Right(val);
    } catch (e) {
      return const Right(false);
    }
  }

  @override
  Future<Either<Failure, void>> setOnboardingCompleted() async {
    try {
      await localDataSource.setOnboardingCompleted();
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }
}
