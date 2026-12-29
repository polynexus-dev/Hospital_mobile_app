import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:intl/intl.dart';
import 'package:health192_patient/core/router/route_names.dart';
import 'package:health192_patient/features/doctors/domain/entities/doctor_slot_entity.dart';
import 'package:health192_patient/features/doctors/presentation/bloc/doctors_bloc.dart';
import 'package:health192_patient/features/doctors/presentation/bloc/doctors_event.dart';
import 'package:health192_patient/features/doctors/presentation/bloc/doctors_state.dart';
import 'package:health192_patient/features/appointments/domain/entities/appointment_entity.dart';
import 'package:health192_patient/features/appointments/presentation/bloc/appointments_bloc.dart';
import 'package:health192_patient/features/appointments/presentation/bloc/appointments_event.dart';
import 'package:health192_patient/features/appointments/presentation/bloc/appointments_state.dart';

import 'package:health192_patient/shared/theme/app_colors.dart';
import 'package:health192_patient/shared/theme/app_spacing.dart';
import 'package:health192_patient/shared/theme/app_text_styles.dart';

import 'package:health192_patient/shared/widgets/buttons/app_primary_button.dart';
import 'package:health192_patient/shared/widgets/buttons/app_secondary_button.dart';
import 'package:health192_patient/shared/widgets/cards/app_card.dart';
import 'package:health192_patient/shared/widgets/feedback/app_dialog.dart';
import 'package:health192_patient/shared/widgets/feedback/app_snackbar.dart';
import 'package:health192_patient/shared/widgets/layout/safe_scaffold.dart';
import 'package:health192_patient/shared/widgets/navigation/app_app_bar.dart';
import 'package:health192_patient/shared/widgets/status/status_chip.dart';

class AppointmentDetailPage extends StatefulWidget {
  final AppointmentEntity appointment;

  const AppointmentDetailPage({
    super.key,
    required this.appointment,
  });

  @override
  State<AppointmentDetailPage> createState() =>
      _AppointmentDetailPageState();
}

class _AppointmentDetailPageState extends State<AppointmentDetailPage> {
  late AppointmentEntity _appointment;

  @override
  void initState() {
    super.initState();

    _appointment = widget.appointment;

    // Fetch the latest appointment details from the backend
    // so the detail screen does not rely only on list data.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppointmentsBloc>().add(
        AppointmentDetailsFetchRequested(_appointment.id),
      );
    });
  }

  AppStatusType _getStatusType(String status) {
    if (_appointment.isRescheduled) {
      return AppStatusType.warning;
    }
    switch (status.toLowerCase()) {
      case 'approved':
      case 'confirmed':
      case 'completed':
        return AppStatusType.success;

      case 'in_consult':
      case 'rescheduled':
      case 'pending':
        return AppStatusType.warning;

      case 'cancelled':
      case 'canceled':
        return AppStatusType.error;

      case 'upcoming':
      case 'booked':
      case 'scheduled':
      default:
        return AppStatusType.info;
    }
  }

  bool get _isActiveAppointment {
    final status = _appointment.status.toLowerCase();

    return status == 'upcoming' ||
        status == 'booked' ||
        status == 'scheduled' ||
        status == 'confirmed' ||
        status == 'approved' ||
        status == 'rescheduled' ||
        _appointment.isRescheduled;
  }

  @override
  Widget build(BuildContext context) {
    final isActive = _isActiveAppointment;
    final isCheckedIn = _appointment.isCheckedIn;
    final isTeleconsult = _appointment.isTeleconsult;

    return SafeScaffold(
      appBar: const AppAppBar(
        title: 'Appointment Details',
      ),
      body: BlocConsumer<AppointmentsBloc, AppointmentsState>(
        listener: (context, state) {
          // Update the appointment with the latest backend response.
          if (state is AppointmentDetailsLoaded) {
            setState(() {
              _appointment = state.appointment;
            });
          }

          if (state is AppointmentActionSuccess) {
            AppSnackBar.showSuccess(
              context,
              state.message,
            );

            context.pop();
          }

          if (state is AppointmentsFailureState) {
            AppSnackBar.showError(
              context,
              state.message,
            );
          }
        },
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(10, 40, 10, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_appointment.isRescheduled) ...[
                  Container(
                    margin: const EdgeInsets.only(bottom: AppSpacing.md),
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.amber.shade400, width: 1.5),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Appointment Rescheduled',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Updated Schedule: ${_appointment.displayDay}, ${_appointment.displayDateOnly} at ${_appointment.displayTime}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                ),
                              ),
                              if (_appointment.originalDisplayDate.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  'Original: ${_appointment.originalDisplayDate} at ${_appointment.originalDisplayTime}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade700,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 14),
                AppCard(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
                  borderSide: const BorderSide(
                    color: Colors.black,
                    width: 1,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const CircleAvatar(
                            radius: 16,
                            backgroundColor: AppColors.gradientStart,
                            child: Icon(
                              Icons.person,
                              size: 18,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _appointment.doctorName,
                                  style: AppTextStyles.h3().copyWith(fontSize: 14),
                                ),
                                Transform.translate(
                                  offset: const Offset(0, -2),
                                  child: Text(
                                    _appointment.departmentName.isNotEmpty
                                        ? _appointment.departmentName
                                        : 'Doctor ID: ${_appointment.doctorId}',
                                    style: AppTextStyles.bodySmall(
                                      color: AppColors.textSecondary,
                                    ).copyWith(fontSize: 11),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Transform.scale(
                            scale: 0.9,
                            alignment: Alignment.centerRight,
                            child: StatusChip(
                              label: _appointment.displayStatus.toUpperCase(),
                              type: _getStatusType(_appointment.status),
                            ),
                          ),
                        ],
                      ),

                      const Divider(
                        height: 12,
                        color: Colors.black,
                        thickness: 1,
                      ),

                      _buildDetailRow(
                        'Hospital',
                        _appointment.hospitalName.isNotEmpty
                            ? _appointment.hospitalName
                            : 'Polynexus Demo Hospital',
                      ),
                      _buildDetailRow(
                        'Booking Date',
                        _formatDateValue(_appointment.bookingDate),
                      ),
                      _buildDetailRow(
                        'Appointment Date',
                        '${_appointment.displayDay}, ${_appointment.displayDateOnly}',
                      ),
                      _buildDetailRow(
                        'Appointment Time',
                        _appointment.displayTime,
                      ),
                      _buildDetailRow(
                        'Appointment End Time',
                        _formatTimeValue(_appointment.appointmentEndTime),
                      ),
                      if (_isCancelledAppointment)
                        _buildDetailRow(
                          'Cancelled at',
                          _formatDateTimeValue(_appointment.cancelledAt),
                        )
                      else if (_isCompletedAppointment)
                        _buildDetailRow(
                          'Completed at',
                          _formatDateTimeValue(_appointment.completedAt),
                        )
                      else
                        _buildDetailRow(
                          'Check in at',
                          _formatDateTimeValue(_appointment.checkedInAt,
                              emptyText: 'Not checked in'),
                        ),
                      _buildDetailRow(
                        'Reason',
                        _appointment.reason?.trim().isNotEmpty == true
                            ? _appointment.reason!.trim()
                            : '-',
                      ),
                      _buildDetailRow(
                        'Status',
                        _appointment.displayStatus,
                      ),
                      _buildDetailRow(
                        'Source',
                        _appointment.source?.trim().isNotEmpty == true
                            ? _appointment.source!.trim()
                            : '-',
                      ),
                      _buildDetailRow(
                        'Type',
                        isTeleconsult
                            ? 'Online Teleconsultation'
                            : 'In-Person OPD Visit',
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                if (isActive) ...[
                  // Check-in is available only for an active
                  // in-person appointment that is not checked in.
                  if (!isCheckedIn && !isTeleconsult) ...[
                    MediaQuery(
                      data: MediaQuery.of(context).copyWith(
                        textScaler: const TextScaler.linear(0.72),
                      ),
                      child: AppPrimaryButton(
                        label: 'Self Check-in',
                        height: 32,
                        onPressed: () {
                          context.read<AppointmentsBloc>().add(
                            AppointmentCheckinRequested(
                              _appointment.id,
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(
                      height: AppSpacing.sm,
                    ),
                  ],

                  if (isTeleconsult) ...[
                    AppPrimaryButton(
                      label: 'Join Video Consultation',
                      onPressed: () {
                        context.push(RouteNames.teleconsultRoom);
                      },
                    ),
                    const SizedBox(
                      height: AppSpacing.sm,
                    ),
                  ],

                  Row(
                    children: [
                      Expanded(
                        child: MediaQuery(
                          data: MediaQuery.of(context).copyWith(
                            textScaler: const TextScaler.linear(0.72),
                          ),
                          child: SizedBox(
                            height: 32,
                            child: AppSecondaryButton(
                              label: 'Reschedule',
                              borderColor: AppColors.primary,
                              onPressed: () {
                                _showRescheduleDialog(context);
                              },
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(
                        width: AppSpacing.md,
                      ),
                      Expanded(
                        child: MediaQuery(
                          data: MediaQuery.of(context).copyWith(
                            textScaler: const TextScaler.linear(0.72),
                          ),
                          child: SizedBox(
                            height: 32,
                            child: AppSecondaryButton(
                              label: 'Cancel',
                              borderColor: AppColors.error,
                              textColor: AppColors.error,
                              onPressed: () {
                                _showCancelDialog(context);
                              },
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  bool get _isCompletedAppointment {
    final status = _appointment.status.toLowerCase().trim();
    return {'completed', 'attended', 'done', 'checked_in'}.contains(status);
  }

  bool get _isCancelledAppointment {
    final status = _appointment.status.toLowerCase().trim();
    return {'cancelled', 'canceled', 'rejected'}.contains(status);
  }

  String _formatDateValue(String? value) {
    if (value == null || value.trim().isEmpty) return '-';
    try {
      return DateFormat('dd MMM yyyy').format(DateTime.parse(value).toLocal());
    } catch (_) {
      return value;
    }
  }

  String _formatTimeValue(String? value) {
    if (value == null || value.trim().isEmpty) return '-';
    try {
      final time = DateFormat('HH:mm:ss').parse(value);
      return DateFormat('h:mm a').format(time);
    } catch (_) {
      try {
        return DateFormat('h:mm a').format(DateTime.parse(value).toLocal());
      } catch (_) {
        return value;
      }
    }
  }

  String _formatDateTimeValue(String? value, {String emptyText = '-'}) {
    if (value == null || value.trim().isEmpty) return emptyText;
    try {
      return DateFormat('dd MMM yyyy, h:mm a')
          .format(DateTime.parse(value).toLocal());
    } catch (_) {
      return value;
    }
  }

  Widget _buildDetailRow(
      String label,
      String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 165,
            child: Text(
              '$label : -',
              style: const TextStyle(
                color: Colors.black,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.black87,
                fontSize: 12.5,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showCancelDialog(BuildContext context) {
    AppDialog.show(
      context,
      title: 'Cancel Appointment',
      message:
      'Are you sure you want to cancel this appointment with ${_appointment.doctorName}?',
      confirmText: 'Cancel',
      isDestructive: true,
      compact: true,
      onConfirm: () {
        context.read<AppointmentsBloc>().add(
          AppointmentCancelRequested(
            _appointment.id,
          ),
        );
      },
    );
  }

  void _showRescheduleDialog(BuildContext context) {
    final today = DateTime.now();
    DateTime reschedDate = DateTime(today.year, today.month, today.day);
    DoctorSlotEntity? chosenSlot;

    // Fetch slots
    final docId = _appointment.doctorId.isNotEmpty ? _appointment.doctorId : '1';
    context.read<DoctorsBloc>().add(
      DoctorSlotsFetchRequested(
        doctorId: docId,
        date: DateFormat('yyyy-MM-dd').format(reschedDate),
      ),
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (bContext) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          return Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 14,
              bottom: MediaQuery.of(bContext).viewInsets.bottom + 14,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Reschedule Appointment', style: AppTextStyles.h3().copyWith(fontSize: 16)),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(bContext),
                    ),
                  ],
                ),
                SizedBox(
                  width: double.infinity,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'With ${_appointment.doctorName} • Current: ${_appointment.displayTime} on ${_appointment.displayDateOnly}',
                      maxLines: 1,
                      softWrap: false,
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Select Date', style: AppTextStyles.title().copyWith(fontSize: 15)),
                    TextButton.icon(
                      icon: const Icon(Icons.calendar_month, size: 16, color: AppColors.primary),
                      label: const Text('Calendar', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 12)),
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: reschedDate,
                          firstDate: DateTime(today.year, today.month, today.day),
                          lastDate: DateTime(2027, 12, 31),
                          builder: (pickerContext, child) {
                            return MediaQuery(
                              data: MediaQuery.of(pickerContext).copyWith(
                                textScaler: const TextScaler.linear(0.90),
                              ),
                              child: Center(
                                child: Transform.scale(
                                  scale: 0.90,
                                  child: child,
                                ),
                              ),
                            );
                          },
                        );
                        if (picked != null && context.mounted) {
                          setSheetState(() {
                            reschedDate = picked;
                            chosenSlot = null;
                          });
                          context.read<DoctorsBloc>().add(
                            DoctorSlotsFetchRequested(
                              doctorId: docId,
                              date: DateFormat('yyyy-MM-dd').format(picked),
                            ),
                          );
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                SizedBox(
                  height: 62,
                  child: Builder(
                    builder: (bCtx) {
                      final List<DateTime> rDates = List.generate(
                        7,
                            (index) => DateTime(today.year, today.month, today.day + index),
                      );
                      return ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        itemCount: rDates.length,
                        itemBuilder: (context, idx) {
                          final d = rDates[idx];
                          final isSel = DateUtils.isSameDay(d, reschedDate);
                          return GestureDetector(
                            onTap: () {
                              setSheetState(() {
                                reschedDate = d;
                                chosenSlot = null;
                              });
                              context.read<DoctorsBloc>().add(
                                DoctorSlotsFetchRequested(
                                  doctorId: docId,
                                  date: DateFormat('yyyy-MM-dd').format(d),
                                ),
                              );
                            },
                            child: Container(
                              width: 50,
                              margin: const EdgeInsets.only(right: 6),
                              decoration: BoxDecoration(
                                color: isSel ? AppColors.primaryDark : AppColors.surface,
                                borderRadius: BorderRadius.circular(26),
                                border: Border.all(
                                  color: Colors.black,
                                  width: 0.8,
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    DateFormat('EEE').format(d),
                                    style: TextStyle(
                                      color: isSel ? Colors.white70 : AppColors.textSecondary,
                                      fontSize: 10,
                                    ),
                                  ),
                                  Text(
                                    DateFormat('dd').format(d),
                                    style: TextStyle(
                                      color: isSel ? Colors.white : AppColors.textPrimary,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                  Text(
                                    DateFormat('MMM').format(d),
                                    style: TextStyle(
                                      color: isSel ? Colors.white70 : AppColors.textSecondary,
                                      fontSize: 9,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                Text('Available Slots', style: AppTextStyles.title().copyWith(fontSize: 15)),
                const SizedBox(height: 6),
                BlocBuilder<DoctorsBloc, DoctorsState>(
                  builder: (context, dState) {
                    if (dState is DoctorsLoaded && dState.isSlotsLoading) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(12),
                          child: CircularProgressIndicator(),
                        ),
                      );
                    }

                    List<DoctorSlotEntity> slots = [];
                    if (dState is DoctorsLoaded && dState.slots.isNotEmpty) {
                      slots = dState.slots;
                    }

                    if (slots.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Center(
                          child: Text(
                            'No slots available on this date',
                            style: AppTextStyles.bodySmall(
                              color: Colors.black,
                            ).copyWith(fontSize: 12),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      );
                    }

                    return LayoutBuilder(
                      builder: (context, constraints) {
                        const sidePadding = 8.0;
                        const chipGap = 6.0;
                        final pageWidth = constraints.maxWidth - sidePadding * 2;
                        final chipWidth = (pageWidth - chipGap * 2) / 3;

                        return SizedBox(
                          height: 42,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: sidePadding),
                            child: PageView.builder(
                              controller: PageController(viewportFraction: 1),
                              itemCount: (slots.length / 3).ceil(),
                              padEnds: false,
                              clipBehavior: Clip.hardEdge,
                              itemBuilder: (context, pageIndex) {
                                final startIndex = pageIndex * 3;
                                final pageSlots = slots.skip(startIndex).take(3).toList();

                                return SizedBox(
                                  width: pageWidth,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      for (int i = 0; i < pageSlots.length; i++) ...[
                                        SizedBox(
                                          width: chipWidth,
                                          child: Center(
                                            child: pageSlots[i].isAvailable
                                                ? ChoiceChip(
                                              label: FittedBox(
                                                fit: BoxFit.scaleDown,
                                                child: Text(
                                                  pageSlots[i].displayTime,
                                                  style: const TextStyle(fontSize: 12),
                                                ),
                                              ),
                                              selected: chosenSlot?.id == pageSlots[i].id,
                                              selectedColor: AppColors.primary,
                                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                              labelPadding: EdgeInsets.zero,
                                              shape: StadiumBorder(
                                                side: BorderSide(
                                                  color: chosenSlot?.id == pageSlots[i].id
                                                      ? AppColors.primary
                                                      : Colors.black,
                                                  width: 0.8,
                                                ),
                                              ),
                                              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                              visualDensity: const VisualDensity(horizontal: -3, vertical: -3),
                                              labelStyle: TextStyle(
                                                color: chosenSlot?.id == pageSlots[i].id
                                                    ? Colors.white
                                                    : AppColors.textPrimary,
                                              ),
                                              onSelected: (selected) {
                                                setSheetState(() {
                                                  chosenSlot = selected ? pageSlots[i] : null;
                                                });
                                              },
                                            )
                                                : Chip(
                                              label: FittedBox(
                                                fit: BoxFit.scaleDown,
                                                child: Text(
                                                  '${pageSlots[i].displayTime} (Booked)',
                                                  style: const TextStyle(
                                                    decoration: TextDecoration.lineThrough,
                                                    decorationColor: Colors.red,
                                                    color: Colors.red,
                                                    fontWeight: FontWeight.w600,
                                                    fontSize: 11,
                                                  ),
                                                ),
                                              ),
                                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                              labelPadding: EdgeInsets.zero,
                                              shape: const StadiumBorder(
                                                side: BorderSide(color: Colors.red, width: 1),
                                              ),
                                              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                              visualDensity: const VisualDensity(horizontal: -3, vertical: -3),
                                              backgroundColor: AppColors.border.withValues(alpha: 0.5),
                                            ),
                                          ),
                                        ),
                                        if (i != pageSlots.length - 1)
                                          const SizedBox(width: chipGap),
                                      ],
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
                const SizedBox(height: 14),
                MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    textScaler: const TextScaler.linear(0.80),
                  ),
                  child: AppPrimaryButton(
                    label: 'Confirm Reschedule',
                    height: 40,
                    onPressed: chosenSlot != null
                        ? () {
                      Navigator.pop(bContext);
                      context.read<AppointmentsBloc>().add(
                        AppointmentRescheduleRequested(
                          id: _appointment.id,
                          newSlotTime: chosenSlot!.slotTime,
                          newSlotId: int.tryParse(chosenSlot!.id ?? ''),
                          newDate: DateFormat('yyyy-MM-dd').format(reschedDate),
                        ),
                      );
                    }
                        : null,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}


