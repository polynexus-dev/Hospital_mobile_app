import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:health192_patient/features/profile/domain/entities/family_member.dart';
import 'package:health192_patient/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:health192_patient/features/profile/presentation/bloc/profile_event.dart';
import 'package:health192_patient/features/profile/presentation/bloc/profile_state.dart';
import 'package:health192_patient/features/profile/presentation/pages/family_members_page.dart';
import 'package:health192_patient/shared/theme/app_colors.dart';
import 'package:health192_patient/shared/widgets/layout/safe_scaffold.dart';
import 'package:health192_patient/shared/widgets/navigation/app_app_bar.dart';

class AddFamilyMembersPage extends StatefulWidget {
  final FamilyMember? member;

  // False when opened from the list, which only needs this page to close.
  final bool openListAfterSave;

  const AddFamilyMembersPage({
    super.key,
    this.member,
    this.openListAfterSave = true,
  });

  @override
  State<AddFamilyMembersPage> createState() =>
      _AddFamilyMembersPageState();
}

class _AddFamilyMembersPageState extends State<AddFamilyMembersPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _firstNameController;
  late final TextEditingController _lastNameController;
  late final TextEditingController _fullNameController;
  late final TextEditingController _mobileController;
  late final TextEditingController _alternateMobileController;
  late final TextEditingController _whatsappController;
  late final TextEditingController _emailController;
  late final TextEditingController _genderController;
  late final TextEditingController _dobController;

  late final TextEditingController _addressController;
  late final TextEditingController _cityController;
  late final TextEditingController _countryController;
  late final TextEditingController _stateController;
  late final TextEditingController _districtController;
  late final TextEditingController _subDistrictController;
  late final TextEditingController _villageOrAreaController;
  late final TextEditingController _pincodeController;

  late final TextEditingController _nationalityController;
  late final TextEditingController _nationalIdTypeController;
  late final TextEditingController _nationalIdNumberController;
  late final TextEditingController _insuranceProviderController;
  late final TextEditingController _insurancePolicyNameController;
  late final TextEditingController _insurancePolicyController;

  late final TextEditingController _guardianNameController;
  late final TextEditingController _guardianPhoneController;

  String _bloodGroup = '';
  String? _relationship;
  bool _isMinor = false;
  bool _isSaving = false;
  bool _isEditing = false;

  static const List<String> _bloodGroupOptions = [
    '',
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
    'O+',
    'O-',
  ];

  static const Map<String, String> _bloodGroupDisplayToApi = {
    'A+': 'a_positive',
    'A-': 'a_negative',
    'B+': 'b_positive',
    'B-': 'b_negative',
    'AB+': 'ab_positive',
    'AB-': 'ab_negative',
    'O+': 'o_positive',
    'O-': 'o_negative',
  };

  static const Map<String, String> _bloodGroupApiToDisplay = {
    'a_positive': 'A+',
    'a_negative': 'A-',
    'b_positive': 'B+',
    'b_negative': 'B-',
    'ab_positive': 'AB+',
    'ab_negative': 'AB-',
    'o_positive': 'O+',
    'o_negative': 'O-',
  };

  @override
  void initState() {
    super.initState();

    final member = widget.member;

    _firstNameController =
        TextEditingController(text: member?.firstName ?? '');
    _lastNameController =
        TextEditingController(text: member?.lastName ?? '');
    _fullNameController =
        TextEditingController(text: member?.fullName ?? '');
    _mobileController =
        TextEditingController(text: member?.mobile ?? '');
    _alternateMobileController =
        TextEditingController(text: member?.alternateMobile ?? '');
    _whatsappController =
        TextEditingController(text: member?.whatsapp ?? '');
    _emailController =
           TextEditingController(text: member?.email ?? '');
    _genderController = TextEditingController(
      text: member?.gender ?? '',
    );

    _dobController = TextEditingController();

    _addressController = TextEditingController(text: member?.address ?? '');
    _cityController =
        TextEditingController(text: member?.city ?? '');
    _countryController =
        TextEditingController(text: member?.country ?? 'India');
    _stateController =
        TextEditingController(text: member?.state ?? '');
    _districtController =
        TextEditingController(text: member?.district ?? '');
    _subDistrictController =
        TextEditingController(text: member?.subDistrict ?? '');
    _villageOrAreaController =
        TextEditingController(text: member?.villageOrArea ?? '');
    _pincodeController =
        TextEditingController(text: member?.pincode ?? '');

    _nationalityController =
        TextEditingController(text: member?.nationality ?? '');
    _nationalIdTypeController =
        TextEditingController(text: member?.nationalIdType ?? '');
    _nationalIdNumberController =
        TextEditingController(text: member?.nationalIdNumber ?? '');
    _insuranceProviderController =
        TextEditingController(text: member?.insuranceProvider ?? '');
    _insurancePolicyNameController =
        TextEditingController(text: member?.insurancePolicyName ?? '');
    _insurancePolicyController =
        TextEditingController(text: member?.insurancePolicyNumber ?? '');

    _guardianNameController =
        TextEditingController(text: member?.attendantName ?? '');
    _guardianPhoneController =
        TextEditingController(text: member?.attendantPhone ?? '');

    if (member != null) {
      final dob = DateTime.tryParse(member.dateOfBirth);
      _dobController.text =
          dob?.toIso8601String().substring(0, 10) ?? member.dateOfBirth;
      _genderController.text = member.gender;
      _relationship = member.relationshipToGuardian;
      final bloodGroupValue = member.bloodGroup?.trim().toLowerCase() ?? '';
      _bloodGroup =
          _bloodGroupApiToDisplay[bloodGroupValue] ?? (member.bloodGroup ?? '');
      _isMinor = member.isMinor;
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _fullNameController.dispose();
    _mobileController.dispose();
    _alternateMobileController.dispose();
    _whatsappController.dispose();
    _emailController.dispose();
    _genderController.dispose();
    _dobController.dispose();

    _addressController.dispose();
    _cityController.dispose();
    _countryController.dispose();
    _stateController.dispose();
    _districtController.dispose();
    _subDistrictController.dispose();
    _villageOrAreaController.dispose();
    _pincodeController.dispose();

    _nationalityController.dispose();
    _nationalIdTypeController.dispose();
    _nationalIdNumberController.dispose();
    _insuranceProviderController.dispose();
    _insurancePolicyNameController.dispose();
    _insurancePolicyController.dispose();

    _guardianNameController.dispose();
    _guardianPhoneController.dispose();
    super.dispose();
  }

  // Returns null unless the text is a real date written as YYYY-MM-DD.
  DateTime? _parseDob(String value) {
    final text = value.trim();
    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(text)) return null;

    final date = DateTime.tryParse(text);
    // tryParse rolls 2020-02-31 over to March, so compare it back.
    if (date == null || date.toIso8601String().substring(0, 10) != text) {
      return null;
    }
    if (date.year < 1900 || date.isAfter(DateTime.now())) return null;
    return date;
  }

  void _onDobChanged(String value) {
    final dob = _parseDob(value);
    var isMinor = false;

    if (dob != null) {
      final today = DateTime.now();
      var age = today.year - dob.year;
      if (today.month < dob.month ||
          (today.month == dob.month && today.day < dob.day)) {
        age--;
      }
      isMinor = age < 18;
    }

    setState(() => _isMinor = isMinor);
  }

  void _saveFamilyMember() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      _showMessage(
        'Please fill First Name, Last Name, Date of Birth (YYYY-MM-DD) and Mobile',
      );
      return;
    }

    if (_isMinor &&
        (_guardianNameController.text.trim().isEmpty ||
            _guardianPhoneController.text.trim().isEmpty)) {
      _showMessage('Guardian details are required for a minor');
      return;
    }

    final data = <String, dynamic>{
      'first_name': _firstNameController.text.trim(),
      'last_name': _lastNameController.text.trim(),
      // Full Name is typed by the user; only if left blank, build it for the API.
      'full_name': _fullNameController.text.trim().isNotEmpty
          ? _fullNameController.text.trim()
          : '${_firstNameController.text.trim()} ${_lastNameController.text.trim()}'
          .trim(),
      'date_of_birth': _dobController.text.trim(),
      'gender': _genderController.text.trim(),
      if (_bloodGroup.isNotEmpty)
        'blood_group': _bloodGroupDisplayToApi[_bloodGroup] ?? _bloodGroup,
      'mobile': _mobileController.text.trim(),
      'alternate_mobile': _alternateMobileController.text.trim(),
      'whatsapp': _whatsappController.text.trim(),
      'email': _emailController.text.trim(),
      'address': _addressController.text.trim(),
      'city': _cityController.text.trim(),
      'country': _countryController.text.trim().toLowerCase() == 'india'
          ? 'IN'
          : _countryController.text.trim(),
      'state': _stateController.text.trim(),
      'district': _districtController.text.trim(),
      'sub_district': _subDistrictController.text.trim(),
      'village_or_area': _villageOrAreaController.text.trim(),
      'pincode': _pincodeController.text.trim(),
      'national_id_type': _nationalIdTypeController.text.trim(),
      'national_id_number': _nationalIdNumberController.text.trim(),
      'nationality': _nationalityController.text.trim(),
      'insurance_provider': _insuranceProviderController.text.trim(),
      'insurance_policy_name': _insurancePolicyNameController.text.trim(),
      'insurance_policy_number': _insurancePolicyController.text.trim(),
      'relationship_to_guardian': _relationship,
      'preferred_language': widget.member?.preferredLanguage ?? 'en',
      if (_isMinor) ...{
        'attendant_name': _guardianNameController.text.trim(),
        'attendant_phone': _guardianPhoneController.text.trim(),
        'attendant_relation': 'Father',
        'guardian_consent_recorded': true,
      },
    };

    // Do not send empty optional fields: choice/email fields reject '' with a 400.
    data.removeWhere(
          (key, value) => value == null || (value is String && value.isEmpty),
    );

    setState(() => _isSaving = true);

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
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    bool readOnly = false,
    ValueChanged<String>? onChanged,
    String? hintText,
    bool isRequired = false,
    int minLines = 1,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: label),
              if (isRequired)
                const TextSpan(
                  text: ' *',
                  style: TextStyle(color: Colors.red),
                ),
            ],
          ),
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: maxLines > 1 ? TextInputType.multiline : keyboardType,
          minLines: minLines,
          maxLines: maxLines,
          validator: validator,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          enabled: _isEditing && !readOnly,
          onChanged: onChanged,
          style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
          decoration: InputDecoration(
            hintText: hintText ??
                (label == 'National ID Number'
                    ? 'Enter National ID No'
                    : 'Enter $label'),
            errorMaxLines: 2,
            hintMaxLines: 1,
            hintStyle: TextStyle(
              fontSize: const [
                'National ID Type',
                'National ID Number',
                'Alternate Mobile',
              ].contains(label)
                  ? 10
                  : 12,
              color: AppColors.textMuted,
            ),
            filled: true,
            fillColor: _isEditing && !readOnly
                ? AppColors.surface
                : AppColors.background,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12, vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.primary),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown<T>({
    required String label,
    required T? value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<T>(
          value: value,
          isExpanded: true,
          menuMaxHeight: 240,
          style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
          items: items,
          onChanged: _isEditing ? onChanged : null,
          decoration: InputDecoration(
            filled: true,
            fillColor: _isEditing ? AppColors.surface : AppColors.background,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.primary),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTwoFields(Widget first, Widget second) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: first),
        const SizedBox(width: 12),
        Expanded(child: second),
      ],
    );
  }

  Widget _buildSection({
    required String title,
    required List<Widget> children,
    bool showRequiredNote = false,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (showRequiredNote)
                  const Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '* ',
                          style: TextStyle(color: Colors.red),
                        ),
                        TextSpan(
                          text: 'Required fields',
                          style: TextStyle(color: Colors.red),
                        ),
                      ],
                    ),
                    style: TextStyle(fontSize: 12),
                  ),
              ],
            ),
          ),
          ...children,
        ],
      ),
    );
  }

  Widget _gap() => const SizedBox(height: 12);

  Widget _buildBloodGroupField() {
    return _buildDropdown<String>(
      label: 'Blood Group',
      value: _bloodGroupOptions.contains(_bloodGroup) ? _bloodGroup : '',
      items: _bloodGroupOptions.map((group) {
        return DropdownMenuItem<String>(
          value: group,
          child: Text(group.isEmpty ? 'Select Blood Group' : group),
        );
      }).toList(),
      onChanged: (value) {
        setState(() => _bloodGroup = value ?? '');
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProfileBloc, ProfileState>(
      listener: (context, state) {
        // Only the page that started the save should react to its result.
        if (!_isSaving) return;

        if (state is ProfileActionSuccess) {
          setState(() {
            _isSaving = false;
            _isEditing = false;
          });
          _showMessage(state.message);

          // Leave after adding, so the same member cannot be saved twice.
          if (widget.member == null) {
            if (widget.openListAfterSave) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => const FamilyMembersPage(),
                ),
              );
            } else {
              Navigator.pop(context);
            }
          }
        } else if (state is ProfileFailureState) {
          setState(() => _isSaving = false);
          _showMessage(state.message);
        }
      },
      child: SafeScaffold(
        appBar: AppAppBar(
          title: widget.member == null
              ? 'Add Family Member'
              : 'Edit Family Member',
          titleSpacing: 8,
        ),
        body: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      _buildSection(
                        title: 'Personal Information',
                        showRequiredNote: true,
                        children: [
                          _buildTwoFields(
                            _buildField(
                              label: 'First Name',
                              controller: _firstNameController,
                              isRequired: true,
                              validator: (value) =>
                              value?.trim().isEmpty == true
                                  ? 'Required'
                                  : null,
                            ),
                            _buildField(
                              label: 'Last Name',
                              controller: _lastNameController,
                              isRequired: true,
                              validator: (value) =>
                              value?.trim().isEmpty == true
                                  ? 'Required'
                                  : null,
                            ),
                          ),
                          _gap(),
                          _buildField(
                            label: 'Full Name',
                            controller: _fullNameController,
                          ),
                          _gap(),
                          _buildTwoFields(
                            _buildField(
                              label: 'Date of Birth',
                              controller: _dobController,
                              isRequired: true,
                              keyboardType: TextInputType.datetime,
                              hintText: 'YYYY-MM-DD',
                              onChanged: _onDobChanged,
                              validator: (value) {
                                final text = value?.trim() ?? '';
                                if (text.isEmpty) return 'Required';
                                return _parseDob(text) == null
                                    ? 'Use YYYY-MM-DD'
                                    : null;
                              },
                            ),
                            _buildField(
                              label: 'Gender',
                              controller: _genderController,
                            ),
                          ),
                          _gap(),
                          _buildBloodGroupField(),
                        ],
                      ),
                      _buildSection(
                        title: 'Contact Information',
                        children: [
                          _buildField(
                            label: 'Email',
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                          ),
                          _gap(),
                          _buildTwoFields(
                            _buildField(
                              label: 'Mobile',
                              controller: _mobileController,
                              isRequired: true,
                              keyboardType: TextInputType.phone,
                              validator: (value) =>
                              value?.trim().isEmpty == true
                                  ? 'Required'
                                  : null,
                            ),
                            _buildField(
                              label: 'Alternate Mobile',
                              controller: _alternateMobileController,
                              keyboardType: TextInputType.phone,
                            ),
                          ),
                          _gap(),
                          _buildField(
                            label: 'WhatsApp',
                            controller: _whatsappController,
                            keyboardType: TextInputType.phone,
                          ),
                        ],
                      ),
                      _buildSection(
                        title: 'Address',
                        children: [
                          _buildField(
                            label: 'Address',
                            controller: _addressController,
                            minLines: 3,
                            maxLines: 5,
                          ),
                          _gap(),
                          _buildTwoFields(
                            _buildField(
                              label: 'City',
                              controller: _cityController,
                            ),
                            _buildField(
                              label: 'Country',
                              controller: _countryController,
                            ),
                          ),
                          _gap(),
                          _buildTwoFields(
                            _buildField(
                              label: 'State',
                              controller: _stateController,
                            ),
                            _buildField(
                              label: 'District',
                              controller: _districtController,
                            ),
                          ),
                          _gap(),
                          _buildTwoFields(
                            _buildField(
                              label: 'Sub District',
                              controller: _subDistrictController,
                            ),
                            _buildField(
                              label: 'Village / Area',
                              controller: _villageOrAreaController,
                            ),
                          ),
                          _gap(),
                          _buildField(
                            label: 'Pincode',
                            controller: _pincodeController,
                            keyboardType: TextInputType.number,
                          ),
                        ],
                      ),
                      _buildSection(
                        title: 'Identity Information',
                        children: [
                          _buildTwoFields(
                            _buildField(
                              label: 'National ID Type',
                              controller: _nationalIdTypeController,
                            ),
                            _buildField(
                              label: 'National ID Number',
                              controller: _nationalIdNumberController,
                            ),
                          ),
                          _gap(),
                          _buildField(
                            label: 'Nationality',
                            controller: _nationalityController,
                          ),
                        ],
                      ),
                      _buildSection(
                        title: 'Insurance Information',
                        children: [
                          _buildField(
                            label: 'Insurance Provider',
                            controller: _insuranceProviderController,
                          ),
                          _gap(),
                          _buildField(
                            label: 'Insurance Policy Name',
                            controller: _insurancePolicyNameController,
                          ),
                          _gap(),
                          _buildField(
                            label: 'Insurance Policy Number',
                            controller: _insurancePolicyController,
                          ),
                        ],
                      ),
                      if (_isMinor)
                        _buildSection(
                          title: 'Parent / Guardian Information',
                          children: [
                            _buildTwoFields(
                              _buildField(
                                label: 'Guardian Name',
                                controller: _guardianNameController,
                                isRequired: true,
                                validator: (value) =>
                                value?.trim().isEmpty == true
                                    ? 'Required'
                                    : null,
                              ),
                              _buildField(
                                label: 'Guardian Phone',
                                controller: _guardianPhoneController,
                                isRequired: true,
                                keyboardType: TextInputType.phone,
                                validator: (value) =>
                                value?.trim().isEmpty == true
                                    ? 'Required'
                                    : null,
                              ),
                            ),
                          ],
                        ),
                      Padding(
                        padding: const EdgeInsets.only(top: 0, bottom: 16),
                        child: Row(
                          children: [
                            Expanded(
                              child: SizedBox(
                                height: 36,
                                child: ElevatedButton(
                                  onPressed: _isSaving
                                      ? null
                                      : () {
                                    if (!_isEditing) {
                                      setState(() => _isEditing = true);
                                    } else {
                                      _saveFamilyMember();
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: _isEditing
                                        ? Colors.white
                                        : AppColors.primary,
                                    foregroundColor: _isEditing
                                        ? AppColors.primary
                                        : Colors.white,
                                    side: const BorderSide(
                                      color: AppColors.primary,
                                    ),
                                    elevation: 0,
                                    padding: const EdgeInsets.symmetric(horizontal: 6),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  child: _isSaving
                                      ? SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: _isEditing
                                          ? AppColors.primary
                                          : Colors.white,
                                    ),
                                  )
                                      : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        _isEditing
                                            ? 'Save Changes'
                                            : 'Update Profile',
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      if (!_isEditing) ...[
                                        const SizedBox(width: 5),
                                        const Icon(Icons.add, size: 15),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: SizedBox(
                                height: 36,
                                child: OutlinedButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => const FamilyMembersPage(),
                                      ),
                                    );
                                  },
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.primary,
                                    padding: const EdgeInsets.symmetric(horizontal: 6),
                                    side: const BorderSide(color: AppColors.primary),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Flexible(
                                        child: Text(
                                          'Family Member List',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 5),
                                      const Icon(Icons.arrow_forward, size: 16),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          ],
        ),
      ),
    );
  }
}