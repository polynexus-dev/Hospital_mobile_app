
import 'package:flutter/material.dart';
import 'package:health192_patient/shared/theme/app_colors.dart';
import 'package:health192_patient/shared/theme/app_radius.dart';
import 'package:health192_patient/shared/theme/app_spacing.dart';
import 'package:health192_patient/shared/theme/app_text_styles.dart';

class AppDropdown<T> extends StatelessWidget {
  final String? label;
  final String? hintText;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final FormFieldValidator<T>? validator;
  final bool compact;
  final double? itemHeight;
  final bool openAbove;

  const AppDropdown({
    super.key,
    this.label,
    this.hintText,
    this.value,
    required this.items,
    this.onChanged,
    this.validator,
    this.compact = false,
    this.itemHeight,
    this.openAbove = false,
  });

  Future<void> _showDropdown(
      BuildContext context,
      GlobalKey fieldKey,
      FormFieldState<T> field,
      ) async {
    final fieldContext = fieldKey.currentContext;
    if (fieldContext == null) return;

    final fieldBox = fieldContext.findRenderObject() as RenderBox;
    final overlayBox =
    Overlay.of(context).context.findRenderObject() as RenderBox;

    final fieldPosition =
    fieldBox.localToGlobal(Offset.zero, ancestor: overlayBox);

    final left = fieldPosition.dx;
    final width = fieldBox.size.width;
    final fieldTop = fieldPosition.dy;

    final menuHeight = items.length * 42.0;
    final targetTop = openAbove
        ? (fieldTop - menuHeight).clamp(0.0, overlayBox.size.height)
        : fieldTop;

    final position = RelativeRect.fromLTRB(
      left,
      targetTop,
      overlayBox.size.width - left - width,
      overlayBox.size.height - targetTop,
    );

    final selected = await showMenu<T>(
      context: context,
      position: position,
      constraints: BoxConstraints(
        minWidth: width,
        maxWidth: width,
        maxHeight: overlayBox.size.height,
      ),
      items: items.map((item) {
        return PopupMenuItem<T>(
          value: item.value,
          height: 42,
          child: DefaultTextStyle.merge(
            style: TextStyle(
              fontSize: compact ? 12 : 14,
              color: AppColors.textPrimary,
            ),
            child: item.child,
          ),
        );
      }).toList(),
    );

    if (selected != null) {
      field.didChange(selected);
      onChanged?.call(selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fieldKey = GlobalKey();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null) ...[
          Text(
            label!.toUpperCase(),
            style: AppTextStyles.labelTiny().copyWith(
              fontSize: compact ? 10 : null,
              color: compact ? Colors.black87 : null,
            ),
          ),
          if (compact)
            const SizedBox(height: 4)
          else
            AppSpacing.gapVerticalXs,
        ],
        FormField<T>(
          initialValue: value,
          validator: validator,
          builder: (field) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  key: fieldKey,
                  borderRadius: AppRadius.borderRadiusInput,
                  onTap: () => _showDropdown(context, fieldKey, field),
                  child: InputDecorator(
                    isEmpty: field.value == null,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: AppColors.inputBackground,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: compact ? 12 : 16,
                        vertical: compact ? 5 : 14,
                      ),
                      errorText: field.errorText,
                      border: const OutlineInputBorder(
                        borderRadius: AppRadius.borderRadiusInput,
                        borderSide: BorderSide(color: AppColors.border),
                      ),
                      enabledBorder: const OutlineInputBorder(
                        borderRadius: AppRadius.borderRadiusInput,
                        borderSide: BorderSide(color: AppColors.border),
                      ),
                      focusedBorder: const OutlineInputBorder(
                        borderRadius: AppRadius.borderRadiusInput,
                        borderSide: BorderSide(color: AppColors.border),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            field.value == null
                                ? hintText ?? ''
                                : items
                                .firstWhere(
                                  (item) => item.value == field.value,
                            )
                                .child is Text
                                ? ((items.firstWhere(
                                  (item) => item.value == field.value,
                            ).child as Text).data ?? '')
                                : field.value.toString(),
                            style: AppTextStyles.body(
                              color: field.value == null
                                  ? AppColors.textMuted
                                  : AppColors.textPrimary,
                            ).copyWith(
                              fontSize: compact ? 11 : null,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: AppColors.textSecondary,
                          size: compact ? 18 : 24,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

