import 'package:fpdart/fpdart.dart';
import 'package:health192_patient/core/error/failures.dart';
import 'package:health192_patient/core/network/network_info.dart';
import 'package:health192_patient/features/payments/data/datasources/payments_remote_datasource.dart';
import 'package:health192_patient/features/payments/domain/entities/bill_entity.dart';
import 'package:health192_patient/features/payments/domain/repositories/payments_repository.dart';

class PaymentsRepositoryImpl implements PaymentsRepository {
  final PaymentsRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  PaymentsRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<BillEntity>>> getBills({String? status}) async {
    try {
      final res = await remoteDataSource.getBills(status: status);
      return Right(res);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, BillEntity>> getBillDetail(String id) async {
    try {
      final res = await remoteDataSource.getBillDetail(id);
      return Right(res);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> payBill(String billId, String paymentMethod, double amount) async {
    try {
      await remoteDataSource.payBill(billId, paymentMethod, amount);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> initiatePayment(int appointmentId, double amount) async {
    try {
      final res = await remoteDataSource.initiatePayment(appointmentId, amount);
      return Right(res);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> verifyPayment(String orderId, String paymentId) async {
    try {
      final res = await remoteDataSource.verifyPayment(orderId, paymentId);
      return Right(res);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> getBillReceipt(String id) async {
    try {
      final res = await remoteDataSource.getBillReceipt(id);
      return Right(res);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
