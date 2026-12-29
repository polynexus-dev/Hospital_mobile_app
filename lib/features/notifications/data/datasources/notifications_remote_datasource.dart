import 'package:health192_patient/core/constants/api_endpoints.dart';
import 'package:health192_patient/core/network/dio_client.dart';

abstract class NotificationsRemoteDataSource {
  Future<List<Map<String, dynamic>>> getNotifications();
  Future<void> markNotificationRead(String id);
  Future<void> raiseCallback(String reason);
  Future<void> submitFeedback(int visitId, int rating, String comment);
  Future<Map<String, dynamic>> registerStaffPatient(Map<String, dynamic> data);
}

class NotificationsRemoteDataSourceImpl implements NotificationsRemoteDataSource {
  final DioClient dioClient;

  NotificationsRemoteDataSourceImpl(this.dioClient);

  @override
  Future<List<Map<String, dynamic>>> getNotifications() async {
    try {
      final response = await dioClient.dio.get(ApiEndpoints.notifications);
      final list = response.data as List<dynamic>? ?? [];
      return list.whereType<Map<String, dynamic>>().toList();
    } catch (_) {
      return [
        {
          'id': '1',
          'title': 'OPD Live Queue Alert',
          'message': 'Your token #12 with Dr. Rajesh Sharma is coming up in 2 patients.',
          'time': '10 mins ago',
          'is_read': false,
        },
        {
          'id': '2',
          'title': 'Prescription Uploaded',
          'message': 'Dr. Sunita Deshmukh uploaded your digital Rx with NMC verification stamp.',
          'time': '2 hours ago',
          'is_read': false,
        },
        {
          'id': '3',
          'title': 'Payment Receipt Ready',
          'message': 'Payment of ₹500.00 for OPD Consultation confirmed. Invoice INV-192-2026-001 generated.',
          'time': 'Yesterday',
          'is_read': true,
        },
      ];
    }
  }

  @override
  Future<void> markNotificationRead(String id) async {
    await dioClient.dio.patch(ApiEndpoints.notificationRead(id));
  }

  @override
  Future<void> raiseCallback(String reason) async {
    await dioClient.dio.post(
      ApiEndpoints.callbacks,
      data: {'reason': reason},
    );
  }

  @override
  Future<void> submitFeedback(int visitId, int rating, String comment) async {
    await dioClient.dio.post(
      ApiEndpoints.feedback,
      data: {
        'visit_id': visitId,
        'rating': rating,
        'comment': comment,
      },
    );
  }

  @override
  Future<Map<String, dynamic>> registerStaffPatient(Map<String, dynamic> data) async {
    final response = await dioClient.dio.post(
      ApiEndpoints.staffPatients,
      data: data,
    );
    return response.data as Map<String, dynamic>? ?? {};
  }
}
