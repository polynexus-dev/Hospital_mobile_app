import 'package:flutter/material.dart';
import 'package:health192_patient/shared/theme/app_colors.dart';
import 'package:health192_patient/shared/theme/app_spacing.dart';
import 'package:health192_patient/shared/theme/app_text_styles.dart';
import 'package:health192_patient/shared/widgets/buttons/app_primary_button.dart';
import 'package:health192_patient/shared/widgets/buttons/app_secondary_button.dart';
import 'package:health192_patient/shared/widgets/buttons/app_text_button.dart';
import 'package:health192_patient/shared/widgets/cards/app_card.dart';
import 'package:health192_patient/shared/widgets/cards/appointment_card.dart';
import 'package:health192_patient/shared/widgets/cards/doctor_card.dart';
import 'package:health192_patient/shared/widgets/cards/info_card.dart';
import 'package:health192_patient/shared/widgets/cards/record_tile.dart';
import 'package:health192_patient/shared/widgets/feedback/empty_state.dart';
import 'package:health192_patient/shared/widgets/inputs/app_dropdown.dart';
import 'package:health192_patient/shared/widgets/inputs/app_otp_field.dart';
import 'package:health192_patient/shared/widgets/inputs/app_phone_field.dart';
import 'package:health192_patient/shared/widgets/inputs/app_search_bar.dart';
import 'package:health192_patient/shared/widgets/inputs/app_text_field.dart';
import 'package:health192_patient/shared/widgets/layout/safe_scaffold.dart';
import 'package:health192_patient/shared/widgets/layout/section_header.dart';
import 'package:health192_patient/shared/widgets/navigation/app_app_bar.dart';
import 'package:health192_patient/shared/widgets/navigation/app_segmented_tabs.dart';
import 'package:health192_patient/shared/widgets/status/app_badge.dart';
import 'package:health192_patient/shared/widgets/status/status_chip.dart';
import 'package:health192_patient/shared/widgets/status/verification_badge.dart';

class DesignSystemShowcasePage extends StatefulWidget {
  const DesignSystemShowcasePage({super.key});

  @override
  State<DesignSystemShowcasePage> createState() => _DesignSystemShowcasePageState();
}

class _DesignSystemShowcasePageState extends State<DesignSystemShowcasePage> {
  String _selectedSegment = 'portal';

  @override
  Widget build(BuildContext context) {
    return SafeScaffold(
      appBar: const AppAppBar(
        title: 'Design System Showcase',
        showBack: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AppBadge(label: 'Patient & Clinical Access'),
            AppSpacing.gapVerticalMd,

            Text('Header Badge & Segmented Tabs', style: AppTextStyles.h2()),
            AppSpacing.gapVerticalSm,

            AppSegmentedTabs<String>(
              selectedValue: _selectedSegment,
              items: const [
                AppSegmentTabItem(value: 'portal', label: 'Patient Portal', icon: Icons.person_rounded),
                AppSegmentTabItem(value: 'staff', label: 'Doctor & Staff', icon: Icons.work_rounded),
              ],
              onTabSelected: (val) => setState(() => _selectedSegment = val),
            ),
            AppSpacing.gapVerticalXl,

            const SectionHeader(title: 'Color Palette Tokens'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildColorChip('Primary', AppColors.primary),
                _buildColorChip('Primary Dark', AppColors.primaryDark),
                _buildColorChip('Accent Text', AppColors.primaryAccentText),
                _buildColorChip('Background', AppColors.background),
                _buildColorChip('Surface', AppColors.surface),
                _buildColorChip('Success', AppColors.success),
                _buildColorChip('Warning', AppColors.warning),
                _buildColorChip('Error', AppColors.error),
                _buildColorChip('Info', AppColors.info),
              ],
            ),
            AppSpacing.gapVerticalXl,

            const SectionHeader(title: 'Typography Scale'),
            Text('H1 Headline Title', style: AppTextStyles.h1()),
            Text('H2 Section Title', style: AppTextStyles.h2()),
            Text('H3 Card Title', style: AppTextStyles.h3()),
            Text('Body Regular Text Example', style: AppTextStyles.body()),
            Text('LABEL TINY UPPERCASE', style: AppTextStyles.labelTiny()),
            AppSpacing.gapVerticalXl,

            const SectionHeader(title: 'Buttons & Micro-Interactions'),
            AppPrimaryButton(
              label: 'Sign in to dashboard',
              onPressed: () {},
            ),
            AppSpacing.gapVerticalSm,
            AppSecondaryButton(
              label: 'Secondary Action',
              onPressed: () {},
            ),
            AppSpacing.gapVerticalSm,
            AppTextButton(
              label: 'Forgot password?',
              onPressed: () {},
            ),
            AppSpacing.gapVerticalXl,

            const SectionHeader(title: 'Inputs & Forms'),
            const AppTextField(
              label: 'EMAIL ADDRESS',
              hintText: 'e.g. name@domain.com',
              prefixIcon: Icon(Icons.email_outlined),
            ),
            AppSpacing.gapVerticalSm,
            const AppPhoneField(),
            AppSpacing.gapVerticalSm,
            Text('ENTER 6-DIGIT OTP', style: AppTextStyles.labelTiny()),
            AppSpacing.gapVerticalXs,
            AppOtpField(onCompleted: (otp) {}),
            AppSpacing.gapVerticalSm,
            const AppSearchBar(),
            AppSpacing.gapVerticalSm,
            AppDropdown<String>(
              label: 'GENDER',
              value: 'male',
              items: const [
                DropdownMenuItem(value: 'male', child: Text('Male')),
                DropdownMenuItem(value: 'female', child: Text('Female')),
                DropdownMenuItem(value: 'other', child: Text('Other')),
              ],
              onChanged: (v) {},
            ),
            AppSpacing.gapVerticalXl,

            const SectionHeader(title: 'Badges & Status Chips'),
            const Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                StatusChip(label: 'UPCOMING', type: AppStatusType.info),
                StatusChip(label: 'COMPLETED', type: AppStatusType.success),
                StatusChip(label: 'CANCELLED', type: AppStatusType.error),
                StatusChip(label: 'PENDING', type: AppStatusType.warning),
                VerificationBadge(isVerified: true),
                VerificationBadge(isVerified: false),
              ],
            ),
            AppSpacing.gapVerticalXl,

            const SectionHeader(title: 'Cards & Record Views'),
            const InfoCard(
              title: 'Your Health & Wellness',
              description: 'Access medical records, appointments, test results in one place.',
            ),
            AppSpacing.gapVerticalSm,
            const AppointmentCard(
              doctorName: 'Dr. Sarah Jenkins',
              department: 'Cardiology',
              date: 'Thu, 15 Oct 2026',
              time: '10:30 AM',
              status: 'upcoming',
            ),
            AppSpacing.gapVerticalSm,
            DoctorCard(
              name: 'Dr. Rajesh Sharma',
              qualification: 'MBBS, MD',
              department: 'Neurology',
              experience: '12 yrs',
              onBook: () {},
            ),
            AppSpacing.gapVerticalSm,
            const RecordTile(
              title: 'Blood Count Lab Report',
              subtitle: 'Pathology Lab',
              date: '2026-09-28',
            ),
            AppSpacing.gapVerticalXl,

            const SectionHeader(title: 'Empty State'),
            const AppCard(
              child: EmptyState(
                title: 'No upcoming appointments',
                subtitle: 'Book an appointment with a top specialist today.',
              ),
            ),
            AppSpacing.gapVerticalXxl,
          ],
        ),
      ),
    );
  }

  Widget _buildColorChip(String name, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        name,
        style: TextStyle(
          color: color.computeLuminance() > 0.5 ? Colors.black : Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
