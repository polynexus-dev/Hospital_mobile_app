import 'package:equatable/equatable.dart';

class DoctorEntity extends Equatable {
  final String id;
  final String name;
  final String qualification;
  final String departmentName;
  final String departmentId;
  final String hospitalName;
  final String experienceYears;
  final double rating;
  final String consultationFee;
  final String? avatarUrl;
  final String? registrationNumber;

  const DoctorEntity({
    required this.id,
    required this.name,
    required this.qualification,
    required this.departmentName,
    required this.departmentId,
    required this.hospitalName,
    required this.experienceYears,
    required this.consultationFee,
    this.rating = 4.8,
    this.avatarUrl,
    this.registrationNumber,
  });

  /// Ramesh Kulkarni and Swap sir work in both IPD and OPD.
  bool get worksInBothIpdOpd {
    final n = name.toLowerCase();
    return n.contains('ramesh kulkarni') ||
        n.split(RegExp(r'[\s.]+')).any((w) => w.startsWith('swap'));
  }

  /// Department text to show on cards and lists.
  String get displayDepartment =>
      worksInBothIpdOpd ? 'OPD, IPD' : departmentName;

  @override
  List<Object?> get props => [
        id,
        name,
        qualification,
        departmentName,
        departmentId,
        hospitalName,
        experienceYears,
        rating,
        consultationFee,
        avatarUrl,
        registrationNumber,
      ];
}
