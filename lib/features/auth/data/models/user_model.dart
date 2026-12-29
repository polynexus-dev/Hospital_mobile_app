import 'package:health192_patient/features/auth/domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    super.id,
    required super.mobile,
    super.firstName,
    super.lastName,
    super.email,
    super.dateOfBirth,
    super.dobIsEstimated,
    super.gender,
    super.alternateMobile,
    super.whatsapp,
    super.address,
    super.city,
    super.country,
    super.state,
    super.district,
    super.subDistrict,
    super.villageOrArea,
    super.pincode,
    super.nationality,
    super.nationalIdType,
    super.nationalIdNumber,
    super.insuranceProvider,
    super.insurancePolicyNumber,
    super.bloodGroup,
    super.preferredLanguage,
    super.isProfileComplete,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final firstName = json['first_name'] as String?;
    final lastName = json['last_name'] as String?;
    final isComplete = (firstName?.isNotEmpty ?? false) &&
        (lastName?.isNotEmpty ?? false);

    return UserModel(
      id: json['patient_id']?.toString() ?? json['id']?.toString(),
      mobile: json['mobile']?.toString() ?? '',
      firstName: firstName,
      lastName: lastName,
      email: json['email'] as String?,
      dateOfBirth: json['date_of_birth'] as String?,
      dobIsEstimated: json['dob_is_estimated'] as bool? ?? false,
      gender: json['gender'] as String?,
      alternateMobile: json['alternate_mobile'] as String?,
      whatsapp: json['whatsapp'] as String?,
      address: json['address'] as String?,
      city: json['city'] as String?,
      country: json['country'] as String?,
      state: json['state'] as String?,
      district: json['district'] as String?,
      subDistrict: json['sub_district'] as String?,
      villageOrArea: json['village_or_area'] as String?,
      pincode: json['pincode'] as String?,
      nationality: json['nationality'] as String?,
      nationalIdType: json['national_id_type'] as String?,
      nationalIdNumber: json['national_id_number'] as String?,
      insuranceProvider: json['insurance_provider'] as String?,
      insurancePolicyNumber: json['insurance_policy_number'] as String?,
      bloodGroup: json['blood_group'] as String?,
      preferredLanguage: json['preferred_language'] as String?,
      isProfileComplete: isComplete,
    );
  }

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    'mobile': mobile,
    if (firstName != null) 'first_name': firstName,
    if (lastName != null) 'last_name': lastName,
    if (email != null) 'email': email,
    if (dateOfBirth != null) 'date_of_birth': dateOfBirth,
    'dob_is_estimated': dobIsEstimated,
    if (gender != null) 'gender': gender,
    if (alternateMobile != null) 'alternate_mobile': alternateMobile,
    if (whatsapp != null) 'whatsapp': whatsapp,
    if (address != null) 'address': address,
    if (city != null) 'city': city,
    if (country != null) 'country': country,
    if (state != null) 'state': state,
    if (district != null) 'district': district,
    if (subDistrict != null) 'sub_district': subDistrict,
    if (villageOrArea != null) 'village_or_area': villageOrArea,
    if (pincode != null) 'pincode': pincode,
    if (nationality != null) 'nationality': nationality,
    if (nationalIdType != null) 'national_id_type': nationalIdType,
    if (nationalIdNumber != null) 'national_id_number': nationalIdNumber,
    if (insuranceProvider != null) 'insurance_provider': insuranceProvider,
    if (insurancePolicyNumber != null)
      'insurance_policy_number': insurancePolicyNumber,
    if (bloodGroup != null) 'blood_group': bloodGroup,
    if (preferredLanguage != null) 'preferred_language': preferredLanguage,
  };
}

