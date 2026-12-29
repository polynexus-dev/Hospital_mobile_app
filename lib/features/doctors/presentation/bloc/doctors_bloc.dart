
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:health192_patient/features/doctors/domain/entities/hospital_entity.dart';
import 'package:health192_patient/features/doctors/domain/repositories/doctors_repository.dart';
import 'package:health192_patient/features/doctors/presentation/bloc/doctors_event.dart';
import 'package:health192_patient/features/doctors/presentation/bloc/doctors_state.dart';

class DoctorsBloc extends Bloc<DoctorsEvent, DoctorsState> {
  final DoctorsRepository repository;

  DoctorsBloc({required this.repository}) : super(DoctorsInitial()) {
    on<DoctorsFetchRequested>(_onFetchDoctors);
    on<DoctorSlotsFetchRequested>(_onFetchSlots);
  }

  Future<void> _onFetchDoctors(
      DoctorsFetchRequested event,
      Emitter<DoctorsState> emit,
      ) async {
    emit(DoctorsLoading());

    final hospRes = await repository.getHospitals();
    final deptRes = await repository.getDepartments();
    final docRes = await repository.getDoctors(
      departmentId: event.departmentId,
      query: event.query,
    );

    final hospitals = hospRes.fold(
          (_) => <HospitalEntity>[],
          (h) => h,
    );

    deptRes.fold(
          (failure) => emit(DoctorsFailureState(failure.message)),
          (departments) {
        docRes.fold(
              (failure) => emit(DoctorsFailureState(failure.message)),
              (doctors) {
            emit(
              DoctorsLoaded(
                hospitals: hospitals,
                departments: departments,
                doctors: doctors,
                selectedDepartmentId: event.departmentId,
                searchQuery: event.query,
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _onFetchSlots(
      DoctorSlotsFetchRequested event,
      Emitter<DoctorsState> emit,
      ) async {
    final currentState = state;

    final DoctorsLoaded loadedState;

    if (currentState is DoctorsLoaded) {
      loadedState = currentState;
    } else {
      loadedState = const DoctorsLoaded(
        departments: [],
        doctors: [],
      );
    }

    emit(
      loadedState.copyWith(
        isSlotsLoading: true,
        slots: const [],
        selectedDoctorId: event.doctorId,
        selectedSlotDate: event.date,
      ),
    );

    final res = await repository.getDoctorSlots(
      event.doctorId,
      event.date,
    );

    // Ignore the response if this event is no longer active.
    if (emit.isDone) return;

    final latestState = state;

    if (latestState is! DoctorsLoaded ||
        latestState.selectedDoctorId != event.doctorId ||
        latestState.selectedSlotDate != event.date) {
      return;
    }

    res.fold(
          (failure) {
        emit(
          latestState.copyWith(
            isSlotsLoading: false,
            slots: const [],
          ),
        );
      },
          (slots) {
        emit(
          latestState.copyWith(
            isSlotsLoading: false,
            slots: slots,
          ),
        );
      },
    );
  }
}
