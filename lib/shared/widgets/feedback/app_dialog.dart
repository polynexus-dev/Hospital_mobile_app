import 'package:flutter/material.dart';
import 'package:health192_patient/shared/theme/app_colors.dart';
import 'package:health192_patient/shared/theme/app_radius.dart';
import 'package:health192_patient/shared/theme/app_text_styles.dart';

class AppDialog extends StatelessWidget {
  final String title;
  final String message;
  final String confirmText;
  final String? cancelText;
  final VoidCallback onConfirm;
  final VoidCallback? onCancel;
  final bool isDestructive;
  final bool compact;

  const AppDialog({
    super.key,
    required this.title,
    required this.message,
    this.confirmText = 'Confirm',
    this.cancelText = 'NO',
    required this.onConfirm,
    this.onCancel,
    this.isDestructive = false,
    this.compact = false,
  });

  static Future<bool?> show(
      BuildContext context, {
        required String title,
        required String message,
        String confirmText = 'Confirm',
        String? cancelText = 'NO',
        required VoidCallback onConfirm,
        VoidCallback? onCancel,
        bool isDestructive = false,
        bool compact = false,
      }) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AppDialog(
        title: title,
        message: message,
        confirmText: confirmText,
        cancelText: cancelText,
        onConfirm: onConfirm,
        onCancel: onCancel,
        isDestructive: isDestructive,
        compact: compact,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final buttonHeight = compact ? 32.0 : 48.0;
    final buttonFontSize = compact ? 11.0 : 14.0;

    return Transform.translate(
      offset: compact ? const Offset(0, -25) : Offset.zero,
      child: Dialog(
        insetPadding: EdgeInsets.symmetric(
          horizontal: compact ? 48 : 40,
          vertical: 24,
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.borderRadiusCard,
        ),
        backgroundColor: AppColors.surface,
        child: Padding(
          padding: EdgeInsets.all(compact ? 15 : 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: compact
                    ? AppTextStyles.h3().copyWith(fontSize: 15)
                    : AppTextStyles.h3(),
              ),

              SizedBox(height: compact ? 7 : 12),

              Text(
                message,
                style: compact
                    ? AppTextStyles.body(
                  color: Colors.black,
                ).copyWith(
                  fontSize: 12,
                  height: 1.35,
                  color: Colors.black,
                )
                    : AppTextStyles.body(
                  color: Colors.black,
                ),
              ),

              SizedBox(height: compact ? 13 : 24),

              Row(
                children: [
                  if (cancelText != null) ...[
                    Expanded(
                      child: SizedBox(
                        height: buttonHeight,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context, false);
                            onCancel?.call();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                              side: BorderSide.none,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.close,
                                size: compact ? 13 : 18,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                cancelText!,
                                style: TextStyle(
                                  fontSize: buttonFontSize,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: compact ? 8 : 12),
                  ],

                  Expanded(
                    child: SizedBox(
                      height: buttonHeight,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context, true);
                          onConfirm();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isDestructive
                              ? AppColors.error
                              : AppColors.primaryDark,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              confirmText,
                              style: TextStyle(
                                fontSize: buttonFontSize,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Icon(
                              Icons.arrow_forward,
                              size: compact ? 13 : 18,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}