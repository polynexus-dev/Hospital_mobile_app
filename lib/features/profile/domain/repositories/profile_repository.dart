import 'package:fpdart/fpdart.dart';
import 'package:health192_patient/core/error/failures.dart';
import 'package:health192_patient/features/auth/domain/entities/user_entity.dart';
import 'package:health192_patient/features/profile/domain/entities/family_member.dart';

abstract class ProfileRepository {
  Future<Either<Failure, UserEntity>> getProfile();
  Future<Either<Failure, UserEntity>> updateProfile(Map<String, dynamic> data);
  Future<Either<Failure, List<FamilyMember>>> getFamilyMembers();
  Future<Either<Failure, FamilyMember>> addFamilyMember(Map<String, dynamic> data);
  Future<Either<Failure, FamilyMember>> updateFamilyMember(String id, Map<String, dynamic> data);
  Future<Either<Failure, void>> deleteFamilyMember(String id);
  Future<Either<Failure, void>> updatePreferences(Map<String, dynamic> preferences);
}
