import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import 'package:health192_patient/features/appointments/domain/entities/appointment_entity.dart';
import 'package:health192_patient/features/appointments/presentation/bloc/appointments_bloc.dart';
import 'package:health192_patient/features/appointments/presentation/bloc/appointments_event.dart';
import 'package:health192_patient/features/doctors/domain/entities/doctor_slot_entity.dart';
import 'package:health192_patient/features/doctors/presentation/bloc/doctors_bloc.dart';
import 'package:health192_patient/features/doctors/presentation/bloc/doctors_event.dart';
import 'package:health192_patient/features/doctors/presentation/bloc/doctors_state.dart';
import 'package:health192_patient/shared/theme/app_colors.dart';
import 'package:health192_patient/shared/theme/app_text_styles.dart';
import 'package:health192_patient/shared/widgets/buttons/app_primary_button.dart';

Future<void> showRescheduleAppointmentSheet(
    BuildContext context,
    AppointmentEntity appointment,
    ) async {
  DateTime reschedDate = DateUtils.dateOnly(DateTime.now());
  DoctorSlotEntity? chosenReschedSlot;

  context.read<DoctorsBloc>().add(
    DoctorSlotsFetchRequested(
      doctorId: appointment.doctorId.isNotEmpty
          ? appointment.doctorId
          : '1',
      date: DateFormat('yyyy-MM-dd').format(reschedDate),
    ),
  );

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius:
      BorderRadius.vertical(
        top: Radius.circular(20),
      ),
    ),
    builder: (bottomSheetContext) {
      return StatefulBuilder(
        builder: (
            sheetContext,
            setSheetState,
            ) {
          return Padding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(
                bottomSheetContext,
              ).viewInsets.bottom +
                  20,
            ),
            child: Column(
              mainAxisSize:
              MainAxisSize.min,
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment:
                  MainAxisAlignment
                      .spaceBetween,
                  children: [
                    Text(
                      'Reschedule Appointment',
                      style:
                      AppTextStyles.h3().copyWith(fontSize: 16),
                    ),
                    IconButton(
                      icon:
                      const Icon(
                        Icons.close,
                      ),
                      onPressed: () =>
                          Navigator.pop(
                            bottomSheetContext,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // CHANGED: text compressed to a single line (scales down to fit)
                SizedBox(
                  width: double.infinity,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'With ${appointment.doctorName} • Current: ${appointment.displayTime} on ${appointment.displayDateOnly}',
                      maxLines: 1,
                      softWrap: false,
                      style:
                      AppTextStyles.bodySmall(
                        color: AppColors
                            .textSecondary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Choose New Date',
                  style:
                  AppTextStyles.title().copyWith(fontSize: 14),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 70, // CHANGED: pill cards  height (first 60)
                  child: Builder(
                    builder: (context) {
                      final firstDate =
                      DateUtils.dateOnly(DateTime.now());
                      final dates = <DateTime>[
                        for (int dayOffset = 0;
                        dayOffset < 7;
                        dayOffset++)
                          firstDate.add(
                            Duration(days: dayOffset),
                          ),
                      ];

                      if (!dates.any(
                            (date) =>
                            DateUtils
                                .isSameDay(
                              date,
                              reschedDate,
                            ),
                      )) {
                        dates.insert(
                          0,
                          reschedDate,
                        );
                      }

                      return ListView.builder(
                        scrollDirection:
                        Axis.horizontal,
                        itemCount:
                        dates.length,
                        itemBuilder:
                            (context, index) {
                          final date =
                          dates[index];

                          final isSelected =
                          DateUtils
                              .isSameDay(
                            date,
                            reschedDate,
                          );

                          return GestureDetector(
                            // CHANGED: anywhere in the card tappable
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              setSheetState(
                                    () {
                                  reschedDate =
                                      date;
                                  chosenReschedSlot =
                                  null;
                                },
                              );

                              context
                                  .read<
                                  DoctorsBloc>()
                                  .add(
                                DoctorSlotsFetchRequested(
                                  doctorId: appointment
                                      .doctorId
                                      .isNotEmpty
                                      ? appointment
                                      .doctorId
                                      : '1',
                                  date: DateFormat(
                                    'yyyy-MM-dd',
                                  ).format(
                                    date,
                                  ),
                                ),
                              );
                            },
                            // CHANGED: date card  pill shape (day, date, month)
                            child:
                            Container(
                              width: 48,
                              margin:
                              const EdgeInsets
                                  .only(
                                right: 8,
                              ),
                              decoration:
                              BoxDecoration(
                                color: isSelected
                                    ? AppColors
                                    .primaryDark
                                    : AppColors
                                    .surface,
                                borderRadius:
                                BorderRadius
                                    .circular(
                                  26,
                                ),
                                border:
                                Border.all(
                                  color: isSelected
                                      ? AppColors
                                      .primaryDark
                                      : AppColors
                                      .border,
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment:
                                MainAxisAlignment
                                    .center,
                                children: [
                                  Text(
                                    DateFormat(
                                      'EEE',
                                    ).format(
                                      date,
                                    ),
                                    style:
                                    TextStyle(
                                      color: isSelected
                                          ? Colors
                                          .white70
                                          : AppColors
                                          .textSecondary,
                                      fontSize:
                                      11,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    DateFormat(
                                      'd',
                                    ).format(
                                      date,
                                    ),
                                    style:
                                    TextStyle(
                                      color: isSelected
                                          ? Colors
                                          .white
                                          : AppColors
                                          .textPrimary,
                                      fontWeight:
                                      FontWeight
                                          .bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    DateFormat(
                                      'MMM',
                                    ).format(
                                      date,
                                    ),
                                    style:
                                    TextStyle(
                                      color: isSelected
                                          ? Colors
                                          .white70
                                          : AppColors
                                          .textSecondary,
                                      fontSize:
                                      11,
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
                const SizedBox(height: 16),
                Text(
                  'Available Slots',
                  style:
                  AppTextStyles.title().copyWith(fontSize: 14),
                ),
                const SizedBox(height: 8),
                BlocBuilder<
                    DoctorsBloc,
                    DoctorsState>(
                  builder: (
                      context,
                      doctorState,
                      ) {
                    if (doctorState
                    is DoctorsLoaded &&
                        doctorState
                            .isSlotsLoading) {
                      return const Center(
                        child: Padding(
                          padding:
                          EdgeInsets.all(
                            12,
                          ),
                          child:
                          CircularProgressIndicator(),
                        ),
                      );
                    }

                    final slots =
                    doctorState
                    is DoctorsLoaded
                        ? doctorState
                        .slots
                        : <
                        DoctorSlotEntity>[];

                    if (slots.isEmpty) {
                      return Padding(
                        padding:
                        const EdgeInsets
                            .all(8),
                        child: Text(
                          'No slots available on ${DateFormat('EEE, dd MMM').format(reschedDate)}',
                          style: AppTextStyles
                              .bodySmall(
                            color: AppColors
                                .textMuted,
                          ),
                        ),
                      );
                    }

                    // CHANGED: chips are built first, then shown 3 per page
                    final chips =
                    slots.map((slot) {
                      final isSelected =
                          chosenReschedSlot
                              ?.id ==
                              slot.id;

                      if (!slot
                          .isAvailable) {
                        // CHANGED: booked slot -> red text + red line
                        return SizedBox(
                          child: Chip(
                            shape: StadiumBorder(
                              side: BorderSide(
                                color: Colors.red.withValues(alpha: 0.5),
                              ),
                            ),
                            visualDensity: const VisualDensity(horizontal: -3, vertical: -3),
                            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            padding: EdgeInsets.zero,
                            labelPadding: const EdgeInsets.symmetric(horizontal: 2),
                            label: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                '${slot.displayTime} (Booked)',
                                style:
                                const TextStyle(
                                  color: Colors.red,
                                  decoration:
                                  TextDecoration
                                      .lineThrough,
                                  decorationColor: Colors.red,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                            backgroundColor:
                            AppColors
                                .border
                                .withValues(
                              alpha: 0.5,
                            ),
                          ),
                        );
                      }

                      return SizedBox(
                        child: ChoiceChip(
                          shape: const StadiumBorder(),
                          showCheckmark: false,
                          // CHANGED: smaller chip
                          visualDensity: const VisualDensity(horizontal: -3, vertical: -3),
                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          padding: EdgeInsets.zero,
                          labelPadding: const EdgeInsets.symmetric(horizontal: 2),
                          label: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                slot.displayTime,
                              ),
                            ),
                          ),
                          selected:
                          isSelected,
                          selectedColor:
                          AppColors.primary,
                          labelStyle:
                          TextStyle(
                            fontSize: 12, // CHANGED: smaller
                            color: isSelected
                                ? Colors.white
                                : AppColors
                                .textPrimary,
                          ),
                          // CHANGED: tapping the selected chip again deselects it
                          onSelected:
                              (selected) {
                            setSheetState(
                                  () {
                                chosenReschedSlot =
                                selected ? slot : null;
                              },
                            );
                          },
                        ),
                      );
                    }).toList();

                    // CHANGED: exactly 3 chips per screen, swipe for the next 3
                    return SizedBox(
                      height: 48,
                      child: PageView.builder(
                        key: ValueKey(reschedDate), // new date -> back to page 1
                        itemCount: (chips.length / 3).ceil(),
                        itemBuilder: (context, page) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 8, right: 10),
                            child: Row(
                              children: [
                                for (int i = 0; i < 3; i++) ...[
                                  Expanded(
                                    child: page * 3 + i < chips.length
                                        ? Center(
                                      // CHANGED: smaller chip, centered in its slot
                                      child: SizedBox(
                                        width: 84,
                                        child: chips[page * 3 + i],
                                      ),
                                    )
                                        : const SizedBox(),
                                  ),
                                  if (i < 2) const SizedBox(width: 10),
                                ],
                              ],
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),
                AppPrimaryButton(
                  label:
                  'Confirm Reschedule',
                  height: 38, // CHANGED: smaller button (first 44)
                  onPressed:
                  chosenReschedSlot ==
                      null
                      ? null
                      : () {
                    Navigator.pop(
                      bottomSheetContext,
                    );

                    context
                        .read<
                        AppointmentsBloc>()
                        .add(
                      AppointmentRescheduleRequested(
                        id: appointment
                            .id,
                        newSlotTime:
                        chosenReschedSlot!
                            .slotTime,
                        newSlotId:
                        int.tryParse(
                          chosenReschedSlot!
                              .id ??
                              '',
                        ),
                        newDate:
                        DateFormat(
                          'yyyy-MM-dd',
                        ).format(
                          reschedDate,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        },
      );
    },
  );
}