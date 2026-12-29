import 'package:equatable/equatable.dart';
import 'package:health192_patient/features/doctors/domain/entities/department_entity.dart';
import 'package:health192_patient/features/doctors/domain/entities/doctor_entity.dart';
import 'package:health192_patient/features/doctors/domain/entities/doctor_slot_entity.dart';
import 'package:health192_patient/features/doctors/domain/entities/hospital_entity.dart';

abstract class DoctorsState extends Equatable {
  const DoctorsState();

  @override
  List<Object?> get props => [];
}

class DoctorsInitial extends DoctorsState {}

class DoctorsLoading extends DoctorsState {}

class DoctorsLoaded extends DoctorsState {
  final List<HospitalEntity> hospitals;
  final List<DepartmentEntity> departments;
  final List<DoctorEntity> doctors;
  final String? selectedHospitalId;
  final String? selectedDepartmentId;
  final String? searchQuery;

  // Slot information is kept inside the doctors state so fetching slots
  // does not replace the already loaded doctors and departments.
  final List<DoctorSlotEntity> slots;
  final bool isSlotsLoading;
  final String? selectedDoctorId;
  final String? selectedSlotDate;

  const DoctorsLoaded({
    this.hospitals = const [],
    required this.departments,
    required this.doctors,
    this.selectedHospitalId,
    this.selectedDepartmentId,
    this.searchQuery,
    this.slots = const [],
    this.isSlotsLoading = false,
    this.selectedDoctorId,
    this.selectedSlotDate,
  });

  DoctorsLoaded copyWith({
    List<HospitalEntity>? hospitals,
    List<DepartmentEntity>? departments,
    List<DoctorEntity>? doctors,
    String? selectedHospitalId,
    String? selectedDepartmentId,
    String? searchQuery,
    List<DoctorSlotEntity>? slots,
    bool? isSlotsLoading,
    String? selectedDoctorId,
    String? selectedSlotDate,
  }) {
    return DoctorsLoaded(
      hospitals: hospitals ?? this.hospitals,
      departments: departments ?? this.departments,
      doctors: doctors ?? this.doctors,
      selectedHospitalId:
          selectedHospitalId ?? this.selectedHospitalId,
      selectedDepartmentId:
          selectedDepartmentId ?? this.selectedDepartmentId,
      searchQuery: searchQuery ?? this.searchQuery,
      slots: slots ?? this.slots,
      isSlotsLoading: isSlotsLoading ?? this.isSlotsLoading,
      selectedDoctorId: selectedDoctorId ?? this.selectedDoctorId,
      selectedSlotDate: selectedSlotDate ?? this.selectedSlotDate,
    );
  }

  @override
  List<Object?> get props => [
    hospitals,
    departments,
    doctors,
    selectedHospitalId,
    selectedDepartmentId,
    searchQuery,
    slots,
    isSlotsLoading,
    selectedDoctorId,
    selectedSlotDate,
  ];
}

class DoctorSlotsLoaded extends DoctorsState {
  final List<DoctorSlotEntity> slots;
  final String selectedDate;

  const DoctorSlotsLoaded({
    required this.slots,
    required this.selectedDate,
  });

  @override
  List<Object?> get props => [slots, selectedDate];
}

class DoctorsFailureState extends DoctorsState {
  final String message;

  const DoctorsFailureState(this.message);

  @override
  List<Object?> get props => [message];
}