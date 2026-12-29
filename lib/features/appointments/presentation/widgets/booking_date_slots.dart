import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import 'package:health192_patient/features/doctors/domain/entities/doctor_entity.dart';
import 'package:health192_patient/features/doctors/domain/entities/doctor_slot_entity.dart';
import 'package:health192_patient/features/doctors/presentation/bloc/doctors_bloc.dart';
import 'package:health192_patient/features/doctors/presentation/bloc/doctors_state.dart';
import 'package:health192_patient/shared/theme/app_colors.dart';
import 'package:health192_patient/shared/theme/app_radius.dart';
import 'package:health192_patient/shared/theme/app_text_styles.dart';

class BookingDateSlots extends StatelessWidget {
  final DateTime selectedDate;
  final DoctorEntity? selectedDoctor;
  final DoctorSlotEntity? selectedSlot;
  final VoidCallback onPickCustomDate;
  final ValueChanged<DateTime> onDateSelected;
  final ValueChanged<DoctorSlotEntity?> onSlotSelected;


  const BookingDateSlots({
    super.key,
    required this.selectedDate,
    required this.selectedDoctor,
    required this.selectedSlot,
    required this.onPickCustomDate,
    required this.onDateSelected,
    required this.onSlotSelected,

  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Date :',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        _buildDateHorizontalStrip(),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Time :',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Calendar :',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(width: 6),
                InkWell(
                  onTap: onPickCustomDate,
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primary,
                      border: Border.all(color: AppColors.primary, width: 1.5),
                    ),
                    child: const Icon(
                      Icons.calendar_month_outlined,
                      size: 15,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        _buildSmartSlotsSection(),
      ],
    );
  }

  // Shows today + the next 6 days.
  // Example:
  // Today -> 29, 30, 31, 01, 02, 03, 04
  Widget _buildDateHorizontalStrip() {
    final today = DateTime(
      DateTime.now().year,
      DateTime.now().month,
      DateTime.now().day,
    );

    // Start from today instead of the previous Friday.
    final periodStart = today;

    final activeDates = List.generate(
      7,
          (index) => periodStart.add(
        Duration(days: index),
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        const cardGap = 5.0;
        final cardWidth =
            (constraints.maxWidth - cardGap * (activeDates.length - 1)) /
                activeDates.length;

        return SizedBox(
          height: 90,
          child: Row(
            children: List.generate(activeDates.length, (index) {
              final date = activeDates[index];
              final isSelected = DateUtils.isSameDay(date, selectedDate);

              return Padding(
                padding: EdgeInsets.only(
                  right: index == activeDates.length - 1 ? 0 : cardGap,
                ),
                child: SizedBox(
                  width: cardWidth,
                  child: GestureDetector(
                    onTap: () => onDateSelected(date),
                    child: Container(
                      height: 76,
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primary : Colors.white,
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
                              fontSize: 10,
                              color: isSelected
                                  ? Colors.white
                                  : Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            DateFormat('dd').format(date),
                            style: TextStyle(
                              fontSize: 15,
                              color: isSelected ? Colors.white : Colors.black87,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            DateFormat('MMM').format(date),
                            style: TextStyle(
                              fontSize: 10,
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
            }),
          ),
        );
      },
    );
  }

  Widget _buildSmartSlotsSection() {
    if (selectedDoctor == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.borderRadiusCardSmall,
          border: Border.all(
            color: AppColors.border,
          ),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.info_outline,
              color: AppColors.primary,
              size: 28,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Doctor Not Selected',
                    style: AppTextStyles.title().copyWith(
                      fontSize: 16,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Please select a doctor above to check available consultation slots. Time slots will be enabled automatically.',
                    style: AppTextStyles.bodySmall(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return BlocBuilder<DoctorsBloc, DoctorsState>(
      builder: (context, state) {
        if (state is DoctorsLoaded &&
            state.isSlotsLoading) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppRadius.borderRadiusCardSmall,
              border: Border.all(
                color: AppColors.border,
              ),
            ),
            child: Column(
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 12),
                Text(
                  'Checking available slots for ${selectedDoctor!.name} on ${DateFormat('EEE, dd MMM').format(selectedDate)}...',
                  style: AppTextStyles.bodySmall(),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }

        final slots =
        state is DoctorsLoaded && state.slots.isNotEmpty
            ? state.slots
            : <DoctorSlotEntity>[];


        if (slots.isEmpty) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 22,
            ),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppRadius.borderRadiusCardSmall,
              border: Border.all(
                color: AppColors.border,
              ),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final heading =
                    'No Slots Available for ${selectedDoctor!.name}';
                final doctorName = selectedDoctor!.name.toLowerCase();
                final isAnjaliOrSwapSir =
                    doctorName.contains('anjali joshi') ||
                        doctorName.split(RegExp(r'[\s.]+')).any(
                              (part) => part.startsWith('swap'),
                        );
                final headingStyle = AppTextStyles.title().copyWith(
                  fontSize: doctorName.split(RegExp(r'[\s.]+')).any(
                        (part) => part.startsWith('swap'),
                  )
                      ? 16
                      : isAnjaliOrSwapSir
                      ? 15
                      : 14,
                  height: 1.25,
                );
                final headingPainter = TextPainter(
                  text: TextSpan(
                    text: heading,
                    style: headingStyle,
                  ),
                  textDirection: Directionality.of(context),
                  maxLines: 1,
                  ellipsis: '…',
                )..layout(maxWidth: constraints.maxWidth);

                final headingWidth = headingPainter
                    .computeLineMetrics()
                    .fold<double>(
                  0,
                      (width, line) =>
                  line.width > width ? line.width : width,
                );

                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: headingWidth,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.center,
                        child: Text(
                          heading,
                          maxLines: 1,
                          softWrap: false,
                          style: headingStyle,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                    const SizedBox(height: 5),
                    SizedBox(
                      width: headingWidth,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.center,
                        child: Text(
                          'No slots for ${DateFormat('EEE, dd MMM yyyy').format(selectedDate)}. Choose another date.',
                          maxLines: 1,
                          softWrap: false,
                          style: AppTextStyles.bodySmall(
                            color: AppColors.textSecondary,
                          ).copyWith(
                            fontSize: doctorName.split(RegExp(r'[\s.]+')).any(
                                  (part) => part.startsWith('swap'),
                            )
                                ? 9
                                : 10,
                            height: 1.3,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          );
        }

        final availableCount =
            slots.where((slot) => slot.isAvailable).length;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Icon(
                    availableCount > 0
                        ? Icons.check_circle
                        : Icons.warning_amber,
                    color: availableCount > 0
                        ? AppColors.success
                        : AppColors.warning,
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '$availableCount slots enabled & available on ${DateFormat('EEE, dd MMM').format(selectedDate)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption(
                        color: availableCount > 0
                            ? AppColors.success
                            : AppColors.warning,
                      ).copyWith(fontSize: 12, height: 1.2),
                    ),
                  ),
                ],
              ),
            ),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: slots.map((slot) {
                final isSelected =
                    selectedSlot?.id == slot.id ||
                        (selectedSlot != null &&
                            selectedSlot!.slotTime ==
                                slot.slotTime);

                if (!slot.isAvailable) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.border
                          .withValues(alpha: 0.3),
                      borderRadius:
                      BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.border
                            .withValues(alpha: 0.5),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          slot.displayTime,
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12,
                            decoration:
                            TextDecoration.lineThrough,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.errorLight,
                            borderRadius:
                            BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'Booked',
                            style: TextStyle(
                              fontSize: 10,
                              color: AppColors.error,
                              fontWeight: FontWeight.bold,
                            ),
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
                        width: 7,
                        height: 7,
                        margin: const EdgeInsets.only(
                          right: 6,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Colors.white
                              : AppColors.success,
                          shape: BoxShape.circle,
                        ),
                      ),
                      Text(
                        slot.displayTime,
                      ),
                    ],
                  ),
                  selected: isSelected,
                  selectedColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 6,
                  ),
                  labelPadding: const EdgeInsets.symmetric(horizontal: 3),
                  labelStyle: TextStyle(
                    fontSize: 12,
                    color: isSelected
                        ? Colors.white
                        : AppColors.textPrimary,
                    fontWeight: isSelected
                        ? FontWeight.bold
                        : FontWeight.w500,
                  ),
                  onSelected: (selected) {
                    if (selected) {
                      onSlotSelected(slot);
                    } else {
                      onSlotSelected(null);
                    }
                  },
                );
              }).toList(),
            ),
          ],
        );
      },
    );
  }
}
