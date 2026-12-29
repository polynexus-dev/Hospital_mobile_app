import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  final String? id;
  final String mobile;
  final String? firstName;
  final String? lastName;
  final String? email;
  final String? dateOfBirth;
  final bool dobIsEstimated;
  final String? gender;
  final String? alternateMobile;
  final String? whatsapp;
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
  final String? insuranceProvider;
  final String? insurancePolicyNumber;
  final String? bloodGroup;
  final String? preferredLanguage;
  final bool isProfileComplete;

  const UserEntity({
    this.id,
    required this.mobile,
    this.firstName,
    this.lastName,
    this.email,
    this.dateOfBirth,
    this.dobIsEstimated = false,
    this.gender,
    this.alternateMobile,
    this.whatsapp,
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
    this.insuranceProvider,
    this.insurancePolicyNumber,
    this.bloodGroup,
    this.preferredLanguage,
    this.isProfileComplete = false,
  });

  String get fullName => '${firstName ?? ''} ${lastName ?? ''}'.trim();

  @override
  List<Object?> get props => [
    id, mobile, firstName, lastName, email, dateOfBirth, dobIsEstimated,
    gender, alternateMobile, whatsapp, address, city, country, state,
    district, subDistrict, villageOrArea, pincode, nationality,
    nationalIdType, nationalIdNumber, insuranceProvider,
    insurancePolicyNumber, bloodGroup, preferredLanguage,
    isProfileComplete,
  ];
}
