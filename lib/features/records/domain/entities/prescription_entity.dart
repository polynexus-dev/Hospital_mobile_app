import 'package:equatable/equatable.dart';

class PrescriptionItemEntity extends Equatable {
  final String medicineName;
  final String dosage; // e.g. "500 mg"
  final String frequency; // e.g. "1-0-1 (After Meals)"
  final String duration; // e.g. "5 Days"
  final String instructions;

  const PrescriptionItemEntity({
    required this.medicineName,
    required this.dosage,
    required this.frequency,
    required this.duration,
    required this.instructions,
  });

  @override
  List<Object?> get props => [medicineName, dosage, frequency, duration, instructions];
}

class PrescriptionEntity extends Equatable {
  final String id;
  final String date;
  final String doctorName;
  final String nmcRegistrationNo;
  final String doctorQualification;
  final String hospitalName;
  final String hospitalAddress;
  final String patientName;
  final String patientAgeGender;
  final String diagnosis;
  final List<PrescriptionItemEntity> medicines;
  final String doctorNotes;
  final String digitalSignatureUrl;

  const PrescriptionEntity({
    required this.id,
    required this.date,
    required this.doctorName,
    required this.nmcRegistrationNo,
    required this.doctorQualification,
    required this.hospitalName,
    required this.hospitalAddress,
    required this.patientName,
    required this.patientAgeGender,
    required this.diagnosis,
    required this.medicines,
    required this.doctorNotes,
    this.digitalSignatureUrl = 'https://192health.org/sig/doc_192.png',
  });

  @override
  List<Object?> get props => [
        id,
        date,
        doctorName,
        nmcRegistrationNo,
        doctorQualification,
        hospitalName,
        hospitalAddress,
        patientName,
        patientAgeGender,
        diagnosis,
        medicines,
        doctorNotes,
        digitalSignatureUrl,
      ];
}
