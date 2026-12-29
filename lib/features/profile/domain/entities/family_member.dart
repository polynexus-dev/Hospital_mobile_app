import 'package:equatable/equatable.dart';

class FamilyMember extends Equatable {
  final String id;
  final String firstName;
  final String lastName;
  final String dateOfBirth;
  final bool dobIsEstimated;
  final String gender;
  final String mobile;
  final String? alternateMobile;
  final String? whatsapp;
  final String? email;
  final String? address;
  final String? city;
  final String? country;
  final String? state;
  final String? district;
  final String? subDistrict;
  final String? villageOrArea;
  final String? pincode;
  final String? nationality;
  final String? nationalIdType;
  final String? nationalIdNumber;
  final String? bloodGroup;
  final String? insuranceProvider;
  final String? insurancePolicyName;
  final String? insurancePolicyNumber;
  final String? attendantName;
  final String? attendantPhone;
  final String? attendantRelation;
  final String? relationshipToGuardian;
  final String? preferredLanguage;
  final bool isActive;

  const FamilyMember({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.dateOfBirth,
    this.dobIsEstimated = false,
    required this.gender,
    required this.mobile,
    this.alternateMobile,
    this.whatsapp,
    this.email,
    this.address,
    this.city,
    this.country,
    this.state,
    this.district,
    this.subDistrict,
    this.villageOrArea,
    this.pincode,
    this.nationality,
    this.nationalIdType,
    this.nationalIdNumber,
    this.bloodGroup,
    this.insuranceProvider,
    this.insurancePolicyName,
    this.insurancePolicyNumber,
    this.attendantName,
    this.attendantPhone,
    this.attendantRelation,
    this.relationshipToGuardian,
    this.preferredLanguage,
    this.isActive = true,
  });

  String get fullName => '$firstName $lastName'.trim();

  bool get isMinor {
    try {
      final dob = DateTime.parse(dateOfBirth);
      final today = DateTime.now();
      var age = today.year - dob.year;
      if (today.month < dob.month ||
          (today.month == dob.month && today.day < dob.day)) {
        age--;
      }
      return age < 18;
    } catch (_) {
      return false;
    }
  }

  @override
  List<Object?> get props => [
    id,
    firstName,
    lastName,
    dateOfBirth,
    dobIsEstimated,
    gender,
    mobile,
    alternateMobile,
    whatsapp,
    email,
    address,
    city,
    country,
    state,
    district,
    subDistrict,
    villageOrArea,
    pincode,
    nationality,
    nationalIdType,
    nationalIdNumber,
    bloodGroup,
    insuranceProvider,
    insurancePolicyName,
    insurancePolicyNumber,
    attendantName,
    attendantPhone,
    attendantRelation,
    relationshipToGuardian,
    preferredLanguage,
    isActive,
  ];
}
