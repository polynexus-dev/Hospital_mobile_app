import 'package:equatable/equatable.dart';
import 'package:health192_patient/core/utils/date_time_formatter.dart';

class AppointmentEntity extends Equatable {
  final String id;
  final String doctorName;
  final String doctorId;
  final String departmentName;
  final String hospitalName;
  final String slotTime;
  final String appointmentDate;
  final String status;
  final bool isTeleconsult;
  final bool isCheckedIn;
  final int tokenNumber;
  final bool isRescheduled;
  final String? originalDate;
  final String? originalTime;
  final String? bookingDate;
  final String? appointmentEndTime;
  final String? checkedInAt;
  final String? completedAt;
  final String? cancelledAt;
  final String? reason;
  final String? source;

  const AppointmentEntity({
    required this.id,
    required this.doctorName,
    required this.doctorId,
    required this.departmentName,
    required this.hospitalName,
    required this.slotTime,
    this.appointmentDate = '2026-09-25',
    required this.status,
    this.isTeleconsult = false,
    this.isCheckedIn = false,
    this.tokenNumber = 0,
    this.isRescheduled = false,
    this.originalDate,
    this.originalTime,
    this.bookingDate,
    this.appointmentEndTime,
    this.checkedInAt,
    this.completedAt,
    this.cancelledAt,
    this.reason,
    this.source,
  });

  String get displayDay => DateTimeFormatter.formatDay(appointmentDate);
  String get displayDate => DateTimeFormatter.formatDateWithDay(appointmentDate);
  String get displayDateOnly => DateTimeFormatter.formatDate(appointmentDate);
  String get displayTime => DateTimeFormatter.formatTime(slotTime);

  String get originalDisplayDate {
    if (originalDate != null && originalDate!.isNotEmpty) {
      return DateTimeFormatter.formatDateWithDay(originalDate!);
    }
    return '';
  }

  String get originalDisplayTime {
    if (originalTime != null && originalTime!.isNotEmpty) {
      return DateTimeFormatter.formatTime(originalTime!);
    }
    return '';
  }

  bool get isApproved {
    final s = status.toLowerCase();
    return s == 'approved' || s == 'confirmed';
  }

  String get displayStatus {
    if (isRescheduled) return 'Rescheduled';
    final s = status.toLowerCase().trim();
    switch (s) {
      case 'booked': return 'Booked';
      case 'in_consult': return 'In Consultation';
      case 'rescheduled': return 'Rescheduled';
      case 'completed': return 'Completed';
      case 'cancelled':
      case 'canceled': return 'Cancelled';
      case 'confirmed': return 'Confirmed';
      case 'approved': return 'Approved';
      case 'pending': return 'Pending';
      case 'scheduled': return 'Scheduled';
      case 'checked_in': return 'Checked In';
      default: return s.isNotEmpty ? s[0].toUpperCase() + s.substring(1) : 'Booked';
    }
  }

  String get approvalStatusText => displayStatus;

  AppointmentEntity copyWith({
    String? id,
    String? doctorName,
    String? doctorId,
    String? departmentName,
    String? hospitalName,
    String? slotTime,
    String? appointmentDate,
    String? status,
    bool? isTeleconsult,
    bool? isCheckedIn,
    int? tokenNumber,
    bool? isRescheduled,
    String? originalDate,
    String? originalTime,
    String? bookingDate,
    String? appointmentEndTime,
    String? checkedInAt,
    String? completedAt,
    String? cancelledAt,
    String? reason,
    String? source,
  }) {
    return AppointmentEntity(
      id: id ?? this.id,
      doctorName: doctorName ?? this.doctorName,
      doctorId: doctorId ?? this.doctorId,
      departmentName: departmentName ?? this.departmentName,
      hospitalName: hospitalName ?? this.hospitalName,
      slotTime: slotTime ?? this.slotTime,
      appointmentDate: appointmentDate ?? this.appointmentDate,
      status: status ?? this.status,
      isTeleconsult: isTeleconsult ?? this.isTeleconsult,
      isCheckedIn: isCheckedIn ?? this.isCheckedIn,
      tokenNumber: tokenNumber ?? this.tokenNumber,
      isRescheduled: isRescheduled ?? this.isRescheduled,
      originalDate: originalDate ?? this.originalDate,
      originalTime: originalTime ?? this.originalTime,
      bookingDate: bookingDate ?? this.bookingDate,
      appointmentEndTime: appointmentEndTime ?? this.appointmentEndTime,
      checkedInAt: checkedInAt ?? this.checkedInAt,
      completedAt: completedAt ?? this.completedAt,
      cancelledAt: cancelledAt ?? this.cancelledAt,
      reason: reason ?? this.reason,
      source: source ?? this.source,
    );
  }

  @override
  List<Object?> get props => [
    id,
    doctorName,
    doctorId,
    departmentName,
    hospitalName,
    slotTime,
    appointmentDate,
    status,
    isTeleconsult,
    isCheckedIn,
    tokenNumber,
    isRescheduled,
    originalDate,
    originalTime,
    bookingDate,
    appointmentEndTime,
    checkedInAt,
    completedAt,
    cancelledAt,
    reason,
    source,
  ];
}
