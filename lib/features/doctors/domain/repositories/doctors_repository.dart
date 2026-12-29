import 'package:fpdart/fpdart.dart';
import 'package:health192_patient/core/error/failures.dart';
import 'package:health192_patient/features/doctors/domain/entities/department_entity.dart';
import 'package:health192_patient/features/doctors/domain/entities/doctor_entity.dart';
import 'package:health192_patient/features/doctors/domain/entities/doctor_slot_entity.dart';
import 'package:health192_patient/features/doctors/domain/entities/hospital_entity.dart';

abstract class DoctorsRepository {
  Future<Either<Failure, List<HospitalEntity>>> getHospitals();
  Future<Either<Failure, HospitalEntity>> getHospitalDetails(String id);
  Future<Either<Failure, List<DepartmentEntity>>> getDepartments();
  Future<Either<Failure, List<DoctorEntity>>> getDoctors({String? departmentId, String? query});
  Future<Either<Failure, DoctorEntity>> getDoctorProfile(String id);
  Future<Either<Failure, List<DoctorSlotEntity>>> getDoctorSlots(String id, String date);
}
