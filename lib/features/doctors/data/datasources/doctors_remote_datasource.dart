
import 'package:health192_patient/core/constants/api_endpoints.dart';
import 'package:health192_patient/core/network/dio_client.dart';
import 'package:health192_patient/features/doctors/domain/entities/department_entity.dart';
import 'package:health192_patient/features/doctors/domain/entities/doctor_entity.dart';
import 'package:health192_patient/features/doctors/domain/entities/doctor_slot_entity.dart';
import 'package:health192_patient/features/doctors/domain/entities/hospital_entity.dart';

abstract class DoctorsRemoteDataSource {
  Future<List<HospitalEntity>> getHospitals();

  Future<HospitalEntity> getHospitalDetails(String id);

  Future<List<DepartmentEntity>> getDepartments();

  Future<List<DoctorEntity>> getDoctors({
    String? departmentId,
    String? query,
  });

  Future<DoctorEntity> getDoctorProfile(String id);

  Future<List<DoctorSlotEntity>> getDoctorSlots(String id, String date);
}

class DoctorsRemoteDataSourceImpl implements DoctorsRemoteDataSource {
  final DioClient dioClient;

  DoctorsRemoteDataSourceImpl(this.dioClient);

  @override
  Future<List<HospitalEntity>> getHospitals() async {
    final response = await dioClient.dio.get(
      ApiEndpoints.hospitals,
    );

    final list = response.data as List<dynamic>? ?? [];

    return list
        .map(
          (e) => HospitalEntity(
        id: e['id']?.toString() ?? '1',
        name: e['name'] ?? '192 Central Hospital',
        address: e['address'] ?? '123 Health Ave',
        city: e['city'] ?? 'Mumbai',
        phone: e['phone'] ?? '+91 1800 192 0000',
      ),
    )
        .toList();
  }

  @override
  Future<HospitalEntity> getHospitalDetails(String id) async {
    final response = await dioClient.dio.get(
      ApiEndpoints.hospitalDetail(id),
    );

    final e = response.data as Map<String, dynamic>;

    return HospitalEntity(
      id: e['id']?.toString() ?? id,
      name: e['name'] ?? '192 Central Hospital',
      address: e['address'] ?? '123 Health Ave',
      city: e['city'] ?? 'Mumbai',
      phone: e['phone'] ?? '+91 1800 192 0000',
    );
  }

  @override
  Future<List<DepartmentEntity>> getDepartments() async {
    final response = await dioClient.dio.get(
      ApiEndpoints.departments,
    );

    final list = response.data as List<dynamic>? ?? [];

    return list
        .map(
          (e) => DepartmentEntity(
        id: e['id']?.toString() ?? '1',
        name: e['name'] ?? 'General Medicine',
      ),
    )
        .toList();
  }

  @override
  Future<List<DoctorEntity>> getDoctors({
    String? departmentId,
    String? query,
  }) async {
    final params = <String, dynamic>{};

    if (departmentId != null && departmentId.isNotEmpty) {
      params['department'] = departmentId;
    }

    if (query != null && query.isNotEmpty) {
      params['q'] = query;
    }

    final response = await dioClient.dio.get(
      ApiEndpoints.doctors,
      queryParameters: params,
    );

    final list = response.data as List<dynamic>? ?? [];

    return list
        .map(
          (e) => DoctorEntity(
        id: e['id']?.toString() ?? '1',
        name: e['name'] ?? e['doctor_name'] ?? 'Dr. Specialist',
        qualification: e['qualification'] ?? 'MBBS, MD',
        departmentName: e['department_name'] ?? 'Cardiology',
        departmentId: e['department']?.toString() ?? '1',
        hospitalName: e['hospital_name'] ?? 'Polynexus Demo Hospital',
        experienceYears: e['experience']?.toString() ?? '10 yrs',
        consultationFee: e['consultation_fee']?.toString() ?? '500',
        registrationNumber: e['registration_number'] as String?,
      ),
    )
        .toList();
  }

  @override
  Future<DoctorEntity> getDoctorProfile(String id) async {
    final response = await dioClient.dio.get(
      ApiEndpoints.doctorDetail(id),
    );

    final e = response.data as Map<String, dynamic>;

    return DoctorEntity(
      id: e['id']?.toString() ?? id,
      name: e['name'] ?? 'Dr. Specialist',
      qualification: e['qualification'] ?? 'MBBS, MD',
      departmentName: e['department_name'] ?? 'Cardiology',
      departmentId: e['department']?.toString() ?? '1',
      hospitalName: e['hospital_name'] ?? 'Polynexus Demo Hospital',
      experienceYears: e['experience']?.toString() ?? '10 yrs',
      consultationFee: e['consultation_fee']?.toString() ?? '500',
      registrationNumber: e['registration_number'] as String?,
    );
  }

  @override
  Future<List<DoctorSlotEntity>> getDoctorSlots(
      String id,
      String date,
      ) async {
    final response = await dioClient.dio.get(
      ApiEndpoints.doctorSlots(id),
      queryParameters: {'date': date},
    );

    final dynamic rawData = response.data;

    final List<dynamic> list = rawData is List
        ? rawData
        : (rawData is Map && rawData['results'] is List
        ? rawData['results'] as List<dynamic>
        : (rawData is Map && rawData['slots'] is List
        ? rawData['slots'] as List<dynamic>
        : <dynamic>[]));

    final List<DoctorSlotEntity> slots = [];

    for (final item in list) {
      if (item is! Map) {
        continue;
      }

      final rawSlot =
          item['slot_time'] ?? item['time'] ?? item['start_time'];

      if (rawSlot == null || rawSlot.toString().trim().isEmpty) {
        continue;
      }

      final slotValue = rawSlot.toString().trim();

      String formattedSlot;

      if (slotValue.contains('T')) {
        formattedSlot = slotValue;
      } else if (RegExp(r'^\d{1,2}:\d{2}(:\d{2})?$')
          .hasMatch(slotValue)) {
        final parts = slotValue.split(':');

        final hour = parts[0].padLeft(2, '0');
        final minute = parts[1].padLeft(2, '0');
        final second = parts.length > 2
            ? parts[2].padLeft(2, '0')
            : '00';

        formattedSlot = '${date}T$hour:$minute:$second';
      } else {
        continue;
      }

      bool isAvailable = true;

      if (item['is_available'] != null) {
        isAvailable = item['is_available'] == true ||
            item['is_available'].toString().toLowerCase() == 'true';
      } else if (item['available'] != null) {
        isAvailable = item['available'] == true ||
            item['available'].toString().toLowerCase() == 'true';
      } else if (item['is_booked'] != null) {
        isAvailable = !(item['is_booked'] == true ||
            item['is_booked'].toString().toLowerCase() == 'true');
      } else if (item['status'] != null) {
        final statusStr =
        item['status'].toString().toLowerCase().trim();

        isAvailable = statusStr == 'free' ||
            statusStr == 'available' ||
            statusStr == 'open';
      }

      final slotId = item['id']?.toString() ??
          item['slot_id']?.toString() ??
          item['slot']?.toString();

      slots.add(
        DoctorSlotEntity(
          id: slotId,
          slotTime: formattedSlot,
          isAvailable: isAvailable,
        ),
      );
    }

    return slots;
  }
}
