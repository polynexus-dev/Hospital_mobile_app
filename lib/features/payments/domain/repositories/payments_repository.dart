import 'package:fpdart/fpdart.dart';
import 'package:health192_patient/core/error/failures.dart';
import 'package:health192_patient/features/payments/domain/entities/bill_entity.dart';

abstract class PaymentsRepository {
  Future<Either<Failure, List<BillEntity>>> getBills({String? status});
  Future<Either<Failure, BillEntity>> getBillDetail(String id);
  Future<Either<Failure, void>> payBill(String billId, String paymentMethod, double amount);
  Future<Either<Failure, Map<String, dynamic>>> initiatePayment(int appointmentId, double amount);
  Future<Either<Failure, Map<String, dynamic>>> verifyPayment(String orderId, String paymentId);
  Future<Either<Failure, String>> getBillReceipt(String id);
}
