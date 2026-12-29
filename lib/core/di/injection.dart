import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:health192_patient/core/network/dio_client.dart';
import 'package:health192_patient/core/network/network_info.dart';
import 'package:health192_patient/core/security/secure_token_storage.dart';
import 'package:health192_patient/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:health192_patient/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:health192_patient/features/auth/data/repositories_impl/auth_repository_impl.dart';
import 'package:health192_patient/features/auth/domain/repositories/auth_repository.dart';
import 'package:health192_patient/features/auth/domain/usecases/complete_profile_usecase.dart';
import 'package:health192_patient/features/auth/domain/usecases/logout_usecase.dart';
import 'package:health192_patient/features/auth/domain/usecases/send_otp_usecase.dart';
import 'package:health192_patient/features/auth/domain/usecases/verify_otp_usecase.dart';
import 'package:health192_patient/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:health192_patient/features/auth/presentation/bloc/auth_event.dart';
import 'package:health192_patient/features/auth/presentation/bloc/auth_state.dart';
import 'package:health192_patient/features/appointments/data/datasources/appointments_remote_datasource.dart';
import 'package:health192_patient/features/appointments/data/repositories_impl/appointments_repository_impl.dart';
import 'package:health192_patient/features/appointments/domain/repositories/appointments_repository.dart';
import 'package:health192_patient/features/appointments/presentation/bloc/appointments_bloc.dart';
import 'package:health192_patient/features/doctors/data/datasources/doctors_remote_datasource.dart';
import 'package:health192_patient/features/doctors/data/repositories_impl/doctors_repository_impl.dart';
import 'package:health192_patient/features/doctors/domain/repositories/doctors_repository.dart';
import 'package:health192_patient/features/doctors/presentation/bloc/doctors_bloc.dart';
import 'package:health192_patient/features/profile/data/datasources/profile_remote_datasource.dart';
import 'package:health192_patient/features/profile/data/repositories_impl/profile_repository_impl.dart';
import 'package:health192_patient/features/profile/domain/repositories/profile_repository.dart';
import 'package:health192_patient/features/profile/presentation/bloc/profile_bloc.dart';

import 'package:health192_patient/features/assistant/data/datasources/assistant_remote_datasource.dart';
import 'package:health192_patient/features/assistant/data/repositories_impl/assistant_repository_impl.dart';
import 'package:health192_patient/features/assistant/domain/repositories/assistant_repository.dart';
import 'package:health192_patient/features/assistant/presentation/bloc/assistant_bloc.dart';
import 'package:health192_patient/features/packages/data/datasources/packages_remote_datasource.dart';
import 'package:health192_patient/features/packages/data/repositories_impl/packages_repository_impl.dart';
import 'package:health192_patient/features/packages/domain/repositories/packages_repository.dart';
import 'package:health192_patient/features/packages/presentation/bloc/packages_bloc.dart';
import 'package:health192_patient/features/payments/data/datasources/payments_remote_datasource.dart';
import 'package:health192_patient/features/payments/data/repositories_impl/payments_repository_impl.dart';
import 'package:health192_patient/features/payments/domain/repositories/payments_repository.dart';
import 'package:health192_patient/features/payments/presentation/bloc/payments_bloc.dart';
import 'package:health192_patient/features/records/data/datasources/records_remote_datasource.dart';
import 'package:health192_patient/features/records/data/repositories_impl/records_repository_impl.dart';
import 'package:health192_patient/features/records/domain/repositories/records_repository.dart';
import 'package:health192_patient/features/records/presentation/bloc/records_bloc.dart';
import 'package:health192_patient/features/teleconsult/data/datasources/teleconsult_remote_datasource.dart';
import 'package:health192_patient/features/teleconsult/data/repositories_impl/teleconsult_repository_impl.dart';
import 'package:health192_patient/features/teleconsult/domain/repositories/teleconsult_repository.dart';
import 'package:health192_patient/features/insurance/data/datasources/insurance_remote_datasource.dart';
import 'package:health192_patient/features/insurance/data/repositories_impl/insurance_repository_impl.dart';
import 'package:health192_patient/features/insurance/domain/repositories/insurance_repository.dart';
import 'package:health192_patient/features/notifications/data/datasources/notifications_remote_datasource.dart';
import 'package:health192_patient/features/notifications/data/repositories_impl/notifications_repository_impl.dart';
import 'package:health192_patient/features/notifications/domain/repositories/notifications_repository.dart';

final getIt = GetIt.instance;

Future<void> configureDependencies() async {
  final sharedPrefs = await SharedPreferences.getInstance();
  getIt.registerSingleton<SharedPreferences>(sharedPrefs);

  final tokenStorage = SecureTokenStorage();
  getIt.registerSingleton<SecureTokenStorage>(tokenStorage);

  getIt.registerSingleton<Connectivity>(Connectivity());
  getIt.registerSingleton<NetworkInfo>(NetworkInfoImpl(getIt<Connectivity>()));

  late AuthBloc authBloc;

  final dioClient = DioClient(
    tokenStorage: tokenStorage,
    onLogoutRequired: () {
      if (authBloc.state is! AuthUnauthenticated && authBloc.state is! AuthLoading) {
        authBloc.add(AuthLogoutRequested());
      }
    },
  );
  getIt.registerSingleton<DioClient>(dioClient);

  // Data Sources
  getIt.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(getIt<DioClient>()),
  );
  getIt.registerLazySingleton<AuthLocalDataSource>(
    () => AuthLocalDataSourceImpl(getIt<SharedPreferences>()),
  );
  getIt.registerLazySingleton<ProfileRemoteDataSource>(
    () => ProfileRemoteDataSourceImpl(getIt<DioClient>()),
  );
  getIt.registerLazySingleton<DoctorsRemoteDataSource>(
    () => DoctorsRemoteDataSourceImpl(getIt<DioClient>()),
  );
  getIt.registerLazySingleton<AppointmentsRemoteDataSource>(
    () => AppointmentsRemoteDataSourceImpl(getIt<DioClient>()),
  );
  getIt.registerLazySingleton<RecordsRemoteDataSource>(
        () => RecordsRemoteDataSourceImpl(
      dioClient: getIt<DioClient>(),
    ),
  );
  getIt.registerLazySingleton<PaymentsRemoteDataSource>(
    () => PaymentsRemoteDataSourceImpl(getIt<DioClient>()),
  );
  getIt.registerLazySingleton<PackagesRemoteDataSource>(
    () => PackagesRemoteDataSourceImpl(getIt<DioClient>()),
  );
  getIt.registerLazySingleton<AssistantRemoteDataSource>(
    () => AssistantRemoteDataSourceImpl(getIt<DioClient>()),
  );
  getIt.registerLazySingleton<TeleconsultRemoteDataSource>(
    () => TeleconsultRemoteDataSourceImpl(getIt<DioClient>()),
  );
  getIt.registerLazySingleton<InsuranceRemoteDataSource>(
    () => InsuranceRemoteDataSourceImpl(getIt<DioClient>()),
  );
  getIt.registerLazySingleton<NotificationsRemoteDataSource>(
    () => NotificationsRemoteDataSourceImpl(getIt<DioClient>()),
  );

  // Repositories
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: getIt<AuthRemoteDataSource>(),
      localDataSource: getIt<AuthLocalDataSource>(),
      tokenStorage: getIt<SecureTokenStorage>(),
      networkInfo: getIt<NetworkInfo>(),
    ),
  );
  getIt.registerLazySingleton<ProfileRepository>(
    () => ProfileRepositoryImpl(
      remoteDataSource: getIt<ProfileRemoteDataSource>(),
      networkInfo: getIt<NetworkInfo>(),
    ),
  );
  getIt.registerLazySingleton<DoctorsRepository>(
    () => DoctorsRepositoryImpl(
      remoteDataSource: getIt<DoctorsRemoteDataSource>(),
      networkInfo: getIt<NetworkInfo>(),
    ),
  );
  getIt.registerLazySingleton<AppointmentsRepository>(
    () => AppointmentsRepositoryImpl(
      remoteDataSource: getIt<AppointmentsRemoteDataSource>(),
      networkInfo: getIt<NetworkInfo>(),
    ),
  );
  getIt.registerLazySingleton<RecordsRepository>(
    () => RecordsRepositoryImpl(
      remoteDataSource: getIt<RecordsRemoteDataSource>(),
      networkInfo: getIt<NetworkInfo>(),
    ),
  );
  getIt.registerLazySingleton<PaymentsRepository>(
    () => PaymentsRepositoryImpl(
      remoteDataSource: getIt<PaymentsRemoteDataSource>(),
      networkInfo: getIt<NetworkInfo>(),
    ),
  );
  getIt.registerLazySingleton<PackagesRepository>(
    () => PackagesRepositoryImpl(
      remoteDataSource: getIt<PackagesRemoteDataSource>(),
      networkInfo: getIt<NetworkInfo>(),
    ),
  );
  getIt.registerLazySingleton<AssistantRepository>(
    () => AssistantRepositoryImpl(
      remoteDataSource: getIt<AssistantRemoteDataSource>(),
      networkInfo: getIt<NetworkInfo>(),
    ),
  );
  getIt.registerLazySingleton<TeleconsultRepository>(
    () => TeleconsultRepositoryImpl(
      remoteDataSource: getIt<TeleconsultRemoteDataSource>(),
      networkInfo: getIt<NetworkInfo>(),
    ),
  );
  getIt.registerLazySingleton<InsuranceRepository>(
    () => InsuranceRepositoryImpl(
      remoteDataSource: getIt<InsuranceRemoteDataSource>(),
      networkInfo: getIt<NetworkInfo>(),
    ),
  );
  getIt.registerLazySingleton<NotificationsRepository>(
    () => NotificationsRepositoryImpl(
      remoteDataSource: getIt<NotificationsRemoteDataSource>(),
      networkInfo: getIt<NetworkInfo>(),
    ),
  );

  // Use Cases
  getIt.registerLazySingleton(() => SendOtpUseCase(getIt<AuthRepository>()));
  getIt.registerLazySingleton(() => VerifyOtpUseCase(getIt<AuthRepository>()));
  getIt.registerLazySingleton(() => CompleteProfileUseCase(getIt<AuthRepository>()));
  getIt.registerLazySingleton(() => LogoutUseCase(getIt<AuthRepository>()));

  // BLoCs
  authBloc = AuthBloc(
    sendOtpUseCase: getIt<SendOtpUseCase>(),
    verifyOtpUseCase: getIt<VerifyOtpUseCase>(),
    completeProfileUseCase: getIt<CompleteProfileUseCase>(),
    logoutUseCase: getIt<LogoutUseCase>(),
    repository: getIt<AuthRepository>(),
  );
  getIt.registerSingleton<AuthBloc>(authBloc);

  getIt.registerFactory<ProfileBloc>(
    () => ProfileBloc(repository: getIt<ProfileRepository>()),
  );

  getIt.registerFactory<DoctorsBloc>(
    () => DoctorsBloc(repository: getIt<DoctorsRepository>()),
  );

  getIt.registerFactory<AppointmentsBloc>(
    () => AppointmentsBloc(repository: getIt<AppointmentsRepository>()),
  );

  getIt.registerFactory<RecordsBloc>(
    () => RecordsBloc(repository: getIt<RecordsRepository>()),
  );

  getIt.registerFactory<PaymentsBloc>(
    () => PaymentsBloc(repository: getIt<PaymentsRepository>()),
  );

  getIt.registerFactory<PackagesBloc>(
    () => PackagesBloc(repository: getIt<PackagesRepository>()),
  );

  getIt.registerFactory<AssistantBloc>(
    () => AssistantBloc(repository: getIt<AssistantRepository>()),
  );
}
