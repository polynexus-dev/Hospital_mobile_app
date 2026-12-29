import 'package:flutter/material.dart';
import 'package:health192_patient/features/profile/domain/entities/family_member.dart';
import 'package:health192_patient/shared/theme/app_colors.dart';
import 'package:health192_patient/shared/theme/app_text_styles.dart';

class FamilyMemberSwitcher extends StatelessWidget {
  final String selectedName;
  final List<FamilyMember> familyMembers;
  final ValueChanged<String> onSelected;

  const FamilyMemberSwitcher({
    super.key,
    required this.selectedName,
    required this.familyMembers,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.gradientStart,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.person_pin_rounded, size: 16, color: AppColors.primary),
          const SizedBox(width: 6),
          Text(
            'Booking for: ',
            style: AppTextStyles.bodySmall(color: AppColors.textSecondary),
          ),
          DropdownButton<String>(
            value: selectedName,
            isDense: true,
            underline: const SizedBox(),
            icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: AppColors.primary),
            items: [
              const DropdownMenuItem(value: 'Self', child: Text('Self')),
              ...familyMembers.map((m) => DropdownMenuItem(value: m.fullName, child: Text(m.fullName))),
            ],
            onChanged: (val) {
              if (val != null) onSelected(val);
            },
            style: AppTextStyles.bodyMedium(color: AppColors.primaryDark),
          ),
        ],
      ),
    );
  }
}
