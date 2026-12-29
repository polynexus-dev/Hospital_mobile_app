import 'package:flutter/material.dart';
import 'package:health192_patient/shared/theme/app_colors.dart';
import 'package:health192_patient/shared/theme/app_text_styles.dart';
import 'package:health192_patient/shared/widgets/cards/app_card.dart';
import 'package:health192_patient/shared/widgets/status/status_chip.dart';

class AppointmentCard extends StatelessWidget {
  final String doctorName;
  final String department;
  final String date;
  final String time;
  final String status;
  final VoidCallback? onTap;

  const AppointmentCard({
    super.key,
    required this.doctorName,
    required this.department,
    required this.date,
    required this.time,
    this.status = 'upcoming',
    this.onTap,
  });

  // Map the appointment status to the corresponding status-chip type.
  AppStatusType get _statusType {
    switch (status.toLowerCase()) {
      case 'upcoming':
      case 'booked':
      case 'scheduled':
        return AppStatusType.info;
      case 'completed':
      case 'approved':
      case 'confirmed':
        return AppStatusType.success;
      case 'in_consult':
      case 'rescheduled':
      case 'pending':
        return AppStatusType.warning;
      case 'cancelled':
      case 'canceled':
        return AppStatusType.error;
      default:
        return AppStatusType.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Build the reusable appointment card with doctor, status, date, and time details.
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Allow the doctor information to use only the space remaining beside the status chip.
              Expanded(
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 20,
                      backgroundColor: AppColors.gradientStart,
                      child: Icon(
                        Icons.person_rounded,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            doctorName,
                            style: AppTextStyles.title(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            department,
                            style: AppTextStyles.bodySmall(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StatusChip(
                label: status.toUpperCase(),
                type: _statusType,
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.calendar_month_rounded,
                size: 16,
                color: AppColors.primary,
              ),
              const SizedBox(width: 6),
              Text(
                date,
                style: AppTextStyles.bodySmall(
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: 16),
              const Icon(
                Icons.access_time_rounded,
                size: 16,
                color: AppColors.primary,
              ),
              const SizedBox(width: 6),
              Text(
                time,
                style: AppTextStyles.bodySmall(
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}