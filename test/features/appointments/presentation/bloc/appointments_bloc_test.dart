import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:health192_patient/features/appointments/domain/entities/appointment_entity.dart';
import 'package:health192_patient/features/appointments/domain/repositories/appointments_repository.dart';
import 'package:health192_patient/features/appointments/presentation/bloc/appointments_bloc.dart';
import 'package:health192_patient/features/appointments/presentation/bloc/appointments_event.dart';
import 'package:health192_patient/features/appointments/presentation/bloc/appointments_state.dart';
import 'package:mocktail/mocktail.dart';

class MockAppointmentsRepository extends Mock implements AppointmentsRepository {}

void main() {
  late AppointmentsBloc appointmentsBloc;
  late MockAppointmentsRepository mockAppointmentsRepository;

  const tAppointment = AppointmentEntity(
    id: 'apt-101',
    doctorName: 'Dr. Rajesh Sharma',
    doctorId: 'doc-001',
    departmentName: 'Cardiology',
    hospitalName: '192 Super Specialty Hospital',
    slotTime: '10:30 AM',
    status: 'CONFIRMED',
    tokenNumber: 14,
  );

  setUp(() {
    mockAppointmentsRepository = MockAppointmentsRepository();
    appointmentsBloc = AppointmentsBloc(repository: mockAppointmentsRepository);
  });

  tearDown(() {
    appointmentsBloc.close();
  });

  test('initial state is AppointmentsInitial', () {
    expect(appointmentsBloc.state, isA<AppointmentsInitial>());
  });

  group('AppointmentsFetchRequested', () {
    blocTest<AppointmentsBloc, AppointmentsState>(
      'emits [AppointmentsLoading, AppointmentsLoaded] when fetching appointments succeeds',
      build: () {
        when(() => mockAppointmentsRepository.getAppointments(status: any(named: 'status')))
            .thenAnswer((_) async => const Right([tAppointment]));
        return appointmentsBloc;
      },
      act: (bloc) => bloc.add(const AppointmentsFetchRequested(status: 'upcoming')),
      expect: () => [
        isA<AppointmentsLoading>(),
        const AppointmentsLoaded(
          appointments: [tAppointment],
          activeStatus: 'upcoming',
        ),
      ],
    );
  });
}
