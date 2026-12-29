import 'package:equatable/equatable.dart';

abstract class PaymentsEvent extends Equatable {
  const PaymentsEvent();

  @override
  List<Object?> get props => [];
}

class BillsFetchRequested extends PaymentsEvent {
  final String? status;
  const BillsFetchRequested({this.status});

  @override
  List<Object?> get props => [status];
}

class PayBillRequested extends PaymentsEvent {
  final String billId;
  final String paymentMethod;
  final double amount;

  const PayBillRequested({
    required this.billId,
    required this.paymentMethod,
    required this.amount,
  });

  @override
  List<Object?> get props => [billId, paymentMethod, amount];
}
