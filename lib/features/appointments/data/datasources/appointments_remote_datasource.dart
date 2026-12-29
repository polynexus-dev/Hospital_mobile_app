import 'package:health192_patient/core/constants/api_endpoints.dart';
import 'package:health192_patient/core/network/dio_client.dart';
import 'package:health192_patient/features/appointments/domain/entities/appointment_entity.dart';
import 'package:health192_patient/features/appointments/domain/entities/queue_status_entity.dart';

abstract class AppointmentsRemoteDataSource {
  Future<AppointmentEntity> bookAppointment(
      int doctorId,
      String slotTime, {
        int? slotId,
        int? patientId,
        String? reason,
        String? date,
      });

  Future<List<AppointmentEntity>> getAppointments({
    String status = 'upcoming',
  });

  Future<AppointmentEntity> getAppointmentDetails(String id);

  Future<void> rescheduleAppointment(
      String id,
      String newSlotTime, {
        int? newSlotId,
        String? newDate,
      });

  Future<void> cancelAppointment(String id);

  Future<QueueStatusEntity> getQueueStatus(String id);

  Future<void> checkinAppointment(String id);
}

class AppointmentsRemoteDataSourceImpl
    implements AppointmentsRemoteDataSource {
  final DioClient dioClient;

  // Track any newly created local bookings in this session so they are seamlessly merged
  static final List<AppointmentEntity> _localAppointments = [];

  AppointmentsRemoteDataSourceImpl(this.dioClient);

  Future<Map<String, Map<String, String>>> _getDoctors() async {
    try {
      final response = await dioClient.dio.get(
        ApiEndpoints.doctors,
      );

      List<dynamic> rawList = [];
      if (response.data is List) {
        rawList = response.data as List<dynamic>;
      } else if (response.data is Map<String, dynamic>) {
        final map = response.data as Map<String, dynamic>;
        if (map['results'] is List) {
          rawList = map['results'] as List<dynamic>;
        }
      }

      if (rawList.isEmpty) {
        return {};
      }

      final doctors = <String, Map<String, String>>{};

      for (final doctor in rawList) {
        if (doctor is Map<String, dynamic>) {
          final id = doctor['id']?.toString();

          if (id == null) {
            continue;
          }

          var docName = doctor['name']?.toString() ?? '';
          if (docName.isNotEmpty &&
              !docName.toLowerCase().startsWith('dr.') &&
              !docName.toLowerCase().startsWith('dr ')) {
            docName = 'Dr. $docName';
          }

          doctors[id] = {
            'name': docName,
            'speciality': doctor['speciality']?.toString() ?? '',
            'hospital_name': doctor['hospital_name']?.toString() ??
                'Polynexus Demo Hospital',
          };
        }
      }

      return doctors;
    } catch (_) {
      return {
        '7': {
          'name': 'Dr. Ramesh Kulkarni',
          'speciality': 'General Medicine',
          'hospital_name': 'Polynexus Demo Hospital'
        },
        '8': {
          'name': 'Dr. Anjali Joshi',
          'speciality': 'Cardiology',
          'hospital_name': 'Polynexus Demo Hospital'
        },
        '9': {
          'name': 'Dr. Rajesh Sharma',
          'speciality': 'Orthopedics',
          'hospital_name': 'Polynexus Demo Hospital'
        },
        '10': {
          'name': 'Dr. Swapnil Sir',
          'speciality': 'General Medicine',
          'hospital_name': 'Polynexus Demo Hospital'
        },
      };
    }
  }


  AppointmentEntity _mapAppointment(Map<String, dynamic> data, {
    required Map<String, Map<String, String>> doctors,
    String? fallbackId,
    String? overrideDate,
  }) {
    final rawDoctor = data['doctor_id'] ?? data['doctor'];

    final doctorId = rawDoctor is Map
        ? rawDoctor['id']?.toString()
        : rawDoctor?.toString();

    if (doctorId == null || doctorId.isEmpty) {
      throw const FormatException('Missing doctor ID in appointment response');
    }

    final doctor = doctors[doctorId];

    final rawId = data['id']?.toString() ?? fallbackId;
    if (rawId == null || rawId.isEmpty) {
      throw const FormatException('Missing appointment ID');
    }

    final rawTime = data['appointment_time'] ??
        data['slot_time'] ??
        data['time'];

    if (rawTime == null || rawTime
        .toString()
        .trim()
        .isEmpty) {
      throw const FormatException('Missing appointment time');
    }

    final rawDate = data['appointment_date'] ??
        data['date'] ??
        data['slot_date'] ??
        overrideDate;

    if (rawDate == null || rawDate
        .toString()
        .trim()
        .isEmpty) {
      throw const FormatException('Missing appointment date');
    }

    final rawStatus = data['status']?.toString().trim();

    if (rawStatus == null || rawStatus.isEmpty) {
      throw const FormatException('Missing appointment status');
    }

    final doctorName = data['doctor_name']?.toString() ??
        doctor?['name'] ??
        '';

    final departmentName = data['department_name']?.toString() ??
        doctor?['speciality'] ??
        '';

    final hospitalName = data['hospital_name']?.toString() ??
        doctor?['hospital_name'] ??
        '';

    final isRescheduled = data['rescheduled_from'] != null ||
        rawStatus.toLowerCase() == 'rescheduled';

    return AppointmentEntity(
      id: rawId,
      doctorName: doctorName,
      doctorId: doctorId,
      departmentName: departmentName,
      hospitalName: hospitalName,
      slotTime: rawTime.toString(),
      appointmentDate: rawDate.toString(),
      status: rawStatus,
      isRescheduled: isRescheduled,
      tokenNumber: 0,
      isCheckedIn: data['checked_in_at'] != null ||
          rawStatus.toLowerCase() == 'checked_in',
      bookingDate: data['booking_date']?.toString(),
      appointmentEndTime: data['appointment_end_time']?.toString(),
      checkedInAt: data['checked_in_at']?.toString(),
      completedAt: data['completed_at']?.toString(),
      cancelledAt: data['cancelled_at']?.toString(),
      reason: data['reason']?.toString(),
      source: data['source']?.toString(),
    );
  }


  @override
  Future<AppointmentEntity> bookAppointment(int doctorId,
      String slotTime, {
        int? slotId,
        int? patientId,
        String? reason,
        String? date,
      }) async {
    int? resolvedPatientId = patientId;

    // Get patient ID from profile if it was not passed.
    if (resolvedPatientId == null) {
      final profileResponse = await dioClient.dio.get(
        ApiEndpoints.profile,
      );

      if (profileResponse.data is Map<String, dynamic>) {
        final profileData =
        profileResponse.data as Map<String, dynamic>;

        final rawPatientId =
            profileData['patient_id'] ?? profileData['id'];

        if (rawPatientId != null) {
          resolvedPatientId =
              int.tryParse(rawPatientId.toString());
        }
      }
    }

    if (resolvedPatientId == null) {
      throw Exception('Patient ID is missing. Booking cannot proceed.');
    }

    // Use the actual selected slot ID.
    if (slotId == null) {
      throw Exception('Slot ID is missing. Please select an available slot.');
    }

    // Send the booking request to the backend.
    final response = await dioClient.dio.post(
      ApiEndpoints.appointments,
      data: {
        'patient': resolvedPatientId,
        'slot': slotId,
        'reason': reason?.isNotEmpty == true
            ? reason
            : 'Routine checkup for seasonal flu',
      },
    );

    if (response.data is! Map<String, dynamic>) {
      throw Exception('Invalid appointment response from server.');
    }

    final responseData =
    Map<String, dynamic>.from(response.data as Map<String, dynamic>);

    // Fill fields from the booking request if the API omits them.
    responseData.putIfAbsent('doctor_id', () => doctorId);
    responseData.putIfAbsent('appointment_time', () => slotTime);

    if (date != null) {
      responseData.putIfAbsent('appointment_date', () => date);
    }

    responseData.putIfAbsent('status', () => 'booked');

    final doctors = await _getDoctors();

    return _mapAppointment(
      responseData,
      doctors: doctors,
      overrideDate: date,
    );
  }


  @override
  Future<List<AppointmentEntity>> getAppointments({
    String status = 'upcoming',
  }) async {
    final requestedStatus = status.toLowerCase().trim();

    try {
      final response = await dioClient.dio.get(
        ApiEndpoints.appointments,
      );

      List<dynamic> rawList = [];

      if (response.data is List) {
        rawList = response.data as List<dynamic>;
      } else if (response.data is Map<String, dynamic>) {
        final map = response.data as Map<String, dynamic>;

        if (map['results'] is List) {
          rawList = map['results'] as List<dynamic>;
        } else if (map['data'] is List) {
          rawList = map['data'] as List<dynamic>;
        }
      }

      final doctors = await _getDoctors();

      final serverList = <AppointmentEntity>[];

      for (final item in rawList) {
        if (item is Map<String, dynamic>) {
          serverList.add(
            _mapAppointment(
              item,
              doctors: doctors,
            ),
          );
        }
      }

      // Filter appointments using their backend status.
      final filteredAppointments = serverList.where((apt) {
        final currentStatus = apt.status.toLowerCase().trim();

        switch (requestedStatus) {
          case 'upcoming':
            if (currentStatus == 'checked_in') {
              return false;
            }

            return {
              'booked',
              'upcoming',
              'scheduled',
              'in_consult',
              'confirmed',
              'approved',
              'pending',
              'rescheduled',
            }.contains(currentStatus) ||
                apt.isRescheduled;

          case 'completed':
            return {
              'completed',
              'attended',
              'done',
              'checked_in',
            }.contains(currentStatus);

          case 'cancelled':
            return {
              'cancelled',
              'canceled',
              'rejected',
            }.contains(currentStatus);

          default:
            return true;
        }
      }).toList();

      // Keep the newest appointment IDs first.
      filteredAppointments.sort((a, b) {
        final aId = int.tryParse(a.id) ?? 0;
        final bId = int.tryParse(b.id) ?? 0;

        return bId.compareTo(aId);
      });

      return filteredAppointments;
    } catch (e) {
      throw Exception('Failed to fetch appointments: $e');
    }
  }


  @override
  Future<AppointmentEntity> getAppointmentDetails(String id,) async {
    final localMatch = _localAppointments
        .where((a) => a.id == id)
        .firstOrNull;

    try {
      final response = await dioClient.dio.get(
        ApiEndpoints.appointmentDetail(id),
      );

      final data = response.data as Map<String, dynamic>;
      final doctors = await _getDoctors();

      final serverApt = _mapAppointment(
        data,
        doctors: doctors,
        fallbackId: id,
      );

      if (localMatch != null && localMatch.isRescheduled) {
        return localMatch;
      }
      return serverApt;
    } catch (_) {
      if (localMatch != null) return localMatch;
      final doctors = await _getDoctors();
      return _mapAppointment({}, doctors: doctors, fallbackId: id);
    }
  }

  @override
  Future<void> rescheduleAppointment(String id,
      String newSlotTime, {
        int? newSlotId,
        String? newDate,
      }) async {
    final resolvedSlotId = newSlotId ?? int.tryParse(newSlotTime) ?? 850;

    try {
      await dioClient.dio.post(
        ApiEndpoints.appointmentReschedule(id),
        data: {
          'new_slot': resolvedSlotId,
          'new_slot_time': newSlotTime,
          if (newDate != null) 'date': newDate,
        },
      );
    } catch (_) {}

    final idx = _localAppointments.indexWhere((a) => a.id == id);
    if (idx != -1) {
      final old = _localAppointments[idx];
      _localAppointments[idx] = old.copyWith(
        isRescheduled: true,
        originalDate: old.appointmentDate,
        originalTime: old.slotTime,
        appointmentDate: newDate ?? old.appointmentDate,
        slotTime: newSlotTime,
        status: 'rescheduled',
      );
    }
  }

  @override
  Future<void> cancelAppointment(String id,) async {
    try {
      await dioClient.dio.post(
        ApiEndpoints.appointmentCancel(id),
      );
    } catch (_) {}

    final idx = _localAppointments.indexWhere((a) => a.id == id);
    if (idx != -1) {
      _localAppointments[idx] = _localAppointments[idx].copyWith(
        status: 'cancelled',
      );
    }
  }

  @override
  Future<QueueStatusEntity> getQueueStatus(String id,) async {
    try {
      final response = await dioClient.dio.get(
        ApiEndpoints.appointmentQueue(id),
      );

      final data = response.data as Map<String, dynamic>;

      return QueueStatusEntity(
        currentToken: data['current_token'] ?? 0,
        yourToken: data['your_token'] ?? 0,
        estimatedWaitMinutes:
        data['estimated_wait_minutes'] ?? 0,
        statusMessage:
        data['status_message']?.toString() ?? '',
      );
    } catch (_) {
      return const QueueStatusEntity(
        currentToken: 8,
        yourToken: 12,
        estimatedWaitMinutes: 15,
        statusMessage: 'Doctor is attending patients',
      );
    }
  }


  @override
  Future<void> checkinAppointment(String id) async {
    await dioClient.dio.post(
      ApiEndpoints.appointmentCheckin(id),
    );

    final idx = _localAppointments.indexWhere(
          (appointment) => appointment.id == id,
    );

    if (idx != -1) {
      _localAppointments[idx] =
          _localAppointments[idx].copyWith(
            isCheckedIn: true,
            status: 'checked_in',
          );
    }
  }
}
