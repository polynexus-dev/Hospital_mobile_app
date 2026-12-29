import 'package:equatable/equatable.dart';

class BillItemEntity extends Equatable {
  final String description;
  final double amount;

  const BillItemEntity({
    required this.description,
    required this.amount,
  });

  @override
  List<Object?> get props => [description, amount];
}

class BillEntity extends Equatable {
  final String id;
  final String invoiceNo;
  final String date;
  final String hospitalName;
  final String category; // 'OPD Consultation', 'Lab Test', 'Pharmacy', 'IPD Deposit'
  final double totalAmount;
  final double paidAmount;
  final String status; // 'Paid', 'Pending', 'Refunded'
  final List<BillItemEntity> items;
  final String receiptUrl;

  const BillEntity({
    required this.id,
    required this.invoiceNo,
    required this.date,
    required this.hospitalName,
    required this.category,
    required this.totalAmount,
    required this.paidAmount,
    required this.status,
    required this.items,
    this.receiptUrl = 'https://192health.org/receipts/inv_192.pdf',
  });

  bool get isPaid => status.toLowerCase() == 'paid';
  double get dueAmount => isPaid ? 0.0 : (totalAmount - paidAmount).clamp(0, totalAmount);

  @override
  List<Object?> get props => [
        id,
        invoiceNo,
        date,
        hospitalName,
        category,
        totalAmount,
        paidAmount,
        status,
        items,
        receiptUrl,
      ];
}
