import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:intl/intl.dart';

import 'package:health192_patient/features/appointments/domain/entities/appointment_entity.dart';
import 'package:health192_patient/features/appointments/presentation/bloc/appointments_bloc.dart';
import 'package:health192_patient/features/appointments/presentation/bloc/appointments_event.dart';
import 'package:health192_patient/features/appointments/presentation/bloc/appointments_state.dart';
import 'package:health192_patient/features/appointments/presentation/pages/appointment_detail_page.dart';
import 'package:health192_patient/features/appointments/presentation/pages/booking_review_summary_page.dart';
import 'package:health192_patient/features/appointments/presentation/widgets/appointment_list_card.dart';
import 'package:health192_patient/features/appointments/presentation/widgets/booking_date_slots.dart';
import 'package:health192_patient/features/appointments/presentation/widgets/booking_flow_section.dart';
import 'package:health192_patient/features/appointments/presentation/widgets/reschedule_appointment_sheet.dart';
import 'package:health192_patient/features/doctors/domain/entities/doctor_entity.dart';
import 'package:health192_patient/features/doctors/domain/entities/doctor_slot_entity.dart';
import 'package:health192_patient/features/doctors/domain/entities/hospital_entity.dart';
import 'package:health192_patient/features/doctors/presentation/bloc/doctors_bloc.dart';
import 'package:health192_patient/features/doctors/presentation/bloc/doctors_event.dart';
import 'package:health192_patient/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:health192_patient/features/profile/presentation/bloc/profile_state.dart';
import 'package:health192_patient/shared/theme/app_colors.dart';
import 'package:health192_patient/shared/theme/app_radius.dart';
import 'package:health192_patient/shared/theme/app_text_styles.dart';
import 'package:health192_patient/shared/widgets/buttons/app_primary_button.dart';
import 'package:health192_patient/shared/widgets/feedback/app_snackbar.dart';
import 'package:health192_patient/shared/widgets/layout/safe_scaffold.dart';
import 'package:health192_patient/shared/widgets/navigation/app_app_bar.dart';

class AppointmentsPage extends StatefulWidget {
  const AppointmentsPage({super.key});

  @override
  State<AppointmentsPage> createState() => _AppointmentsPageState();
}

class _AppointmentsPageState extends State<AppointmentsPage>
    with SingleTickerProviderStateMixin {
  int _mainTab = 0;
  bool _tabActive = false;
  bool _showModeSelection = false;

  late final TabController _myAppointmentsTabController;
  final List<String> _statuses = ['upcoming', 'completed', 'cancelled'];
  int _selectedStatusIndex = 0;

  HospitalEntity? _selectedHospital;
  DoctorEntity? _selectedDoctor;
  DateTime _selectedDate = DateTime.now();
  DoctorSlotEntity? _selectedSlot;
  int? _selectedPatientId;
  String _selectedPatientName = 'Myself (Primary Profile)';
  final TextEditingController _reasonController = TextEditingController();

  Future<void> _pickCustomDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2026, 9, 1),
      lastDate: DateTime(2027, 12, 31),
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _selectedSlot = null;
      });
      _fetchSlotsForSelectedDoctor();
    }
  }

  @override
  void initState() {
    super.initState();

    _myAppointmentsTabController = TabController(
      length: _statuses.length,
      vsync: this,
    );

    _myAppointmentsTabController.addListener(() {
      if (_myAppointmentsTabController.indexIsChanging) return;

      if (_selectedStatusIndex != _myAppointmentsTabController.index) {
        setState(() {
          _selectedStatusIndex = _myAppointmentsTabController.index;
        });
        _fetchAppointments(_statuses[_selectedStatusIndex]);
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DoctorsBloc>().add(const DoctorsFetchRequested());

      setState(() {
        _selectedHospital = const HospitalEntity(
          id: '973bb98e-263c-4893-9337-d80e2f9b77db',
          name: 'Polynexus Demo Hospital',
          address: 'Central Health Campus',
          city: 'Pune',
          phone: '+91 98220 00000',
          rating: 4.9,
        );
      });
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final active = TickerMode.of(context);
    if (active && !_tabActive) {
      _fetchAppointments(_statuses[_selectedStatusIndex]);
    }
    _tabActive = active;
  }

  @override
  void dispose() {
    _myAppointmentsTabController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  DateTime? _appointmentDay(AppointmentEntity a) {
    try {
      return DateFormat('EEEE, d MMM yyyy').parseLoose(a.displayDateOnly);
    } catch (_) {
      return null;
    }
  }

  DateTime _appointmentDateTime(AppointmentEntity a) {
    try {
      final day = DateFormat('EEEE, d MMM yyyy').parseLoose(a.displayDateOnly);
      final time = DateFormat('h:mm a').parse(a.displayTime);
      return DateTime(day.year, day.month, day.day, time.hour, time.minute);
    } catch (_) {
      return DateTime(9999);
    }
  }

  void _fetchAppointments(String status) {
    context.read<AppointmentsBloc>().add(
      AppointmentsFetchRequested(status: status),
    );
  }

  Widget _buildStatusTabs() {
    const labels = ['Upcoming', 'Completed', 'Cancelled'];

    return Container(
      height: 46,
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: List.generate(labels.length, (i) {
          final selected = i == _selectedStatusIndex;

          return Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _myAppointmentsTabController.index = i,
              child: Column(
                children: [
                  Expanded(
                    child: Center(
                      child: Text(
                        labels[i],
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight:
                          selected ? FontWeight.w500 : FontWeight.w400,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ),
                  FractionallySizedBox(
                    widthFactor: 0.55,
                    child: Container(
                      height: 2,
                      color:
                      selected ? AppColors.primary : Colors.transparent,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  void _onHospitalSelected(HospitalEntity hospital) {
    setState(() => _selectedHospital = hospital);
  }

  void _onHospitalChanged() {
    setState(() => _selectedHospital = null);
  }

  void _onDoctorSelected(DoctorEntity doctor) {
    setState(() {
      _selectedDoctor = doctor;
      _selectedSlot = null;
      _showModeSelection = false;
    });
    _fetchSlotsForSelectedDoctor();
  }

  void _onDoctorChanged() {
    setState(() {
      _showModeSelection = false;
      _selectedDoctor = null;
      _selectedSlot = null;
    });
  }

  // Handles both the app-bar Back arrow and Android system Back.
  // Each press moves back by exactly one booking step.
  void _handleBookingBack() {
    if (_mainTab != 1) return;

    if (_showModeSelection) {
      setState(() => _showModeSelection = false);
    } else if (_selectedDoctor != null) {
      _onDoctorChanged();
    } else {
      setState(() => _mainTab = 0);
    }
  }

  void _fetchSlotsForSelectedDoctor() {
    if (_selectedDoctor == null) return;

    final formattedDate = DateFormat('yyyy-MM-dd').format(_selectedDate);
    context.read<DoctorsBloc>().add(
      DoctorSlotsFetchRequested(
        doctorId: _selectedDoctor!.id,
        date: formattedDate,
      ),
    );
  }

  void _onDateSelected(DateTime date) {
    setState(() {
      _selectedDate = date;
      _selectedSlot = null;
    });
    _fetchSlotsForSelectedDoctor();
  }

  void _onSlotSelected(DoctorSlotEntity? slot) {
    setState(() {
      _selectedSlot = slot;
    });
  }

  void _onBookingSubmitted() {
    if (_selectedDoctor == null) {
      AppSnackBar.showError(context, 'Please select a doctor first.');
      return;
    }

    if (_selectedSlot == null || !_selectedSlot!.isAvailable) {
      AppSnackBar.showError(
        context,
        'Please select an enabled, available time slot.',
      );
      return;
    }

    final doctorIdInt = int.tryParse(_selectedDoctor!.id) ?? 1;
    final slotIdInt = int.tryParse(_selectedSlot!.id ?? '');

    context.read<AppointmentsBloc>().add(
      BookAppointmentRequested(
        doctorId: doctorIdInt,
        slotTime: _selectedSlot!.slotTime,
        slotId: slotIdInt,
        patientId: _selectedPatientId,
        date: DateFormat('yyyy-MM-dd').format(_selectedDate),
        reason: _reasonController.text.trim().isNotEmpty
            ? _reasonController.text.trim()
            : 'Routine checkup for seasonal flu',
      ),
    );
  }

  void _openBookingReviewSummary(String selectedMode) {
    if (_selectedDoctor == null) {
      AppSnackBar.showError(context, 'Please select a doctor first.');
      return;
    }

    if (_selectedSlot == null || !_selectedSlot!.isAvailable) {
      AppSnackBar.showError(
        context,
        'Please select an enabled, available time slot.',
      );
      return;
    }

    final hospitalName = _selectedHospital?.name ??
        _selectedDoctor!.hospitalName;
    final hospitalLocation = [
      _selectedHospital?.address ?? '',
      _selectedHospital?.city ?? '',
    ].where((value) => value.trim().isNotEmpty).join(', ');

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BookingReviewSummaryPage(
          doctor: _selectedDoctor!,
          hospitalName: hospitalName,
          hospitalLocation: hospitalLocation,
          selectedDate: _selectedDate,
          selectedSlot: _selectedSlot!,
          selectedMode: selectedMode,
          bookingFor: _selectedPatientName == 'Myself (Primary Profile)'
              ? 'Self'
              : _selectedPatientName,
          onPayNow: _onBookingSubmitted,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<Object?>(
      canPop: _mainTab == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _handleBookingBack();
      },
      child: BlocListener<AppointmentsBloc, AppointmentsState>(
        listener: (context, state) {
          if (state is AppointmentCheckinSuccess) {
            AppSnackBar.showSuccess(context, state.message);

            setState(() {
              _mainTab = 0;
              _selectedStatusIndex = 1;
              _myAppointmentsTabController.index = 1;
              _selectedSlot = null;
            });

            _fetchAppointments('completed');
          } else if (state is AppointmentActionSuccess) {
            AppSnackBar.showSuccess(context, state.message);

            setState(() {
              _mainTab = 0;
              _selectedStatusIndex = 0;
              _myAppointmentsTabController.index = 0;
              _selectedSlot = null;
            });

            _fetchAppointments('upcoming');
          } else if (state is AppointmentsFailureState) {
            AppSnackBar.showError(context, state.message);
          }
        },
        child: SafeScaffold(
          appBar: AppAppBar(
            title: _mainTab == 0
                ? 'Appointments'
                : 'Book Appointment',
            titleFontSize: _mainTab == 0
                ? (AppTextStyles.h3().fontSize ?? 20) - 1
                : null,
            showBack: _mainTab == 1,
            onBackPressed: _handleBookingBack,
            backIconColor: AppColors.primary,
            backIconSize: 26,
            actions: const [],
          ),
          body: Column(
            children: [
              if (_mainTab == 0)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
                  child: Column(
                    children: [
                      FractionallySizedBox(
                        widthFactor: 0.88,
                        child: SizedBox(
                          height: 39,
                          child: OutlinedButton.icon(
                            onPressed: () => setState(() {
                              _mainTab = 1;
                              _showModeSelection = false;
                            }),
                            icon: const Icon(
                              Icons.add_circle_outline,
                              size: 17,
                              color: Colors.white,
                            ),
                            label: const Text(
                              'Book Appointment',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                              backgroundColor: AppColors.primary,
                              side: const BorderSide(color: AppColors.primary),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      FractionallySizedBox(
                        widthFactor: 0.88,
                        child: SizedBox(
                          height: 46,
                          child: Center(
                            child: Transform.translate(
                              offset: const Offset(0, 4),
                              child: const Text(
                                'My Appointments',
                                style: TextStyle(
                                  color: Colors.black87,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: _mainTab == 0
                    ? _buildMyAppointmentsView()
                    : _buildBookAppointmentFlow(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMyAppointmentsView() {
    return Column(
      children: [
        _buildStatusTabs(),
        Expanded(
          child: BlocBuilder<AppointmentsBloc, AppointmentsState>(
            builder: (context, state) {
              final currentStatus = _statuses[_selectedStatusIndex];

              if (state is AppointmentsLoading ||
                  (state is AppointmentsFetchLoading &&
                      state.status == currentStatus)) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              if (state is AppointmentsFetchFailureState &&
                  state.status == currentStatus) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 48,
                          color: AppColors.error,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          state.message,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 7),
                        ElevatedButton(
                          onPressed: () => _fetchAppointments(currentStatus),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              if (state is AppointmentsFailureState) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 48,
                          color: AppColors.error,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          state.message,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => _fetchAppointments(currentStatus),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              if (state is AppointmentsLoaded) {
                if (state.activeStatus != currentStatus) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                final today = DateUtils.dateOnly(DateTime.now());

                final items = currentStatus == 'upcoming'
                    ? state.appointments.where((a) {
                  final day = _appointmentDay(a);
                  return day == null || !day.isBefore(today);
                }).toList()
                    : currentStatus == 'cancelled'
                    ? state.appointments.where((a) {
                  final day = _appointmentDay(a);
                  return day != null && !day.isBefore(today);
                }).toList()
                    : currentStatus == 'completed'
                    ? (state.appointments.where((a) {
                  // Keep normal completed appointments, but show checked-in
                  // appointments only when their appointment date is today
                  // or in the future.
                  if (a.status.toLowerCase() != 'checked_in') {
                    return true;
                  }
                  final day = _appointmentDay(a);
                  return day != null && !day.isBefore(today);
                }).toList()
                // Checked-in first, sorted by date and then by time.
                  ..sort((a, b) {
                    final aIn = a.status.toLowerCase() == 'checked_in';
                    final bIn = b.status.toLowerCase() == 'checked_in';
                    if (aIn != bIn) return aIn ? -1 : 1;
                    if (!aIn) return 0;
                    return _appointmentDateTime(a)
                        .compareTo(_appointmentDateTime(b));
                  }))
                    : state.appointments;

                if (items.isEmpty) {
                  return _buildEmptyState(currentStatus);
                }

                return RefreshIndicator(
                  key: ValueKey('list_$currentStatus'),
                  onRefresh: () async => _fetchAppointments(currentStatus),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final appointment = items[index];

                      return AppointmentListCard(
                        appointment: appointment,
                        onDetails: () => _openAppointmentDetails(appointment),
                        onReschedule: () => showRescheduleAppointmentSheet(
                          context,
                          appointment,
                        ),
                      );
                    },
                  ),
                );
              }

              return const Center(
                child: CircularProgressIndicator(),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(String currentStatus) {
    return RefreshIndicator(
      key: ValueKey('empty_$currentStatus'),
      onRefresh: () async => _fetchAppointments(currentStatus),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: SizedBox(
              width: double.infinity,
              height: constraints.maxHeight,
              child: Align(
                alignment: Alignment.center,
                child: SizedBox(
                  width: double.infinity,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        _emptyMessage(currentStatus),
                        textAlign: TextAlign.center,
                        style: AppTextStyles.h3().copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Book a consultation with our specialists.',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodySmall(
                          color: AppColors.textSecondary,
                        ).copyWith(fontSize: 11),
                      ),
                      const SizedBox(height: 5),
                      Center(
                        child: TextButton(
                          onPressed: () => _fetchAppointments(currentStatus),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 2,
                              vertical: 4,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.refresh_rounded,
                                size: 14,
                                color: AppColors.primary,
                              ),
                              SizedBox(width: 4),
                              Text(
                                'Refresh Bookings',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _openAppointmentDetails(AppointmentEntity appointment) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AppointmentDetailPage(
          appointment: appointment,
        ),
      ),
    );
  }

  Widget _buildBookAppointmentFlow() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: BlocBuilder<AppointmentsBloc, AppointmentsState>(
        builder: (context, appointmentState) {
          return BookingFlowSection(
            selectedHospital: _selectedHospital,
            selectedDoctor: _selectedDoctor,
            onHospitalSelected: _onHospitalSelected,
            onHospitalChanged: _onHospitalChanged,
            onDoctorSelected: _onDoctorSelected,
            onDoctorChanged: _onDoctorChanged,
            selectedDate: _selectedDate,
            selectedSlot: _selectedSlot,
            showModeSelection: _showModeSelection,
            onModeSelectionRequested: () {
              setState(() {
                _showModeSelection = true;
              });
            },
            onModeConfirmed: _openBookingReviewSummary,
            onPickCustomDate: _pickCustomDate,
            onDateSelected: _onDateSelected,
            onSlotSelected: _onSlotSelected,
            onTakeAppointment: _onBookingSubmitted,
            isBooking: appointmentState is AppointmentsLoading,
          );
        },
      ),
    );
  }

  Widget _buildPatientSelector() {
    return BlocBuilder<ProfileBloc, ProfileState>(
      builder: (context, profileState) {
        final patients = <Map<String, dynamic>>[
          {
            'id': null,
            'name': 'Myself (Primary Profile)',
          },
        ];

        if (profileState is ProfileLoaded) {
          for (final member in profileState.familyMembers) {
            final memberId = int.tryParse(member.id);

            patients.add({
              'id': memberId,
              'name':
              '${member.fullName} (${member.relationshipToGuardian ?? 'Family'})',
            });
          }
        }

        return DropdownButtonFormField<int?>(
          value: _selectedPatientId,
          decoration: const InputDecoration(
            border: OutlineInputBorder(
              borderRadius: AppRadius.borderRadiusCardSmall,
            ),
            contentPadding: EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
          ),
          items: patients.map((patient) {
            return DropdownMenuItem<int?>(
              value: patient['id'] as int?,
              child: Text(
                patient['name'] as String,
                style: const TextStyle(
                  fontSize: 16,
                  height: 1.2,
                ),
              ),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              _selectedPatientId = value;
              _selectedPatientName = patients.firstWhere(
                    (patient) => patient['id'] == value,
              )['name'] as String;
            });
          },
        );
      },
    );
  }

  Widget _buildReasonSection() {
    return TextField(
      controller: _reasonController,
      maxLines: 3,
      decoration: const InputDecoration(
        hintText: 'Enter reason for consultation',
        border: OutlineInputBorder(
          borderRadius: AppRadius.borderRadiusCardSmall,
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
      ),
    );
  }

  Widget _buildBookingSummaryAndButton() {
    final hasDoctor = _selectedDoctor != null;
    final hasEnabledSlot =
        _selectedSlot != null && _selectedSlot!.isAvailable;

    return BlocBuilder<AppointmentsBloc, AppointmentsState>(
      builder: (context, state) {
        return Column(
          children: [
            if (hasDoctor && hasEnabledSlot)
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.gradientStart,
                  borderRadius: AppRadius.borderRadiusCardSmall,
                  border: Border.all(color: AppColors.primary),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Appointment Summary',
                      style: AppTextStyles.h3(),
                    ),
                    const Divider(height: 16),
                    _buildSummaryRow(
                      'Hospital',
                      _selectedHospital?.name ??
                          _selectedDoctor?.hospitalName ??
                          'Polynexus Demo Hospital',
                    ),
                    _buildSummaryRow(
                        'Doctor',
                        '${_selectedDoctor!.name} (${_selectedDoctor!.displayDepartment})'
                    ),
                    _buildSummaryRow(
                      'Appointment Date',
                      DateFormat('EEE, dd MMM yyyy').format(_selectedDate),
                    ),
                    _buildSummaryRow(
                      'Time Slot',
                      _selectedSlot!.displayTime,
                    ),
                    _buildSummaryRow(
                      'Patient',
                      _selectedPatientName,
                    ),
                    _buildSummaryRow(
                      'Consultation Fee',
                      '₹${_selectedDoctor!.consultationFee}',
                      isHighlight: true,
                    ),
                  ],
                ),
              ),
            AppPrimaryButton(
              label: !hasDoctor
                  ? 'Select a Doctor to Continue'
                  : !hasEnabledSlot
                  ? 'Select an Available Slot to Book'
                  : 'Confirm & Book Appointment',
              isLoading: state is AppointmentsLoading,
              onPressed: hasDoctor && hasEnabledSlot
                  ? _onBookingSubmitted
                  : null,
            ),
          ],
        );
      },
    );
  }

  Widget _buildSummaryRow(
      String label,
      String value, {
        bool isHighlight = false,
      }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: AppTextStyles.bodySmall(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: isHighlight
                  ? AppTextStyles.h3(
                color: AppColors.primaryDark,
              )
                  : AppTextStyles.bodyMedium(
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _emptyMessage(String status) {
    switch (status) {
      case 'upcoming':
        return 'No upcoming appointments';
      case 'completed':
        return 'No completed appointments';
      case 'cancelled':
        return 'No cancelled appointments';
      default:
        return 'No appointments';
    }
  }
}