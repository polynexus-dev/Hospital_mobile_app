import 'package:equatable/equatable.dart';

abstract class DoctorsEvent extends Equatable {
  const DoctorsEvent();

  @override
  List<Object?> get props => [];
}

class DoctorsFetchRequested extends DoctorsEvent {
  final String? departmentId;
  final String? query;

  const DoctorsFetchRequested({this.departmentId, this.query});

  @override
  List<Object?> get props => [departmentId, query];
}

class DoctorSlotsFetchRequested extends DoctorsEvent {
  final String doctorId;
  final String date;

  const DoctorSlotsFetchRequested({required this.doctorId, required this.date});

  @override
  List<Object?> get props => [doctorId, date];
}
