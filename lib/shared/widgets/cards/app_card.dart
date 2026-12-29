import 'package:flutter/material.dart';
import 'package:health192_patient/shared/theme/app_colors.dart';
import 'package:health192_patient/shared/theme/app_radius.dart';
import 'package:health192_patient/shared/theme/app_shadows.dart';
import 'package:health192_patient/shared/widgets/animations/pressable_scale.dart';

class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color backgroundColor;
  final BorderSide borderSide;
  final List<BoxShadow> boxShadow;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20.0),
    this.onTap,
    this.backgroundColor = AppColors.surface,
    this.borderSide = const BorderSide(
      color: AppColors.border,
      width: 1,
    ),
    this.boxShadow = AppShadows.softCard,
  });

  @override
  Widget build(BuildContext context) {
    // Build the reusable card container with shared styling and optional tap behavior.
    final cardWidget = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: AppRadius.borderRadiusCard,
        border: Border.fromBorderSide(borderSide),
        boxShadow: boxShadow,
      ),
      child: child,
    );

    if (onTap != null) {
      return PressableScale(
        onTap: onTap,
        child: cardWidget,
      );
    }

    return cardWidget;
  }
}