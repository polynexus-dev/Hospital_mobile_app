import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'package:health192_patient/core/config/env.dart';
import 'package:health192_patient/core/di/injection.dart';
import 'package:health192_patient/core/network/dio_client.dart';
import 'package:health192_patient/core/router/app_router.dart';

import 'package:health192_patient/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:health192_patient/features/auth/presentation/bloc/auth_event.dart';
import 'package:health192_patient/features/appointments/presentation/bloc/appointments_bloc.dart';
import 'package:health192_patient/features/doctors/presentation/bloc/doctors_bloc.dart';
import 'package:health192_patient/features/assistant/presentation/bloc/assistant_bloc.dart';
import 'package:health192_patient/features/packages/presentation/bloc/packages_bloc.dart';
import 'package:health192_patient/features/payments/presentation/bloc/payments_bloc.dart';
import 'package:health192_patient/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:health192_patient/features/records/presentation/bloc/records_bloc.dart';

import 'package:health192_patient/shared/theme/app_theme.dart';

import 'package:go_router/go_router.dart';

class Health192App extends StatefulWidget {
  const Health192App({super.key});

  @override
  State<Health192App> createState() => _Health192AppState();
}

class _Health192AppState extends State<Health192App> {
  late final AuthBloc _authBloc;
  late final GoRouter _router;
  late final ValueNotifier<bool> _splashCompleted;

  @override
  void initState() {
    super.initState();

    _authBloc = getIt<AuthBloc>();

    _splashCompleted = ValueNotifier<bool>(false);

    _router = createRouter(
      _authBloc,
      _splashCompleted,
    );

    _startAppFlow();
  }

  Future<void> _startAppFlow() async {
    await Future.delayed(const Duration(seconds: 5));

    if (!mounted) return;

    _splashCompleted.value = true;

    _authBloc.add(AuthCheckRequested());
  }

  @override
  void dispose() {
    _splashCompleted.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<DioClient>.value(
          value: getIt<DioClient>(),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider.value(
            value: _authBloc,
          ),
          BlocProvider(
            create: (_) => getIt<ProfileBloc>(),
          ),
          BlocProvider(
            create: (_) => getIt<DoctorsBloc>(),
          ),
          BlocProvider(
            create: (_) => getIt<AppointmentsBloc>(),
          ),
          BlocProvider(
            create: (_) => getIt<RecordsBloc>(),
          ),
          BlocProvider(
            create: (_) => getIt<PaymentsBloc>(),
          ),
          BlocProvider(
            create: (_) => getIt<PackagesBloc>(),
          ),
          BlocProvider(
            create: (_) => getIt<AssistantBloc>(),
          ),
        ],
        child: MaterialApp.router(
          title: Env.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeMode.light,
          routerConfig: _router,
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('en', ''),
            Locale('hi', ''),
            Locale('mr', ''),
          ],
        ),
      ),
    );
  }
}
