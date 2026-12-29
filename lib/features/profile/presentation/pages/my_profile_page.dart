import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:health192_patient/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:health192_patient/features/profile/presentation/bloc/profile_event.dart';
import 'package:health192_patient/features/profile/presentation/bloc/profile_state.dart';
import 'package:health192_patient/features/profile/presentation/pages/add_family_members_page.dart';
import 'package:health192_patient/shared/theme/app_colors.dart';
import 'package:health192_patient/shared/widgets/layout/safe_scaffold.dart';
import 'package:health192_patient/shared/widgets/navigation/app_app_bar.dart';

class MyProfilePage extends StatefulWidget {
  const MyProfilePage({super.key});

  @override
  State<MyProfilePage> createState() => _MyProfilePageState();
}

class _MyProfilePageState extends State<MyProfilePage> {
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _fullNameController = TextEditingController();
  final _dobController = TextEditingController();
  final _genderController = TextEditingController();
  final _bloodGroupController = TextEditingController();

  final _mobileController = TextEditingController();
  final _alternateMobileController = TextEditingController();
  final _emailController = TextEditingController();

  final _addressController = TextEditingController();
  final _pincodeController = TextEditingController();
  final _countryController = TextEditingController();
  final _stateController = TextEditingController();
  final _cityController = TextEditingController();

  final _whatsappController = TextEditingController();

  final _districtController = TextEditingController();
  final _subDistrictController = TextEditingController();
  final _villageOrAreaController = TextEditingController();

  final _nationalityController = TextEditingController();
  final _nationalIdTypeController = TextEditingController();
  final _nationalIdNumberController = TextEditingController();

  final _insuranceProviderController = TextEditingController();
  final _insurancePolicyNameController = TextEditingController();
  final _insurancePolicyController = TextEditingController();

  final _languageController = TextEditingController();

  bool _isEditing = false;
  String _selectedLanguage = '';
  bool _languageTouched = false;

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

  // Keep user-friendly values in the UI and send backend choice values to the API.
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

    final currentState = context.read<ProfileBloc>().state;

    if (currentState is ProfileLoaded) {
      _populateFields(currentState);
    } else {
      context.read<ProfileBloc>().add(ProfileFetchRequested());
    }
  }

  void _populateFields(ProfileLoaded state) {
    final user = state.user;

    _firstNameController.text = user.firstName ?? '';
    _lastNameController.text = user.lastName ?? '';
    _fullNameController.text = user.fullName;
    _dobController.text = user.dateOfBirth ?? '';
    _genderController.text = user.gender ?? '';
    final bloodGroupValue = user.bloodGroup?.trim().toLowerCase() ?? '';
    _bloodGroupController.text =
        _bloodGroupApiToDisplay[bloodGroupValue] ?? (user.bloodGroup ?? '');

    _mobileController.text = user.mobile;
    _alternateMobileController.text = user.alternateMobile ?? '';
    _whatsappController.text = user.whatsapp ?? '';
    _emailController.text = user.email ?? '';

    _addressController.text = user.address ?? '';
    _pincodeController.text = user.pincode ?? '';
    _countryController.text =
    user.country?.toUpperCase() == 'IN' ? 'India' : (user.country ?? '');
    _stateController.text = user.state ?? '';
    _cityController.text = user.city ?? '';
    _districtController.text = user.district ?? '';
    _subDistrictController.text = user.subDistrict ?? '';
    _villageOrAreaController.text = user.villageOrArea ?? '';

    _nationalityController.text = user.nationality ?? '';
    _nationalIdTypeController.text = user.nationalIdType ?? '';
    _nationalIdNumberController.text = user.nationalIdNumber ?? '';
    _insuranceProviderController.text = user.insuranceProvider ?? '';
    _insurancePolicyController.text = user.insurancePolicyNumber ?? '';

    _languageController.text = user.preferredLanguage ?? '';
    _selectedLanguage = '';
    _languageTouched = false;
  }

  void _submitProfile() {
    final data = <String, dynamic>{
      'first_name': _firstNameController.text.trim(),
      'last_name': _lastNameController.text.trim(),
      'date_of_birth': _dobController.text.trim().replaceAll('/', '-'),
      'gender': _genderController.text.trim(),
      'blood_group': _bloodGroupDisplayToApi[
      _bloodGroupController.text.trim()] ??
          _bloodGroupController.text.trim(),
      'mobile': _mobileController.text.trim(),
      'alternate_mobile': _alternateMobileController.text.trim(),
      'whatsapp': _whatsappController.text.trim(),
      'email': _emailController.text.trim(),
      'address': _addressController.text.trim(),
      'pincode': _pincodeController.text.trim(),
      'country': _countryController.text.trim().toLowerCase() == 'india'
          ? 'IN'
          : _countryController.text.trim(),
      'state': _stateController.text.trim(),
      'city': _cityController.text.trim(),
      'district': _districtController.text.trim(),
      'sub_district': _subDistrictController.text.trim(),
      'village_or_area': _villageOrAreaController.text.trim(),
      'nationality': _nationalityController.text.trim(),
      'national_id_type': _nationalIdTypeController.text.trim(),
      'national_id_number': _nationalIdNumberController.text.trim(),
      'insurance_provider': _insuranceProviderController.text.trim(),
      'insurance_policy_name': _insurancePolicyNameController.text.trim(),
      'insurance_policy_number': _insurancePolicyController.text.trim(),
      'preferred_language': _languageTouched
          ? _selectedLanguage
          : _languageController.text.trim(),
    };

    context.read<ProfileBloc>().add(
      ProfileUpdateRequested(data),
    );
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    bool readOnly = false,
    TextInputType keyboardType = TextInputType.text,
    ValueChanged<String>? onChanged,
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
          enabled: _isEditing && !readOnly,
          keyboardType: maxLines > 1 ? TextInputType.multiline : keyboardType,
          minLines: minLines,
          maxLines: maxLines,
          onChanged: onChanged,
          style: const TextStyle(
            fontSize: 13,
            color: AppColors.textPrimary,
          ),
          decoration: InputDecoration(
            hintText: label == 'Date of Birth'
                ? 'YYYY-MM-DD'
                : label == 'National ID Type'
                ? 'Enter National ID Type'
                : label == 'National ID Number'
                ? 'Enter National ID No'
                : 'Enter $label',
            hintStyle: const TextStyle(
              fontSize: 10,
              color: AppColors.textMuted,
            ),
            filled: true,
            fillColor: _isEditing && !readOnly
                ? AppColors.surface
                : AppColors.background,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: AppColors.border,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: AppColors.border,
              ),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: AppColors.border,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: AppColors.primary,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBloodGroupField() {
    final currentBloodGroup = _bloodGroupController.text.trim();
    final selectedBloodGroup =
    _bloodGroupOptions.contains(currentBloodGroup)
        ? currentBloodGroup
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Blood Group',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          initialValue: selectedBloodGroup,
          isExpanded: true,
          menuMaxHeight: 240,
          style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
          hint: const Text(
            'Select Blood Group',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textMuted,
            ),
          ),
          items: _bloodGroupOptions.map((bloodGroup) {
            return DropdownMenuItem<String>(
              value: bloodGroup,
              child: Text(
                bloodGroup.isEmpty ? 'Select Blood Group' : bloodGroup,
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textPrimary,
                ),
              ),
            );
          }).toList(),
          onChanged: _isEditing
              ? (value) {
            setState(() {
              _bloodGroupController.text = value ?? '';
            });
          }
              : null,
          decoration: InputDecoration(
            filled: true,
            fillColor: _isEditing
                ? AppColors.surface
                : AppColors.background,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: AppColors.border,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: AppColors.border,
              ),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: AppColors.border,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: AppColors.primary,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(
      String title, {
        Widget? action,
        double fontSize = 16,
        double bottomPadding = 12,
      }) {
    return Padding(
      padding: EdgeInsets.only(bottom: bottomPadding),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          if (action != null) action,
        ],
      ),
    );
  }

  Widget _buildTwoFields(
      Widget first,
      Widget second,
      ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: first),
        const SizedBox(width: 12),
        Expanded(child: second),
      ],
    );
  }

  Widget _buildSectionCard({
    required String title,
    required List<Widget> children,
    Widget? action,
    double titleFontSize = 16,
    double titleBottomPadding = 9,
    EdgeInsets cardPadding = const EdgeInsets.all(14),
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: cardPadding,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle(
            title,
            action: action,
            fontSize: titleFontSize,
            bottomPadding: titleBottomPadding,
          ),
          ...children,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeScaffold(
      appBar: const AppAppBar(
        title: 'My Profile',
      ),
      body: BlocConsumer<ProfileBloc, ProfileState>(
        listener: (context, state) {
          if (state is ProfileLoaded) {
            _populateFields(state);
            setState(() {
              _isEditing = false;
            });
          }

          if (state is ProfileActionSuccess) {
            setState(() {
              _isEditing = false;
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.success,
              ),
            );
          }

          if (state is ProfileFailureState) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is ProfileLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (state is! ProfileLoaded &&
              state is! ProfileActionSuccess) {
            return const Center(
              child: Text('Unable to load profile details'),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Personal Information
                _buildSectionCard(
                  title: 'Personal Information',
                  action: const Text.rich(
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
                  children: [
                    _buildTwoFields(
                      _buildField(
                        label: 'First Name',
                        controller: _firstNameController,
                        isRequired: true,
                      ),
                      _buildField(
                        label: 'Last Name',
                        controller: _lastNameController,
                        isRequired: true,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildField(
                      label: 'Full Name',
                      controller: _fullNameController,
                    ),
                    const SizedBox(height: 12),
                    _buildTwoFields(
                      _buildField(
                        label: 'Date of Birth',
                        controller: _dobController,
                        isRequired: true,
                        keyboardType: TextInputType.datetime,
                      ),
                      _buildField(
                        label: 'Gender',
                        controller: _genderController,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildBloodGroupField(),
                  ],
                ),

                // Contact Information
                _buildSectionCard(
                  title: 'Contact Information',
                  children: [
                    _buildField(
                      label: 'Email',
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 12),
                    _buildTwoFields(
                      _buildField(
                        label: 'Mobile',
                        controller: _mobileController,
                        isRequired: true,
                        keyboardType: TextInputType.phone,
                      ),
                      _buildField(
                        label: 'Alternate Mobile',
                        controller: _alternateMobileController,
                        keyboardType: TextInputType.phone,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildTwoFields(
                      _buildField(
                        label: 'WhatsApp',
                        controller: _whatsappController,
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox.shrink(),
                    ),
                  ],
                ),

                // Address
                _buildSectionCard(
                  title: 'Address',
                  children: [
                    _buildField(
                      label: 'Address',
                      controller: _addressController,
                      minLines: 3,
                      maxLines: 5,
                    ),
                    const SizedBox(height: 12),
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
                    const SizedBox(height: 12),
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
                    const SizedBox(height: 12),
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
                    const SizedBox(height: 12),
                    _buildTwoFields(
                      _buildField(
                        label: 'Pincode',
                        controller: _pincodeController,
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox.shrink(),
                    ),
                  ],
                ),

                // Identity Information
                _buildSectionCard(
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
                    const SizedBox(height: 12),
                    _buildTwoFields(
                      _buildField(
                        label: 'Nationality',
                        controller: _nationalityController,
                      ),
                      const SizedBox.shrink(),
                    ),
                  ],
                ),

                // Insurance Information
                _buildSectionCard(
                  title: 'Insurance Information',
                  children: [
                    _buildField(
                      label: 'Insurance Provider',
                      controller: _insuranceProviderController,
                    ),
                    const SizedBox(height: 12),
                    _buildField(
                      label: 'Insurance Policy Name',
                      controller: _insurancePolicyNameController,
                    ),
                    const SizedBox(height: 12),
                    _buildField(
                      label: 'Insurance Policy Number',
                      controller: _insurancePolicyController,
                    ),
                  ],
                ),

                // Bottom Buttons
                Padding(
                  padding: EdgeInsets.zero,
                  child: Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 36,
                          child: ElevatedButton(
                            onPressed: () {
                              if (!_isEditing) {
                                setState(() {
                                  _isEditing = true;
                                });
                              } else {
                                _submitProfile();
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                              _isEditing ? Colors.white : AppColors.primary,
                              foregroundColor:
                              _isEditing ? AppColors.primary : Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              side: BorderSide(
                                color: AppColors.primary,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: Text(
                                    _isEditing ? 'Save Changes' : 'Update Profile',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                if (!_isEditing) ...[
                                  const SizedBox(width: 5),
                                  const Icon(
                                    Icons.add,
                                    size: 15,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: SizedBox(
                          height: 36,
                          child: OutlinedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (ctx) =>
                                  const AddFamilyMembersPage(),
                                ),
                              );
                            },
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              minimumSize: Size.zero,
                              foregroundColor: AppColors.primary,
                              side: const BorderSide(
                                color: AppColors.primary,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: Text(
                                    'Add Family Member',
                                    maxLines: 1,
                                    softWrap: false,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Icon(
                                  Icons.arrow_forward,
                                  size: 16,
                                  color: AppColors.primary,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _fullNameController.dispose();
    _dobController.dispose();
    _genderController.dispose();
    _bloodGroupController.dispose();

    _mobileController.dispose();
    _alternateMobileController.dispose();
    _emailController.dispose();

    _addressController.dispose();
    _pincodeController.dispose();
    _countryController.dispose();
    _stateController.dispose();
    _cityController.dispose();

    _whatsappController.dispose();
    _districtController.dispose();
    _subDistrictController.dispose();
    _villageOrAreaController.dispose();
    _nationalityController.dispose();
    _nationalIdTypeController.dispose();
    _nationalIdNumberController.dispose();
    _insuranceProviderController.dispose();
    _insurancePolicyNameController.dispose();
    _insurancePolicyController.dispose();

    _languageController.dispose();

    super.dispose();
  }
}
