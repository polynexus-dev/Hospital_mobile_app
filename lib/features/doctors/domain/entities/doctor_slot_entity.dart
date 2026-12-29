import 'package:equatable/equatable.dart';
import 'package:health192_patient/core/utils/date_time_formatter.dart';

class DoctorSlotEntity extends Equatable {
  final String? id;
  final String slotTime;
  final bool isAvailable;

  const DoctorSlotEntity({
    this.id,
    required this.slotTime,
    this.isAvailable = true,
  });

  String get displayTime => DateTimeFormatter.formatTime(slotTime);

  @override
  List<Object?> get props => [id, slotTime, isAvailable];
}
