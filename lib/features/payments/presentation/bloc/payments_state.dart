import 'package:equatable/equatable.dart';
import 'package:health192_patient/features/payments/domain/entities/bill_entity.dart';

abstract class PaymentsState extends Equatable {
  const PaymentsState();

  @override
  List<Object?> get props => [];
}

class PaymentsInitial extends PaymentsState {}

class PaymentsLoading extends PaymentsState {}

class BillsLoaded extends PaymentsState {
  final List<BillEntity> bills;
  final String? activeStatus;

  const BillsLoaded({
    required this.bills,
    this.activeStatus,
  });

  @override
  List<Object?> get props => [bills, activeStatus];
}

class PaymentSuccessState extends PaymentsState {
  final String message;
  const PaymentSuccessState(this.message);

  @override
  List<Object?> get props => [message];
}

class PaymentsFailureState extends PaymentsState {
  final String message;
  const PaymentsFailureState(this.message);

  @override
  List<Object?> get props => [message];
}
