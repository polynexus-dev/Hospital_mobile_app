
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:health192_patient/features/profile/domain/entities/family_member.dart';
import 'package:health192_patient/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:health192_patient/features/profile/presentation/bloc/profile_event.dart';
import 'package:health192_patient/shared/theme/app_colors.dart';
import 'package:health192_patient/shared/theme/app_radius.dart';
import 'package:health192_patient/shared/theme/app_text_styles.dart';
import 'package:health192_patient/shared/widgets/buttons/app_primary_button.dart';
import 'package:health192_patient/shared/widgets/feedback/app_bottom_sheet.dart';
import 'package:health192_patient/shared/widgets/feedback/app_snackbar.dart';
import 'package:health192_patient/shared/widgets/inputs/app_date_picker_field.dart';
import 'package:health192_patient/shared/widgets/inputs/app_dropdown.dart';
import 'package:health192_patient/shared/widgets/inputs/app_text_field.dart';

class AddEditFamilyMemberSheet extends StatefulWidget {
  final FamilyMember? member;

  const AddEditFamilyMemberSheet({
    super.key,
    this.member,
  });

  static Future<void> show(
      BuildContext context, {
        FamilyMember? member,
      }) {
    return AppBottomSheet.show(
      context,
      title: member == null
          ? 'Add Family Member'
          : 'Edit Family Member',
      compact: true,
      child: AddEditFamilyMemberSheet(member: member),
    );
  }

  @override
  State<AddEditFamilyMemberSheet> createState() =>
      _AddEditFamilyMemberSheetState();
}

class _AddEditFamilyMemberSheetState
    extends State<AddEditFamilyMemberSheet> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _firstNameController;
  late TextEditingController _lastNameController;
  late TextEditingController _mobileController;
  late TextEditingController _emailController;
  late TextEditingController _nationalIdController;
  late TextEditingController _insuranceProviderController;
  late TextEditingController _insurancePolicyController;
  late TextEditingController _guardianNameController;
  late TextEditingController _guardianPhoneController;

  DateTime? _selectedDob;
  late TextEditingController _genderController;
  String? _relation;
  bool _isMinor = false;

  @override
  void initState() {
    super.initState();

    final m = widget.member;

    _firstNameController =
        TextEditingController(text: m?.firstName ?? '');
    _lastNameController =
        TextEditingController(text: m?.lastName ?? '');
    _mobileController =
        TextEditingController(text: m?.mobile ?? '');
    _emailController =
        TextEditingController(text: m?.email ?? '');
    _nationalIdController =
        TextEditingController(text: m?.nationalIdNumber ?? '');
    _insuranceProviderController =
        TextEditingController(text: m?.insuranceProvider ?? '');
    _insurancePolicyController =
        TextEditingController(text: m?.insurancePolicyNumber ?? '');
    _guardianNameController =
        TextEditingController(text: m?.attendantName ?? '');
    _guardianPhoneController =
        TextEditingController(text: m?.attendantPhone ?? '');
    _genderController =
        TextEditingController(text: m?.gender ?? '');

    if (m?.dateOfBirth != null && m!.dateOfBirth.isNotEmpty) {
      _selectedDob = DateTime.tryParse(m.dateOfBirth);
      if (_selectedDob != null) {
        _isMinor = m.isMinor;
      }
    }



    if (m?.relationshipToGuardian != null &&
        m!.relationshipToGuardian!.isNotEmpty) {
      _relation = m.relationshipToGuardian;
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    _nationalIdController.dispose();
    _insuranceProviderController.dispose();
    _insurancePolicyController.dispose();
    _guardianNameController.dispose();
    _guardianPhoneController.dispose();
    _genderController.dispose();
    super.dispose();
  }

  void _onDateOfBirthSelected(DateTime date) {
    setState(() {
      _selectedDob = date;

      final age = DateTime.now().year - date.year;
      _isMinor = age < 18;
    });
  }

  void _onSave() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (_selectedDob == null) {
      AppSnackBar.showError(
        context,
        'Please select Date of Birth',
      );
      return;
    }

    if (_relation == null || _relation!.isEmpty) {
      AppSnackBar.showError(
        context,
        'Please select Relationship',
      );
      return;
    }

    if (_isMinor) {
      if (_guardianNameController.text.trim().isEmpty ||
          _guardianPhoneController.text.trim().isEmpty) {
        AppSnackBar.showError(
          context,
          'Guardian details required for minor',
        );
        return;
      }
    }

    final data = <String, dynamic>{
      'first_name': _firstNameController.text.trim(),
      'last_name': _lastNameController.text.trim(),
      'date_of_birth':
      _selectedDob!.toIso8601String().substring(0, 10),
      'gender': _genderController.text.trim(),
      'mobile': _mobileController.text.trim(),
      'email': _emailController.text.trim(),
      'national_id_type': 'Aadhaar',
      'national_id_number': _nationalIdController.text.trim(),
      'insurance_provider':
      _insuranceProviderController.text.trim(),
      'insurance_policy_number':
      _insurancePolicyController.text.trim(),
      'relationship_to_guardian': _relation,
      'preferred_language': 'en',
      'blood_group': 'o_positive',
      if (_isMinor) ...{
        'attendant_name': _guardianNameController.text.trim(),
        'attendant_phone': _guardianPhoneController.text.trim(),
        'attendant_relation': 'Father',
        'guardian_consent_recorded': true,
      },
    };

    if (widget.member == null) {
      context.read<ProfileBloc>().add(
        FamilyMemberAddRequested(data),
      );
    } else {
      context.read<ProfileBloc>().add(
        FamilyMemberUpdateRequested(
          id: widget.member!.id,
          data: data,
        ),
      );
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppTextField(
              label: 'FIRST NAME',
              controller: _firstNameController,
              compact: true,
              validator: (v) =>
              v?.trim().isEmpty == true ? 'Required' : null,
            ),
            const SizedBox(height: 7),
            AppTextField(
              label: 'LAST NAME',
              controller: _lastNameController,
              compact: true,
              validator: (v) =>
              v?.trim().isEmpty == true ? 'Required' : null,
            ),
            const SizedBox(height: 7),
            AppDatePickerField(
              label: 'DATE OF BIRTH',
              selectedDate: _selectedDob,
              onDateSelected: _onDateOfBirthSelected,
              compact: true,
            ),
            const SizedBox(height: 7),
            AppTextField(
              label: 'GENDER',
              controller: _genderController,
              hintText: 'Enter Gender',
              compact: true,
              validator: (v) =>
              v?.trim().isEmpty == true ? 'Required' : null,
            ),
            const SizedBox(height: 7),
            AppDropdown<String>(
              label: 'RELATIONSHIP',
              value: _relation,
              hintText: 'Select',
              compact: true,
              items: const [
                DropdownMenuItem(
                  value: 'Son',
                  child: Text('Son'),
                ),
                DropdownMenuItem(
                  value: 'Daughter',
                  child: Text('Daughter'),
                ),
                DropdownMenuItem(
                  value: 'Spouse',
                  child: Text('Spouse'),
                ),
                DropdownMenuItem(
                  value: 'Parent',
                  child: Text('Parent'),
                ),
                DropdownMenuItem(
                  value: 'Sibling',
                  child: Text('Sibling'),
                ),
              ],
              validator: (value) =>
              value == null ? 'Please select Relationship' : null,
              onChanged: (v) {
                setState(() {
                  _relation = v;
                });

                FocusScope.of(context).unfocus();
              },
            ),
            const SizedBox(height: 7),
            AppTextField(
              label: 'MOBILE NUMBER',
              controller: _mobileController,
              keyboardType: TextInputType.phone,
              compact: true,
              validator: (v) =>
              v?.trim().isEmpty == true ? 'Required' : null,
            ),
            const SizedBox(height: 7),
            AppTextField(
              label: 'NATIONAL ID / AADHAAR',
              controller: _nationalIdController,
              hintText: '9876-5432-1098',
              compact: true,
            ),
            if (_isMinor) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.warningLight,
                  borderRadius: AppRadius.borderRadiusCardSmall,
                  border: Border.all(
                    color: AppColors.warning,
                    width: 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Parent / Lawful Guardian Info (Minor Check DPDP §9)',
                      style: AppTextStyles.bodySmall(
                        color: AppColors.warning,
                      ).copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 6),
                    AppTextField(
                      label: 'GUARDIAN NAME',
                      controller: _guardianNameController,
                      compact: true,
                    ),
                    const SizedBox(height: 6),
                    AppTextField(
                      label: 'GUARDIAN PHONE',
                      controller: _guardianPhoneController,
                      keyboardType: TextInputType.phone,
                      compact: true,
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),
            AppPrimaryButton(
              label: widget.member == null
                  ? 'Add Family Member'
                  : 'Save Changes',
              height: 42,
              fontSize: 12,
              trailingIconSize: 15,
              onPressed: _onSave,
            ),
          ],
        ),
      ),
    );
  }
}

