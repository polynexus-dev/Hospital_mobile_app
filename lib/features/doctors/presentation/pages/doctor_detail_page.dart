import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import 'package:health192_patient/features/appointments/presentation/bloc/appointments_bloc.dart';
import 'package:health192_patient/features/appointments/presentation/bloc/appointments_event.dart';
import 'package:health192_patient/features/appointments/presentation/bloc/appointments_state.dart';
import 'package:health192_patient/features/doctors/domain/entities/doctor_entity.dart';
import 'package:health192_patient/features/doctors/domain/entities/doctor_slot_entity.dart';
import 'package:health192_patient/features/doctors/presentation/bloc/doctors_bloc.dart';
import 'package:health192_patient/features/doctors/presentation/bloc/doctors_event.dart';
import 'package:health192_patient/features/doctors/presentation/bloc/doctors_state.dart';
import 'package:health192_patient/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:health192_patient/features/profile/presentation/bloc/profile_state.dart';
import 'package:health192_patient/shared/theme/app_colors.dart';
import 'package:health192_patient/shared/theme/app_radius.dart';
import 'package:health192_patient/shared/theme/app_text_styles.dart';
import 'package:health192_patient/shared/widgets/buttons/app_primary_button.dart';
import 'package:health192_patient/shared/widgets/feedback/app_snackbar.dart';
import 'package:health192_patient/shared/widgets/layout/safe_scaffold.dart';
import 'package:health192_patient/shared/widgets/navigation/app_app_bar.dart';

class DoctorDetailPage extends StatefulWidget {
  final DoctorEntity doctor;

  const DoctorDetailPage({
    super.key,
    required this.doctor,
  });

  @override
  State<DoctorDetailPage> createState() => _DoctorDetailPageState();
}

class _DoctorDetailPageState extends State<DoctorDetailPage> {
  DateTime _selectedDate = DateTime.now();
  DoctorSlotEntity? _selectedSlot;
  int? _selectedPatientId;

  final TextEditingController _reasonController =
  TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchSlots();
  }

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  void _fetchSlots() {
    final formatted = DateFormat('yyyy-MM-dd').format(_selectedDate);

    context.read<DoctorsBloc>().add(
      DoctorSlotsFetchRequested(
        doctorId: widget.doctor.id,
        date: formatted,
      ),
    );
  }

  void _onBookPressed() {
    if (_selectedSlot == null || !_selectedSlot!.isAvailable) {
      AppSnackBar.showError(
        context,
        'Please select an available time slot',
      );
      return;
    }

    final doctorIdInt = int.tryParse(widget.doctor.id) ?? 1;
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

  @override
  Widget build(BuildContext context) {
    final doc = widget.doctor;

    return SafeScaffold(
      appBar: AppAppBar(title: doc.name),
      body: BlocListener<AppointmentsBloc, AppointmentsState>(
        listener: (context, state) {
          if (state is AppointmentActionSuccess) {
            AppSnackBar.showSuccess(
              context,
              state.message,
            );
            Navigator.pop(context);
          } else if (state is AppointmentsFailureState) {
            AppSnackBar.showError(
              context,
              state.message,
            );
          }
        },
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Doctor profile
                    Center(
                      child: Hero(
                        tag: 'doctor-${doc.id}',
                        child: Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: AppColors.gradientStart,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.primary,
                              width: 2,
                            ),
                          ),
                          child: const Icon(
                            Icons.person_rounded,
                            size: 44,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    Center(
                      child: Text(
                        doc.name,
                        style: AppTextStyles.h1().copyWith(
                          fontSize: 20,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),

                    const SizedBox(height: 2),

                    Center(
                      child: Text(
                        '${doc.qualification} • ${doc.displayDepartment}',
                        style: AppTextStyles.bodySmall().copyWith(
                          fontSize: 11,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),

                    // Hospital
                    Center(
                      child: Container(
                        margin: const EdgeInsets.only(top: 7),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.gradientStart,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: AppColors.primary.withValues(
                              alpha: 0.3,
                            ),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.local_hospital_rounded,
                              size: 14,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                doc.hospitalName,
                                style: AppTextStyles.bodySmall(
                                  color: AppColors.primaryDark,
                                ).copyWith(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    // Experience / Rating / Fee
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildInfoTile(
                          'Experience',
                          doc.experienceYears,
                        ),
                        _buildInfoTile(
                          'Rating',
                          '${doc.rating} ★',
                        ),
                        _buildInfoTile(
                          'Fee',
                          '₹${doc.consultationFee}',
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Select Date
                    Text(
                      'Select Date',
                      style: AppTextStyles.h3().copyWith(
                        fontSize: 16,
                      ),
                    ),

                    const SizedBox(height: 6),

                    // Same date button design as the Book Appointment page
                    _buildDateHorizontalStrip(),

                    const SizedBox(height: 20),

                    // Available Time Slots
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          'Available Time Slots',
                          style: AppTextStyles.h3().copyWith(
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.successLight,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'Smart Availability',
                            style: AppTextStyles.labelTiny(
                              color: AppColors.success,
                            ).copyWith(
                              fontSize: 9,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    BlocBuilder<DoctorsBloc, DoctorsState>(
                      builder: (context, state) {
                        if (state is DoctorsLoaded &&
                            state.isSlotsLoading) {
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.all(20),
                              child: Column(
                                children: [
                                  SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  ),
                                  SizedBox(height: 10),
                                  Text(
                                    'Checking doctor slot availability...',
                                    style: TextStyle(
                                      fontSize: 12,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          );
                        }

                        List<DoctorSlotEntity> availableSlots = [];

                        if (state is DoctorsLoaded &&
                            state.slots.isNotEmpty) {
                          availableSlots = state.slots;
                        }

                        if (availableSlots.isEmpty) {
                          return Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius:
                              AppRadius.borderRadiusCardSmall,
                              border: Border.all(
                                color: AppColors.border,
                              ),
                            ),
                            child: Column(
                              children: [
                                const Icon(
                                  Icons.event_busy_rounded,
                                  size: 32,
                                  color: AppColors.textMuted,
                                ),
                                const SizedBox(height: 7),
                                Text(
                                  'No slots available for '
                                      '${DateFormat('EEE, dd MMM').format(_selectedDate)}',
                                  style: AppTextStyles.bodyMedium(
                                    color: AppColors.textPrimary,
                                  ).copyWith(
                                    fontSize: 12,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          );
                        }

                        return Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: availableSlots.map((slot) {
                            final isEnabled = slot.isAvailable;

                            final isSelected =
                                _selectedSlot?.id == slot.id ||
                                    (_selectedSlot != null &&
                                        _selectedSlot!.slotTime ==
                                            slot.slotTime);

                            final displayLabel = slot.displayTime;

                            if (!isEnabled) {
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.errorLight,
                                  borderRadius:
                                  BorderRadius.circular(18),
                                  border: Border.all(
                                    color: AppColors.error,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      displayLabel,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.error,
                                        fontWeight: FontWeight.w500,
                                        decoration:
                                        TextDecoration.lineThrough,
                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      'Booked',
                                      style: TextStyle(
                                        fontSize: 9,
                                        color: AppColors.error,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }

                            return ChoiceChip(
                              label: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 6,
                                    height: 6,
                                    margin: const EdgeInsets.only(
                                      right: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? Colors.white
                                          : AppColors.success,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  Text(
                                    displayLabel,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: isSelected
                                          ? Colors.white
                                          : AppColors.textPrimary,
                                      fontWeight: isSelected
                                          ? FontWeight.bold
                                          : FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                              selected: isSelected,
                              selectedColor: AppColors.primary,
                              visualDensity: const VisualDensity(
                                horizontal: -1,
                                vertical: -1,
                              ),
                              materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                              onSelected: (selected) {
                                if (selected) {
                                  setState(
                                        () => _selectedSlot = slot,
                                  );
                                }
                              },
                            );
                          }).toList(),
                        );
                      },
                    ),

                    const SizedBox(height: 20),

                    // Patient Details
                    Text(
                      'Patient Details',
                      style: AppTextStyles.h3().copyWith(
                        fontSize: 16,
                      ),
                    ),

                    const SizedBox(height: 8),

                    BlocBuilder<ProfileBloc, ProfileState>(
                      builder: (context, profileState) {
                        List<Map<String, dynamic>> patients = [
                          {
                            'id': null,
                            'name': 'Myself (Primary Profile)',
                          },
                        ];

                        if (profileState is ProfileLoaded) {
                          for (final m in profileState.familyMembers) {
                            final memberId = int.tryParse(m.id);

                            patients.add({
                              'id': memberId,
                              'name':
                              '${m.fullName} (${m.relationshipToGuardian ?? 'Family'})',
                            });
                          }
                        }

                        return DropdownButtonFormField<int?>(
                          value: _selectedPatientId,
                          decoration: InputDecoration(
                            border: OutlineInputBorder(
                              borderRadius:
                              AppRadius.borderRadiusCardSmall,
                            ),
                            contentPadding:
                            const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                          ),
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textPrimary,
                          ),
                          items: patients.map((p) {
                            return DropdownMenuItem<int?>(
                              value: p['id'] as int?,
                              child: Text(
                                p['name'] as String,
                                style: const TextStyle(
                                  fontSize: 12,
                                ),
                              ),
                            );
                          }).toList(),
                          onChanged: (val) {
                            setState(() {
                              _selectedPatientId = val;
                            });
                          },
                        );
                      },
                    ),

                    const SizedBox(height: 16),

                    // Reason for Consultation
                    Text(
                      'Reason for Consultation',
                      style: AppTextStyles.h3().copyWith(
                        fontSize: 16,
                      ),
                    ),

                    const SizedBox(height: 8),

                    TextField(
                      controller: _reasonController,
                      style: const TextStyle(
                        fontSize: 12,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Enter reason for consultation',
                        hintStyle: const TextStyle(
                          fontSize: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius:
                          AppRadius.borderRadiusCardSmall,
                        ),
                        contentPadding:
                        const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                      ),
                    ),

                    // Appointment Summary
                    if (_selectedSlot != null &&
                        _selectedSlot!.isAvailable) ...[
                      const SizedBox(height: 16),

                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.gradientStart.withValues(
                            alpha: 0.5,
                          ),
                          borderRadius:
                          AppRadius.borderRadiusCardSmall,
                          border: Border.all(
                            color: AppColors.primary.withValues(
                              alpha: 0.3,
                            ),
                            width: 1.5,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.check_circle_rounded,
                                  size: 17,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 7),
                                Text(
                                  'Appointment Summary',
                                  style: AppTextStyles.h3(
                                    color: AppColors.primaryDark,
                                  ).copyWith(
                                    fontSize: 15,
                                  ),
                                ),
                              ],
                            ),

                            const Divider(height: 16),

                            Row(
                              children: [
                                const Icon(
                                  Icons.local_hospital_rounded,
                                  size: 14,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 7),
                                Expanded(
                                  child: Text(
                                    doc.hospitalName,
                                    style: AppTextStyles.bodyMedium()
                                        .copyWith(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 7),

                            Row(
                              children: [
                                const Icon(
                                  Icons.calendar_month_rounded,
                                  size: 14,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 7),
                                Expanded(
                                  child: Text(
                                    DateFormat(
                                      'EEEE, dd MMMM yyyy',
                                    ).format(_selectedDate),
                                    style: AppTextStyles.bodyMedium()
                                        .copyWith(
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 7),

                            Row(
                              children: [
                                const Icon(
                                  Icons.access_time_rounded,
                                  size: 14,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 7),
                                Expanded(
                                  child: Text(
                                    _selectedSlot!.displayTime,
                                    style: AppTextStyles.bodyMedium()
                                        .copyWith(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primaryDark,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 7),

                            Row(
                              children: [
                                const Icon(
                                  Icons.payments_rounded,
                                  size: 14,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 7),
                                Text(
                                  'Consultation Fee: '
                                      '₹${doc.consultationFee}',
                                  style: AppTextStyles.bodyMedium()
                                      .copyWith(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // Booking button
            Padding(
              padding: const EdgeInsets.fromLTRB(
                16,
                8,
                16,
                16,
              ),
              child: BlocBuilder<
                  AppointmentsBloc,
                  AppointmentsState>(
                builder: (context, state) {
                  final isSlotChosen =
                      _selectedSlot != null &&
                          _selectedSlot!.isAvailable;

                  return AppPrimaryButton(
                    label: isSlotChosen
                        ? 'Confirm & Book Appointment'
                        : 'Select an Available Slot to Book',
                    isLoading:
                    state is AppointmentsLoading,
                    onPressed:
                    isSlotChosen ? _onBookPressed : null,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Date strip: identical design to BookingDateSlots (Book Appointment page).
  // Shows today + the next 6 days.
  Widget _buildDateHorizontalStrip() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final activeDates = List.generate(
      7,
          (index) => today.add(Duration(days: index)),
    );

    return SizedBox(
      height: 90,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: activeDates.length,
        itemBuilder: (context, index) {
          final date = activeDates[index];

          final isSelected = DateUtils.isSameDay(
            date,
            _selectedDate,
          );

          return Padding(
            padding: EdgeInsets.only(
              right: index == activeDates.length - 1 ? 0 : 6,
            ),
            child: SizedBox(
              width: 48,
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedDate = date;
                    _selectedSlot = null;
                  });

                  _fetchSlots();
                },
                child: Container(
                  height: 76,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary
                        : Colors.white,
                    borderRadius: AppRadius.borderRadiusCard,
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary
                          : Colors.grey.shade300,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        DateFormat('EEE').format(date),
                        style: TextStyle(
                          fontSize: 12,
                          color: isSelected
                              ? Colors.white
                              : Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        DateFormat('dd').format(date),
                        style: TextStyle(
                          fontSize: 16,
                          color: isSelected
                              ? Colors.white
                              : Colors.black87,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        DateFormat('MMM').format(date),
                        style: TextStyle(
                          fontSize: 12,
                          color: isSelected
                              ? Colors.white
                              : Colors.grey.shade600,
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

  Widget _buildInfoTile(
      String label,
      String value,
      ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 10,
      ),
      decoration: const BoxDecoration(
        color: AppColors.gradientStart,
        borderRadius: AppRadius.borderRadiusCardSmall,
      ),
      child: Column(
        children: [
          Text(
            label,
            style: AppTextStyles.bodySmall(
              color: AppColors.textSecondary,
            ).copyWith(
              fontSize: 10,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: AppTextStyles.h3(
              color: AppColors.primaryDark,
            ).copyWith(
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}