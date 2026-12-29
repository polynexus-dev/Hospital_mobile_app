import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:health192_patient/features/appointments/presentation/pages/appointments_page.dart';
import 'package:health192_patient/features/home/presentation/pages/home_page.dart';
import 'package:health192_patient/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:health192_patient/features/profile/presentation/bloc/profile_event.dart';
import 'package:health192_patient/features/profile/presentation/pages/profile_page.dart';
import 'package:health192_patient/features/records/presentation/pages/records_page.dart';
import 'package:health192_patient/shared/widgets/layout/safe_scaffold.dart';
import 'package:health192_patient/shared/widgets/navigation/app_bottom_nav.dart';


class MainShellPage extends StatefulWidget {
  const MainShellPage({super.key});

  @override
  State<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends State<MainShellPage> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    context.read<ProfileBloc>().add(ProfileFetchRequested());
  }

  void _onTabChanged(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(onNavigateTab: _onTabChanged),
      const AppointmentsPage(),
      const RecordsPage(),
      const ProfilePage(),
    ];

    return PopScope(
      canPop: _currentIndex == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (_currentIndex != 0) {
          setState(() => _currentIndex = 0);
        }
      },
      child: SafeScaffold(
        body: IndexedStack(
          index: _currentIndex,
          children: [
            for (int i = 0; i < pages.length; i++)
              TickerMode(
                enabled: _currentIndex == i,
                child: pages[i],
              ),
          ],
        ),
        bottomNavigationBar: AppBottomNav(
          currentIndex: _currentIndex,
          onTap: _onTabChanged,
        ),
      ),
    );
  }
}
