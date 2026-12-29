import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:health192_patient/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:health192_patient/features/auth/presentation/bloc/auth_event.dart';
import 'package:health192_patient/features/auth/presentation/bloc/auth_state.dart';
import 'package:health192_patient/shared/theme/app_colors.dart';
import 'package:health192_patient/shared/theme/app_radius.dart';
import 'package:health192_patient/shared/theme/app_text_styles.dart';
import 'package:health192_patient/shared/widgets/buttons/app_primary_button.dart';
import 'package:health192_patient/shared/widgets/feedback/app_snackbar.dart';
import 'package:health192_patient/shared/widgets/inputs/app_date_picker_field.dart';
import 'package:health192_patient/shared/widgets/inputs/app_dropdown.dart';
import 'package:health192_patient/shared/widgets/inputs/app_text_field.dart';
import 'package:health192_patient/shared/widgets/layout/safe_scaffold.dart';
import 'package:health192_patient/shared/widgets/navigation/app_app_bar.dart';

class CompleteProfilePage extends StatefulWidget {
  const CompleteProfilePage({super.key});

  @override
  State<CompleteProfilePage> createState() => _CompleteProfilePageState();
}

class _CompleteProfilePageState extends State<CompleteProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _alternateMobileController = TextEditingController();
  final TextEditingController _guardianNameController = TextEditingController();
  final TextEditingController _guardianPhoneController = TextEditingController();

  DateTime? _selectedDob;
  String _gender = 'male';
  final String _guardianRelation = 'Parent';
  bool _isMinor = false;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _alternateMobileController.dispose();
    _guardianNameController.dispose();
    _guardianPhoneController.dispose();
    super.dispose();
  }

  void _onDateOfBirthSelected(DateTime date) {
    setState(() {
      _selectedDob = date;
      final age = DateTime.now().year - date.year;
      _isMinor = age < 18;
    });
  }

  void _onSaveProfile() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_selectedDob == null) {
      AppSnackBar.showError(context, 'Please select your Date of Birth');
      return;
    }

    if (_isMinor) {
      if (_guardianNameController.text.trim().isEmpty ||
          _guardianPhoneController.text.trim().isEmpty) {
        AppSnackBar.showError(context, 'Guardian details are required for minors');
        return;
      }
    }

    final data = <String, dynamic>{
      'first_name': _firstNameController.text.trim(),
      'last_name': _lastNameController.text.trim(),
      'date_of_birth': _selectedDob!.toIso8601String().substring(0, 10),
      'gender': _gender,
      'email': _emailController.text.trim(),
      'alternate_mobile': _alternateMobileController.text.trim(),
      if (_isMinor) ...{
        'attendant_name': _guardianNameController.text.trim(),
        'attendant_phone': _guardianPhoneController.text.trim(),
        'attendant_relation': _guardianRelation,
        'guardian_consent_recorded': true,
      },
    };

    context.read<AuthBloc>().add(AuthCompleteProfileRequested(data));
  }

  @override
  Widget build(BuildContext context) {
    return SafeScaffold(
      appBar: const AppAppBar(title: 'Complete Profile', showBack: false),
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthFailureState) {
            AppSnackBar.showError(context, state.message);
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Personal Details', style: AppTextStyles.h2()),
                const SizedBox(height: 6),
                Text(
                  'Please provide your details as per official medical records.',
                  style: AppTextStyles.bodySmall(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 20),
                AppTextField(
                  label: 'FIRST NAME',
                  controller: _firstNameController,
                  hintText: 'Enter first name',
                  validator: (v) => v?.trim().isEmpty == true ? 'Required' : null,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'LAST NAME',
                  controller: _lastNameController,
                  hintText: 'Enter last name',
                  validator: (v) => v?.trim().isEmpty == true ? 'Required' : null,
                ),
                const SizedBox(height: 16),
                AppDatePickerField(
                  label: 'DATE OF BIRTH',
                  selectedDate: _selectedDob,
                  onDateSelected: _onDateOfBirthSelected,
                ),
                const SizedBox(height: 16),
                AppDropdown<String>(
                  label: 'GENDER',
                  value: _gender,
                  items: const [
                    DropdownMenuItem(value: 'male', child: Text('Male')),
                    DropdownMenuItem(value: 'female', child: Text('Female')),
                    DropdownMenuItem(value: 'other', child: Text('Other')),
                  ],
                  onChanged: (v) => setState(() => _gender = v ?? 'male'),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'EMAIL ADDRESS',
                  controller: _emailController,
                  hintText: 'name@example.com',
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'ALTERNATE MOBILE',
                  controller: _alternateMobileController,
                  hintText: '10-digit mobile number',
                  keyboardType: TextInputType.phone,
                ),
                if (_isMinor) ...[
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.warningLight,
                      borderRadius: AppRadius.borderRadiusCardSmall,
                      border: Border.all(color: AppColors.warning, width: 1),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.shield_outlined, color: AppColors.warning),
                            const SizedBox(width: 8),
                            Text(
                              'Parent / Lawful Guardian Details (Required)',
                              style: AppTextStyles.bodyMedium(color: AppColors.warning)
                                  .copyWith(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        AppTextField(
                          label: 'GUARDIAN FULL NAME',
                          controller: _guardianNameController,
                          hintText: 'Parent / Guardian name',
                        ),
                        const SizedBox(height: 12),
                        AppTextField(
                          label: 'GUARDIAN PHONE',
                          controller: _guardianPhoneController,
                          hintText: 'Guardian 10-digit mobile',
                          keyboardType: TextInputType.phone,
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 32),
                BlocBuilder<AuthBloc, AuthState>(
                  builder: (context, state) {
                    return AppPrimaryButton(
                      label: 'Save Profile & Continue',
                      isLoading: state is AuthLoading,
                      onPressed: _onSaveProfile,
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
