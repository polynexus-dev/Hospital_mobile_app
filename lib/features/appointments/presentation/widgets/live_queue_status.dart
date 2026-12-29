import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:health192_patient/features/appointments/domain/entities/appointment_entity.dart';
import 'package:health192_patient/features/appointments/presentation/bloc/appointments_bloc.dart';
import 'package:health192_patient/features/appointments/presentation/bloc/appointments_event.dart';
import 'package:health192_patient/features/appointments/presentation/bloc/appointments_state.dart';
import 'package:health192_patient/shared/theme/app_colors.dart';
import 'package:health192_patient/shared/theme/app_radius.dart';
import 'package:health192_patient/shared/theme/app_spacing.dart';
import 'package:health192_patient/shared/theme/app_text_styles.dart';
import 'package:health192_patient/shared/widgets/animations/pulse_dot.dart';
import 'package:health192_patient/shared/widgets/buttons/app_primary_button.dart';
import 'package:health192_patient/shared/widgets/cards/app_card.dart';
import 'package:health192_patient/shared/widgets/status/app_badge.dart';

class LiveQueueSheet extends StatefulWidget {
  final AppointmentEntity appointment;

  const LiveQueueSheet({super.key, required this.appointment});

  static void show(BuildContext context, AppointmentEntity appointment) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => LiveQueueSheet(appointment: appointment),
    );
  }

  @override
  State<LiveQueueSheet> createState() => _LiveQueueSheetState();
}

class _LiveQueueSheetState extends State<LiveQueueSheet> {
  @override
  void initState() {
    super.initState();
    context.read<AppointmentsBloc>().add(QueueStatusFetchRequested(widget.appointment.id));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.card)),
      ),
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              const PulseDot(color: AppColors.primary, size: 10),
              const SizedBox(width: AppSpacing.xs),
              Text(
                'Live OPD Queue Tracker',
                style: AppTextStyles.h3(color: AppColors.textPrimary),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.refresh, color: AppColors.primary),
                onPressed: () {
                  context.read<AppointmentsBloc>().add(QueueStatusFetchRequested(widget.appointment.id));
                },
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Doctor: ${widget.appointment.doctorName} (${widget.appointment.departmentName})',
            style: AppTextStyles.bodySmall(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.lg),
          BlocConsumer<AppointmentsBloc, AppointmentsState>(
            listener: (context, state) {},
            builder: (context, state) {
              if (state is AppointmentsLoading) {
                return const Padding(
                  padding: EdgeInsets.all(AppSpacing.xl),
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              if (state is QueueStatusLoaded) {
                final q = state.queueStatus;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppCard(
                      backgroundColor: AppColors.gradientStart,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildTokenStat('Your Token', '#${q.yourToken}', AppColors.primary),
                          Container(width: 1, height: 40, color: AppColors.border),
                          _buildTokenStat('Now Serving', '#${q.currentToken}', AppColors.info),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          child: AppCard(
                            child: Column(
                              children: [
                                Text('Patients Ahead', style: AppTextStyles.caption(color: AppColors.textSecondary)),
                                const SizedBox(height: AppSpacing.xxs),
                                Text('${q.remainingPatients}', style: AppTextStyles.h2(color: AppColors.textPrimary)),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: AppCard(
                            child: Column(
                              children: [
                                Text('Est. Wait Time', style: AppTextStyles.caption(color: AppColors.textSecondary)),
                                const SizedBox(height: AppSpacing.xxs),
                                Text('${q.estimatedWaitMinutes} mins', style: AppTextStyles.h2(color: AppColors.warning)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    if (q.statusMessage.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        decoration: BoxDecoration(
                          color: AppColors.warningLight,
                          borderRadius: BorderRadius.circular(AppRadius.cardSmall),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.info_outline, color: AppColors.warning),
                            const SizedBox(width: AppSpacing.xs),
                            Expanded(
                              child: Text(
                                q.statusMessage,
                                style: AppTextStyles.caption(color: AppColors.textPrimary),
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: AppSpacing.lg),
                    AppPrimaryButton(
                      label: 'Close',
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                );
              }

              return Column(
                children: [
                  Text('Failed to load queue status.', style: AppTextStyles.bodyMedium(color: AppColors.error)),
                  const SizedBox(height: AppSpacing.md),
                  AppPrimaryButton(
                    label: 'Retry',
                    onPressed: () {
                      context.read<AppointmentsBloc>().add(QueueStatusFetchRequested(widget.appointment.id));
                    },
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTokenStat(String label, String value, Color color) {
    return Column(
      children: [
        Text(label, style: AppTextStyles.caption(color: AppColors.textSecondary)),
        const SizedBox(height: AppSpacing.xxs),
        AppBadge(
          label: value,
          dotColor: color,
          backgroundColor: Colors.white,
          textColor: color,
        ),
      ],
    );
  }
}
