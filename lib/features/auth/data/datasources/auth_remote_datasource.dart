import 'package:health192_patient/core/constants/api_endpoints.dart';
import 'package:health192_patient/core/network/dio_client.dart';
import 'package:health192_patient/features/auth/data/models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<String?> sendOtp(String mobile);
  Future<Map<String, dynamic>> verifyOtp(String mobile, String otp);
  Future<UserModel> updateProfile(Map<String, dynamic> data);
  Future<UserModel> getProfile();
  Future<void> logout();
  Future<void> registerDeviceToken(String fcmToken);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final DioClient dioClient;

  AuthRemoteDataSourceImpl(this.dioClient);

  @override
  Future<String?> sendOtp(String mobile) async {
    final response = await dioClient.dio.post(
      ApiEndpoints.sendOtp,
      data: {'mobile': mobile},
    );
    final data = response.data;
    if (data is Map && data.containsKey('otp') && data['otp'] != null) {
      return data['otp'].toString();
    }
    return null;
  }

  @override
  Future<Map<String, dynamic>> verifyOtp(String mobile, String otp) async {
    final response = await dioClient.dio.post(
      ApiEndpoints.verifyOtp,
      data: {
        'mobile': mobile,
        'otp': otp,
      },
    );
    return response.data as Map<String, dynamic>;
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
  Future<UserModel> getProfile() async {
    final response = await dioClient.dio.get(ApiEndpoints.profile);
    return UserModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> logout() async {
    await dioClient.dio.post(ApiEndpoints.logout);
  }

  @override
  Future<void> registerDeviceToken(String fcmToken) async {
    await dioClient.dio.post(
      ApiEndpoints.registerDevice,
      data: {'fcm_token': fcmToken},
    );
  }
}
