import 'package:health192_patient/core/constants/api_endpoints.dart';
import 'package:health192_patient/core/network/dio_client.dart';
import 'package:health192_patient/features/auth/data/models/user_model.dart';
import 'package:health192_patient/features/profile/data/models/family_member_model.dart';

abstract class ProfileRemoteDataSource {
  Future<UserModel> getProfile();
  Future<UserModel> updateProfile(Map<String, dynamic> data);
  Future<List<FamilyMemberModel>> getFamilyMembers();
  Future<FamilyMemberModel> addFamilyMember(Map<String, dynamic> data);
  Future<FamilyMemberModel> updateFamilyMember(String id, Map<String, dynamic> data);
  Future<void> deleteFamilyMember(String id);
  Future<void> updatePreferences(Map<String, dynamic> preferences);
}

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  final DioClient dioClient;

  ProfileRemoteDataSourceImpl(this.dioClient);

  @override
  Future<UserModel> getProfile() async {
    final response = await dioClient.dio.get(ApiEndpoints.profile);
    return UserModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<UserModel> updateProfile(Map<String, dynamic> data) async {
    final response = await dioClient.dio.patch(
      ApiEndpoints.profile,
      data: data,
    );
    return UserModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<List<FamilyMemberModel>> getFamilyMembers() async {
    final response = await dioClient.dio.get(ApiEndpoints.familyMembers);
    final list = response.data as List<dynamic>? ?? [];
    return list.map((item) => FamilyMemberModel.fromJson(item as Map<String, dynamic>)).toList();
  }

  @override
  Future<FamilyMemberModel> addFamilyMember(Map<String, dynamic> data) async {
    final response = await dioClient.dio.post(
      ApiEndpoints.familyMembers,
      data: data,
    );
    return FamilyMemberModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<FamilyMemberModel> updateFamilyMember(String id, Map<String, dynamic> data) async {
    final response = await dioClient.dio.patch(
      ApiEndpoints.familyMemberDetail(id),
      data: data,
    );
    return FamilyMemberModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> deleteFamilyMember(String id) async {
    await dioClient.dio.delete(ApiEndpoints.familyMemberDetail(id));
  }

  @override
  Future<void> updatePreferences(Map<String, dynamic> preferences) async {
    await dioClient.dio.patch(
      ApiEndpoints.preferences,
      data: preferences,
    );
  }
}
