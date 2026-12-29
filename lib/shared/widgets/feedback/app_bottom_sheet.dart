
import 'package:flutter/material.dart';
import 'package:health192_patient/shared/theme/app_colors.dart';
import 'package:health192_patient/shared/theme/app_radius.dart';
import 'package:health192_patient/shared/theme/app_text_styles.dart';

class AppBottomSheet extends StatelessWidget {
  final String title;
  final Widget child;
  final bool compact;

  const AppBottomSheet({
    super.key,
    required this.title,
    required this.child,
    this.compact = false,
  });

  static Future<T?> show<T>(
      BuildContext context, {
        required String title,
        required Widget child,
        bool compact = false,
      }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => AppBottomSheet(
        title: title,
        child: child,
        compact: compact,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.card),
        ),
      ),
      padding: EdgeInsets.only(
        left: compact ? 20 : 24,
        right: compact ? 20 : 24,
        top: compact ? 12 : 16,
        bottom: MediaQuery.of(context).viewInsets.bottom +
            (compact ? 12 : 24),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          SizedBox(height: compact ? 8 : 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: AppTextStyles.h3().copyWith(
                  fontSize: compact ? 17 : null,
                ),
              ),
              IconButton(
                visualDensity: compact
                    ? VisualDensity.compact
                    : VisualDensity.standard,
                constraints: compact
                    ? const BoxConstraints(
                  minWidth: 36,
                  minHeight: 36,
                )
                    : null,
                padding: compact
                    ? EdgeInsets.zero
                    : const EdgeInsets.all(8),
                icon: Icon(
                  Icons.close_rounded,
                  color: AppColors.textSecondary,
                  size: compact ? 20 : 24,
                ),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          SizedBox(height: compact ? 8 : 16),
          Flexible(child: child),
        ],
      ),
    );
  }
}
