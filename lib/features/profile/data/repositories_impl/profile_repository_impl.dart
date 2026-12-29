
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';
import 'package:health192_patient/core/error/exceptions.dart';
import 'package:health192_patient/core/error/failures.dart';
import 'package:health192_patient/core/network/network_info.dart';
import 'package:health192_patient/features/auth/domain/entities/user_entity.dart';
import 'package:health192_patient/features/profile/data/datasources/profile_remote_datasource.dart';
import 'package:health192_patient/features/profile/domain/entities/family_member.dart';
import 'package:health192_patient/features/profile/domain/repositories/profile_repository.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  ProfileRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, UserEntity>> getProfile() async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      final res = await remoteDataSource.getProfile();
      return Right(res);
    } on DioException catch (e) {
      debugPrint('========== GET PROFILE ERROR ==========');
      debugPrint('STATUS CODE: ${e.response?.statusCode}');
      debugPrint('RESPONSE DATA: ${e.response?.data}');
      debugPrint('REQUEST URL: ${e.requestOptions.uri}');
      debugPrint('=======================================');

      return Left(
        ServerFailure(
          'Get profile failed: ${e.response?.data ?? e.message}',
          code: e.response?.statusCode?.toString(),
        ),
      );
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, code: e.code));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> updateProfile(
      Map<String, dynamic> data,
      ) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      debugPrint('========== UPDATE PROFILE REQUEST ==========');
      debugPrint('REQUEST DATA KEYS: ${data.keys.toList()}');
      debugPrint('============================================');

      final res = await remoteDataSource.updateProfile(data);

      debugPrint('UPDATE PROFILE SUCCESS');

      return Right(res);
    } on DioException catch (e) {
      debugPrint('========== PROFILE UPDATE ERROR ==========');
      debugPrint('STATUS CODE: ${e.response?.statusCode}');
      debugPrint('RESPONSE DATA: ${e.response?.data}');
      debugPrint('REQUEST URL: ${e.requestOptions.uri}');
      debugPrint('REQUEST METHOD: ${e.requestOptions.method}');
      debugPrint('REQUEST DATA KEYS: ${data.keys.toList()}');
      debugPrint('==========================================');

      final responseData = e.response?.data;

      final errorMessage = responseData is Map
          ? responseData.entries
          .map((entry) => '${entry.key}: ${entry.value}')
          .join(', ')
          : responseData?.toString() ??
          e.message ??
          'Profile update failed';

      return Left(
        ServerFailure(
          'Profile update failed: $errorMessage',
          code: e.response?.statusCode?.toString(),
        ),
      );
    } on ServerException catch (e) {
      debugPrint('PROFILE SERVER ERROR: ${e.message}');
      return Left(ServerFailure(e.message, code: e.code));
    } catch (e) {
      debugPrint('PROFILE UPDATE UNKNOWN ERROR: $e');
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<FamilyMember>>> getFamilyMembers() async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      final res = await remoteDataSource.getFamilyMembers();
      return Right(res);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, code: e.code));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, FamilyMember>> addFamilyMember(
      Map<String, dynamic> data,
      ) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      final res = await remoteDataSource.addFamilyMember(data);
      return Right(res);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, code: e.code));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, FamilyMember>> updateFamilyMember(
      String id,
      Map<String, dynamic> data,
      ) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      final res = await remoteDataSource.updateFamilyMember(id, data);
      return Right(res);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, code: e.code));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteFamilyMember(String id) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      await remoteDataSource.deleteFamilyMember(id);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, code: e.code));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updatePreferences(
      Map<String, dynamic> preferences,
      ) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      await remoteDataSource.updatePreferences(preferences);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, code: e.code));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
