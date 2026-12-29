import 'package:flutter/material.dart';
import 'package:health192_patient/shared/theme/app_colors.dart';
import 'package:health192_patient/shared/theme/app_radius.dart';
import 'package:health192_patient/shared/theme/app_text_styles.dart';

class AppSegmentedTabs<T> extends StatelessWidget {
  final T selectedValue;
  final List<AppSegmentTabItem<T>> items;
  final ValueChanged<T> onTabSelected;

  const AppSegmentedTabs({
    super.key,
    required this.selectedValue,
    required this.items,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: AppRadius.borderRadiusInput,
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: Row(
        children: items.map((item) {
          final isSelected = item.value == selectedValue;
          return Expanded(
            child: GestureDetector(
              onTap: () => onTabSelected(item.value),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.white : Colors.transparent,
                  borderRadius: AppRadius.borderRadiusInput,
                  boxShadow: isSelected
                      ? [
                          const BoxShadow(
                            color: Color(0x0A000000),
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          )
                        ]
                      : [],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (item.icon != null) ...[
                      Icon(
                        item.icon,
                        size: 16,
                        color: isSelected ? AppColors.primaryDark : AppColors.textSecondary,
                      ),
                      const SizedBox(width: 6),
                    ],
                    Flexible(
                      child: Text(
                        item.label,
                        style: AppTextStyles.bodyMedium(
                          color: isSelected ? AppColors.primaryDark : AppColors.textSecondary,
                        ).copyWith(
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class AppSegmentTabItem<T> {
  final T value;
  final String label;
  final IconData? icon;

  const AppSegmentTabItem({
    required this.value,
    required this.label,
    this.icon,
  });
}
