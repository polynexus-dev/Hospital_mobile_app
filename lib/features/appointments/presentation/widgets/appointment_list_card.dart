
import 'package:flutter/material.dart';

import 'package:health192_patient/features/appointments/domain/entities/appointment_entity.dart';
import 'package:health192_patient/shared/theme/app_colors.dart';
import 'package:health192_patient/shared/theme/app_text_styles.dart';
import 'package:health192_patient/shared/widgets/cards/app_card.dart';
import 'package:health192_patient/shared/widgets/status/status_chip.dart';

class AppointmentListCard extends StatelessWidget {
  final AppointmentEntity appointment;
  final VoidCallback onDetails;
  final VoidCallback onReschedule;

  const AppointmentListCard({
    super.key,
    required this.appointment,
    required this.onDetails,
    required this.onReschedule,
  });

  @override
  Widget build(BuildContext context) {
    final statusLower = appointment.status.toLowerCase();

    final isUpcoming =
        statusLower == 'upcoming' ||
            statusLower == 'booked' ||
            statusLower == 'scheduled' ||
            statusLower == 'confirmed' ||
            statusLower == 'approved' ||
            statusLower == 'rescheduled' ||
            appointment.isRescheduled;

    final isCompleted =
        statusLower == 'completed' ||
            statusLower == 'checked_in';

    final isCancelled =
        statusLower == 'cancelled' ||
            statusLower == 'canceled';

    final doctorName = appointment.doctorName.isNotEmpty
        ? appointment.doctorName
        : 'Dr. Specialist';

    final departmentName = appointment.departmentName.isNotEmpty
        ? appointment.departmentName
        : 'General OPD';

    final hospitalName = appointment.hospitalName.isNotEmpty
        ? appointment.hospitalName
        : 'Polynexus Demo Hospital';

    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: AppCard(
        onTap: onDetails,
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 9,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Doctor information and booking status.
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 17,
                  backgroundColor: AppColors.gradientStart,
                  child: const Icon(
                    Icons.person,
                    color: AppColors.primary,
                    size: 19,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        doctorName,
                        style: AppTextStyles.h3().copyWith(
                          fontSize: 14,
                          height: 1.1,
                        ),
                        softWrap: true,
                      ),
                      Text(
                        departmentName,
                        style: AppTextStyles.bodySmall(
                          color: AppColors.textSecondary,
                        ).copyWith(
                          fontSize: 10,
                          height: 1.15,
                        ),
                        softWrap: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                Transform.scale(
                  scale: 0.82,
                  alignment: Alignment.centerRight,
                  child: StatusChip(
                    label: statusLower == 'checked_in'
                        ? 'CHECKED IN'
                        : appointment.displayStatus.toUpperCase(),
                    type: _getStatusType(appointment.status),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 5),

            // Hospital and appointment date/time information.
            LayoutBuilder(
              builder: (context, constraints) {
                const columnGap = 6.0;
                final totalWidth = constraints.maxWidth;
                final halfWidth = (totalWidth - columnGap) / 2;

                final timeWidth = halfWidth * 0.67;
                const timeShiftLeft = -2.0;

                final hospitalWidth =
                    halfWidth + columnGap - timeShiftLeft + timeWidth;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: hospitalWidth,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.local_hospital_rounded,
                              size: 11,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                hospitalName,
                                style: AppTextStyles.labelTiny(
                                  color: AppColors.primaryDark,
                                ).copyWith(
                                  fontSize: 10,
                                  letterSpacing: 0,
                                  height: 1.15,
                                ),
                                softWrap: true,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const Divider(height: 9, thickness: 0.7),

                    // Date and time strips.
                    Row(
                      children: [
                        SizedBox(
                          width: halfWidth,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.gradientStart.withValues(
                                alpha: 0.5,
                              ),
                              borderRadius: BorderRadius.circular(7),
                              border: Border.all(
                                color: AppColors.primary.withValues(
                                  alpha: 0.2,
                                ),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.calendar_month_rounded,
                                  size: 10,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 3),
                                Expanded(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      '${appointment.displayDay}, ${appointment.displayDateOnly}',
                                      maxLines: 1,
                                      style: AppTextStyles.bodySmall(
                                        color: AppColors.textPrimary,
                                      ).copyWith(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        height: 1.1,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(
                          width: columnGap - timeShiftLeft,
                        ),
                        SizedBox(
                          width: timeWidth,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(7),
                              border: Border.all(
                                color: AppColors.border,
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.access_time_rounded,
                                  size: 10,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 3),
                                Expanded(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      appointment.displayTime,
                                      maxLines: 1,
                                      style: AppTextStyles.bodySmall(
                                        color: AppColors.textPrimary,
                                      ).copyWith(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        height: 1.1,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                    // Rescheduled appointment information.
                    if (appointment.isRescheduled) ...[
                      const SizedBox(height: 5),
                      SizedBox(
                        width: totalWidth,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.amber.shade50,
                            borderRadius: BorderRadius.circular(7),
                            border: Border.all(
                              color: Colors.amber.shade400,
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.update_rounded,
                                size: 13,
                                color: Colors.orange,
                              ),
                              const SizedBox(width: 5),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Updated: ${appointment.displayDay}, ${appointment.displayDateOnly} at ${appointment.displayTime}',
                                      style: const TextStyle(
                                        fontSize: 9,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black87,
                                      ),
                                      softWrap: true,
                                    ),
                                    if (appointment.originalDisplayDate
                                        .isNotEmpty) ...[
                                      const SizedBox(height: 1),
                                      Text(
                                        'Original: ${appointment.originalDisplayDate} at ${appointment.originalDisplayTime}',
                                        style: TextStyle(
                                          fontSize: 9,
                                          color: Colors.grey.shade700,
                                          decoration:
                                          TextDecoration.lineThrough,
                                        ),
                                        softWrap: true,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],

                    // UPCOMING: Reschedule + Details buttons.
                    if (isUpcoming) ...[
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              icon: const Icon(
                                Icons.calendar_month,
                                size: 11,
                              ),
                              label: const Text(
                                'Reschedule',
                                style: TextStyle(fontSize: 10),
                              ),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(0, 29),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 3,
                                  horizontal: 5,
                                ),
                                tapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                                side: const BorderSide(
                                  color: AppColors.primary,
                                ),
                              ),
                              onPressed: onReschedule,
                            ),
                          ),

                          const SizedBox(width: 8),

                          Expanded(
                            child: ElevatedButton(
                              onPressed: onDetails,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                minimumSize: const Size(0, 29),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 3,
                                  horizontal: 5,
                                ),
                                tapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                                shape: const StadiumBorder(),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Details',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  SizedBox(width: 5),
                                  Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 13,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],

                    // COMPLETED AND CANCELLED:
                    // Same green View Details button for both statuses.
                    if (isCompleted || isCancelled) ...[
                      const SizedBox(height: 6),
                      Align(
                        alignment: Alignment.centerRight,
                        child: ElevatedButton(
                          onPressed: onDetails,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            minimumSize: const Size(0, 25),
                            tapTargetSize:
                            MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'View Details',
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(width: 4),
                              Icon(
                                Icons.arrow_forward_rounded,
                                size: 11,
                                color: Colors.white,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  AppStatusType _getStatusType(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
      case 'confirmed':
      case 'completed':
      case 'checked_in':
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
}

