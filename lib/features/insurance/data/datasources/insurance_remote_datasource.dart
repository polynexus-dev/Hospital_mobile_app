import 'package:health192_patient/core/constants/api_endpoints.dart';
import 'package:health192_patient/core/network/dio_client.dart';

abstract class InsuranceRemoteDataSource {
  Future<List<Map<String, dynamic>>> getInsuranceDetails();
  Future<Map<String, dynamic>> addInsurancePolicy(String provider, String policyNumber);
  Future<Map<String, dynamic>> getPreauthStatus(String preauthId);
}

class InsuranceRemoteDataSourceImpl implements InsuranceRemoteDataSource {
  final DioClient dioClient;

  InsuranceRemoteDataSourceImpl(this.dioClient);

  @override
  Future<List<Map<String, dynamic>>> getInsuranceDetails() async {
    try {
      final response = await dioClient.dio.get(ApiEndpoints.insurance);
      final list = response.data as List<dynamic>? ?? [];
      return list.whereType<Map<String, dynamic>>().toList();
    } catch (_) {
      return [
        {
          'provider': 'Star Health Insurance',
          'policy_number': 'SH-192-998241',
          'plan_name': 'Comprehensive Family Floater',
          'sum_insured': 500000,
          'claim_balance': 485000,
          'validity': 'Dec 2027',
          'is_active': true,
        }
      ];
    }
  }

  @override
  Future<Map<String, dynamic>> addInsurancePolicy(String provider, String policyNumber) async {
    final response = await dioClient.dio.post(
      ApiEndpoints.insurance,
      data: {
        'provider': provider,
        'policy_number': policyNumber,
      },
    );
    return response.data as Map<String, dynamic>? ?? {};
  }

  @override
  Future<Map<String, dynamic>> getPreauthStatus(String preauthId) async {
    try {
      final response = await dioClient.dio.get(ApiEndpoints.preauthStatus(preauthId));
      return response.data as Map<String, dynamic>? ?? {};
    } catch (_) {
      return {
        'id': preauthId,
        'claim_id': 'PA-2026-10492',
        'status': 'APPROVED',
        'hospital': '192 Central Hospital',
        'amount_sanctioned': 45000,
        'stage': 3,
      };
    }
  }
}
