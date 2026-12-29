import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:health192_patient/core/router/route_names.dart';
import 'package:health192_patient/shared/theme/app_colors.dart';
import 'package:health192_patient/shared/theme/app_text_styles.dart';

class AppAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showBack;
  final List<Widget>? actions;
  final PreferredSizeWidget? bottom;
  final VoidCallback? onBackPressed;
  final double? titleFontSize;
  final Color? backIconColor;
  final double backIconSize;
  final double? titleSpacing;

  const AppAppBar({
    super.key,
    required this.title,
    this.showBack = true,
    this.actions,
    this.bottom,
    this.onBackPressed,
    this.titleFontSize,
    this.backIconColor,
    this.backIconSize = 26,
    this.titleSpacing,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      elevation: 0,
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      title: Text(
        title,
        style: titleFontSize == null
            ? AppTextStyles.h3()
            : AppTextStyles.h3().copyWith(fontSize: titleFontSize),
      ),
      centerTitle: false,
      titleSpacing: titleSpacing,
      leading: showBack
          ? IconButton(
        icon: Icon(
          Icons.arrow_back_rounded,
          color: backIconColor ?? AppColors.textPrimary,
          size: backIconSize,
        ),
        onPressed: onBackPressed ?? () {
          if (Navigator.canPop(context)) {
            Navigator.pop(context);
          } else {
            context.go(RouteNames.mainShell);
          }
        },
      )
          : null,
      actions: actions,
      bottom: bottom ??
          const PreferredSize(
            preferredSize: Size.fromHeight(1),
            child: Divider(color: AppColors.border, height: 1),
          ),
    );
  }

  @override
  Size get preferredSize =>
      Size.fromHeight(56.0 + (bottom?.preferredSize.height ?? 1.0));
}
