import 'package:health192_patient/core/constants/api_endpoints.dart';
import 'package:health192_patient/core/network/dio_client.dart';

abstract class TeleconsultRemoteDataSource {
  Future<Map<String, dynamic>> initiateSession(int appointmentId);
  Future<String> getVideoRoomToken(String sessionId);
}

class TeleconsultRemoteDataSourceImpl implements TeleconsultRemoteDataSource {
  final DioClient dioClient;

  TeleconsultRemoteDataSourceImpl(this.dioClient);

  @override
  Future<Map<String, dynamic>> initiateSession(int appointmentId) async {
    final response = await dioClient.dio.post(
      ApiEndpoints.teleconsultSessions,
      data: {'appointment_id': appointmentId},
    );
    return response.data as Map<String, dynamic>? ?? {};
  }

  @override
  Future<String> getVideoRoomToken(String sessionId) async {
    final response = await dioClient.dio.get(
      ApiEndpoints.teleconsultToken(sessionId),
    );
    final data = response.data;
    if (data is Map && data['token'] != null) {
      return data['token'].toString();
    }
    return data?.toString() ?? 'secure_video_token_192';
  }
}
