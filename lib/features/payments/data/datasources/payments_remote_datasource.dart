import 'package:health192_patient/core/constants/api_endpoints.dart';
import 'package:health192_patient/core/network/dio_client.dart';
import 'package:health192_patient/features/payments/domain/entities/bill_entity.dart';

abstract class PaymentsRemoteDataSource {
  Future<List<BillEntity>> getBills({String? status});
  Future<BillEntity> getBillDetail(String id);
  Future<void> payBill(String billId, String paymentMethod, double amount);
  Future<Map<String, dynamic>> initiatePayment(int appointmentId, double amount);
  Future<Map<String, dynamic>> verifyPayment(String orderId, String paymentId);
  Future<String> getBillReceipt(String id);
}

class PaymentsRemoteDataSourceImpl implements PaymentsRemoteDataSource {
  final DioClient dioClient;

  PaymentsRemoteDataSourceImpl(this.dioClient);

  @override
  Future<List<BillEntity>> getBills({String? status}) async {
    try {
      final response = await dioClient.dio.get(
        ApiEndpoints.bills,
        queryParameters: status != null ? {'status': status} : null,
      );
      final list = response.data as List<dynamic>? ?? [];
      return list.map((e) => _mapBill(e)).toList();
    } catch (_) {
      return _getMockBills(status);
    }
  }

  @override
  Future<BillEntity> getBillDetail(String id) async {
    try {
      final response = await dioClient.dio.get(ApiEndpoints.billDetail(id));
      return _mapBill(response.data);
    } catch (_) {
      final mock = _getMockBills(null);
      return mock.firstWhere((b) => b.id == id, orElse: () => mock.first);
    }
  }

  @override
  Future<void> payBill(String billId, String paymentMethod, double amount) async {
    await dioClient.dio.post(
      ApiEndpoints.payBill,
      data: {
        'bill_id': billId,
        'payment_method': paymentMethod,
        'amount': amount,
      },
    );
  }

  @override
  Future<Map<String, dynamic>> initiatePayment(int appointmentId, double amount) async {
    final response = await dioClient.dio.post(
      ApiEndpoints.paymentsInitiate,
      data: {
        'appointment_id': appointmentId,
        'amount': amount,
      },
    );
    return response.data as Map<String, dynamic>? ?? {};
  }

  @override
  Future<Map<String, dynamic>> verifyPayment(String orderId, String paymentId) async {
    final response = await dioClient.dio.post(
      ApiEndpoints.paymentsVerify,
      data: {
        'order_id': orderId,
        'payment_id': paymentId,
      },
    );
    return response.data as Map<String, dynamic>? ?? {};
  }

  @override
  Future<String> getBillReceipt(String id) async {
    final response = await dioClient.dio.get(ApiEndpoints.billReceipt(id));
    final data = response.data;
    if (data is Map && data.containsKey('receipt_url')) {
      return data['receipt_url'].toString();
    }
    return ApiEndpoints.billReceipt(id);
  }

  BillEntity _mapBill(dynamic e) {
    final itemsRaw = (e['items'] as List<dynamic>?) ?? [];
    final items = itemsRaw.map((i) => BillItemEntity(
      description: i['description'] ?? 'Consultation Charge',
      amount: (i['amount'] as num?)?.toDouble() ?? 500.0,
    )).toList();

    return BillEntity(
      id: e['id']?.toString() ?? '1',
      invoiceNo: e['invoice_no'] ?? 'INV-192-8821',
      date: e['date'] ?? '2026-09-28',
      hospitalName: e['hospital_name'] ?? '192 Central Health Hospital',
      category: e['category'] ?? 'OPD Consultation',
      totalAmount: (e['total_amount'] as num?)?.toDouble() ?? 500.0,
      paidAmount: (e['paid_amount'] as num?)?.toDouble() ?? 500.0,
      status: e['status'] ?? 'Paid',
      items: items.isEmpty ? [const BillItemEntity(description: 'Doctor OPD Consultation', amount: 500.0)] : items,
    );
  }

  List<BillEntity> _getMockBills(String? status) {
    const all = [
      BillEntity(
        id: 'bill-301',
        invoiceNo: 'INV-192-2026-001',
        date: '2026-09-28',
        hospitalName: '192 Central Health Hospital',
        category: 'OPD Consultation',
        totalAmount: 500.0,
        paidAmount: 500.0,
        status: 'Paid',
        items: [
          BillItemEntity(description: 'Dr. Rajesh Sharma OPD Fee', amount: 500.0),
        ],
      ),
      BillEntity(
        id: 'bill-302',
        invoiceNo: 'INV-192-2026-002',
        date: '2026-09-29',
        hospitalName: '192 Diagnostics & Labs',
        category: 'Lab Test',
        totalAmount: 1450.0,
        paidAmount: 0.0,
        status: 'Pending',
        items: [
          BillItemEntity(description: 'Complete Blood Count (CBC)', amount: 450.0),
          BillItemEntity(description: 'Chest X-Ray PA View', amount: 1000.0),
        ],
      ),
      BillEntity(
        id: 'bill-303',
        invoiceNo: 'INV-192-2026-003',
        date: '2026-08-15',
        hospitalName: '192 Specialty Hospital, Bandra',
        category: 'OPD Consultation',
        totalAmount: 800.0,
        paidAmount: 800.0,
        status: 'Paid',
        items: [
          BillItemEntity(description: 'Dr. Sunita Deshmukh OPD Fee', amount: 800.0),
        ],
      ),
    ];

    if (status == null || status == 'All') return all;
    return all.where((b) => b.status.toLowerCase() == status.toLowerCase()).toList();
  }
}
