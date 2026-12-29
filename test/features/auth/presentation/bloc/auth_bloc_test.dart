import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:health192_patient/core/error/failures.dart';
import 'package:health192_patient/features/auth/domain/repositories/auth_repository.dart';
import 'package:health192_patient/features/auth/domain/usecases/complete_profile_usecase.dart';
import 'package:health192_patient/features/auth/domain/usecases/logout_usecase.dart';
import 'package:health192_patient/features/auth/domain/usecases/send_otp_usecase.dart';
import 'package:health192_patient/features/auth/domain/usecases/verify_otp_usecase.dart';
import 'package:health192_patient/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:health192_patient/features/auth/presentation/bloc/auth_event.dart';
import 'package:health192_patient/features/auth/presentation/bloc/auth_state.dart';
import 'package:mocktail/mocktail.dart';

class MockSendOtpUseCase extends Mock implements SendOtpUseCase {}
class MockVerifyOtpUseCase extends Mock implements VerifyOtpUseCase {}
class MockCompleteProfileUseCase extends Mock implements CompleteProfileUseCase {}
class MockLogoutUseCase extends Mock implements LogoutUseCase {}
class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late AuthBloc authBloc;
  late MockSendOtpUseCase mockSendOtpUseCase;
  late MockVerifyOtpUseCase mockVerifyOtpUseCase;
  late MockCompleteProfileUseCase mockCompleteProfileUseCase;
  late MockLogoutUseCase mockLogoutUseCase;
  late MockAuthRepository mockAuthRepository;

  setUp(() {
    mockSendOtpUseCase = MockSendOtpUseCase();
    mockVerifyOtpUseCase = MockVerifyOtpUseCase();
    mockCompleteProfileUseCase = MockCompleteProfileUseCase();
    mockLogoutUseCase = MockLogoutUseCase();
    mockAuthRepository = MockAuthRepository();

    authBloc = AuthBloc(
      sendOtpUseCase: mockSendOtpUseCase,
      verifyOtpUseCase: mockVerifyOtpUseCase,
      completeProfileUseCase: mockCompleteProfileUseCase,
      logoutUseCase: mockLogoutUseCase,
      repository: mockAuthRepository,
    );
  });

  tearDown(() {
    authBloc.close();
  });

  test('initial state is AuthInitial', () {
    expect(authBloc.state, isA<AuthInitial>());
  });

  group('AuthSendOtpRequested', () {
    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, AuthOtpSentSuccess] when sendOtp succeeds',
      build: () {
        when(() => mockSendOtpUseCase(any()))
            .thenAnswer((_) async => const Right<Failure, String?>('243156'));
        return authBloc;
      },
      act: (bloc) => bloc.add(const AuthSendOtpRequested('9876543210')),
      expect: () => [
        isA<AuthLoading>(),
        const AuthOtpSentSuccess('9876543210', debugOtp: '243156'),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, AuthFailureState] when sendOtp fails',
      build: () {
        when(() => mockSendOtpUseCase(any()))
            .thenAnswer((_) async => const Left(ServerFailure('Invalid phone number')));
        return authBloc;
      },
      act: (bloc) => bloc.add(const AuthSendOtpRequested('000')),
      expect: () => [
        isA<AuthLoading>(),
        const AuthFailureState('Invalid phone number'),
      ],
    );
  });
}
