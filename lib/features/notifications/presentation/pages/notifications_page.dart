import 'package:flutter/material.dart';
import 'package:health192_patient/core/di/injection.dart';
import 'package:health192_patient/core/utils/date_time_formatter.dart';
import 'package:health192_patient/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:health192_patient/shared/theme/app_colors.dart';
import 'package:health192_patient/shared/theme/app_radius.dart';
import 'package:health192_patient/shared/theme/app_spacing.dart';
import 'package:health192_patient/shared/theme/app_text_styles.dart';
import 'package:health192_patient/shared/widgets/feedback/app_snackbar.dart';
import 'package:health192_patient/shared/widgets/layout/safe_scaffold.dart';
import 'package:health192_patient/shared/widgets/navigation/app_app_bar.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  bool _isLoading = true;
  List<Map<String, dynamic>> _notifications = [];

  @override
  void initState() {
    super.initState();
    _fetchNotifications();
  }

  Future<void> _fetchNotifications() async {
    setState(() => _isLoading = true);
    final res = await getIt<NotificationsRepository>().getNotifications();
    res.fold(
      (failure) {
        setState(() {
          _isLoading = false;
          _notifications = _getFallbackNotifications();
        });
      },
      (list) {
        setState(() {
          _isLoading = false;
          _notifications = list.map((item) {
            return {
              'id': item['id']?.toString() ?? '1',
              'title': item['title'] ?? 'Notification',
              'message': item['message'] ?? '',
              'time': DateTimeFormatter.formatDate(item['time'] ?? item['created_at'], fallback: 'Recently'),
              'isRead': item['is_read'] ?? item['isRead'] ?? false,
              'icon': Icons.notifications_active_outlined,
              'color': AppColors.primary,
            };
          }).toList();
        });
      },
    );
  }

  List<Map<String, dynamic>> _getFallbackNotifications() {
    return [
      {
        'id': '1',
        'title': 'OPD Live Queue Alert',
        'message':
            'Your token #12 with Dr. Rajesh Sharma is coming up in 2 patients.',
        'time': '10 mins ago',
        'isRead': false,
        'icon': Icons.access_time_filled,
        'color': AppColors.warning,
      },
      {
        'id': '2',
        'title': 'Prescription Uploaded',
        'message':
            'Dr. Sunita Deshmukh uploaded your digital Rx with NMC verification stamp.',
        'time': '2 hours ago',
        'isRead': false,
        'icon': Icons.receipt_long,
        'color': AppColors.primary,
      },
      {
        'id': '3',
        'title': 'Payment Receipt Ready',
        'message':
            'Payment of ₹500.00 for OPD Consultation confirmed. Invoice INV-192-2026-001 generated.',
        'time': 'Yesterday',
        'isRead': true,
        'icon': Icons.check_circle,
        'color': AppColors.success,
      },
    ];
  }

  void _markAllRead() {
    for (var n in _notifications) {
      final id = n['id']?.toString() ?? '1';
      getIt<NotificationsRepository>().markNotificationRead(id);
      n['isRead'] = true;
    }
    setState(() {});
    AppSnackBar.showSuccess(
      context,
      'All notifications marked as read.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeScaffold(
      appBar: AppAppBar(
        title: 'Notifications',
        actions: [
          IconButton(
            icon: const Icon(
              Icons.done_all_rounded,
              color: AppColors.primary,
            ),
            onPressed: _markAllRead,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.separated(
        padding: const EdgeInsets.all(AppSpacing.md),
        itemCount: _notifications.length,
        separatorBuilder: (_, __) =>
        const SizedBox(height: AppSpacing.sm),
        itemBuilder: (context, index) {
          final n = _notifications[index];
          final isRead = n['isRead'] as bool;

          // Build each notification card with flexible text areas for small screens.
          return Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: isRead
                  ? AppColors.surface
                  : AppColors.gradientStart,
              borderRadius: AppRadius.borderRadiusCardSmall,
              border: Border.all(
                color: isRead
                    ? AppColors.border
                    : AppColors.primary.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  n['icon'] as IconData,
                  color: n['color'] as Color,
                  size: 24,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              n['title'] as String,
                              style: AppTextStyles.title(
                                color: AppColors.textPrimary,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Flexible(
                            child: Text(
                              n['time'] as String,
                              style: AppTextStyles.caption(
                                color: AppColors.textMuted,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.right,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        n['message'] as String,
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
        },
      ),
    );
  }
}