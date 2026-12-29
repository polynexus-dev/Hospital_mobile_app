import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:health192_patient/features/payments/domain/repositories/payments_repository.dart';
import 'package:health192_patient/features/payments/presentation/bloc/payments_event.dart';
import 'package:health192_patient/features/payments/presentation/bloc/payments_state.dart';

class PaymentsBloc extends Bloc<PaymentsEvent, PaymentsState> {
  final PaymentsRepository repository;

  PaymentsBloc({required this.repository}) : super(PaymentsInitial()) {
    on<BillsFetchRequested>(_onFetchBills);
    on<PayBillRequested>(_onPayBill);
  }

  Future<void> _onFetchBills(
    BillsFetchRequested event,
    Emitter<PaymentsState> emit,
  ) async {
    emit(PaymentsLoading());
    final res = await repository.getBills(status: event.status);
    res.fold(
      (failure) => emit(PaymentsFailureState(failure.message)),
      (list) => emit(BillsLoaded(bills: list, activeStatus: event.status)),
    );
  }

  Future<void> _onPayBill(
    PayBillRequested event,
    Emitter<PaymentsState> emit,
  ) async {
    emit(PaymentsLoading());
    final res = await repository.payBill(event.billId, event.paymentMethod, event.amount);
    res.fold(
      (failure) => emit(PaymentsFailureState(failure.message)),
      (_) {
        emit(PaymentSuccessState('Payment of ₹${event.amount} successful! Receipt generated.'));
        add(BillsFetchRequested(status: event.paymentMethod));
      },
    );
  }
}
