import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:health192_patient/features/profile/domain/entities/family_member.dart';
import 'package:health192_patient/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:health192_patient/features/profile/presentation/bloc/profile_event.dart';
import 'package:health192_patient/features/profile/presentation/bloc/profile_state.dart';
import 'package:health192_patient/features/profile/presentation/pages/add_family_members_page.dart';
import 'package:health192_patient/shared/theme/app_colors.dart';
import 'package:health192_patient/shared/theme/app_radius.dart';
import 'package:health192_patient/shared/theme/app_text_styles.dart';
import 'package:health192_patient/shared/widgets/feedback/app_dialog.dart';
import 'package:health192_patient/shared/widgets/feedback/shimmer_list.dart';
import 'package:health192_patient/shared/widgets/layout/safe_scaffold.dart';
import 'package:health192_patient/shared/widgets/navigation/app_app_bar.dart';

class FamilyMembersPage extends StatefulWidget {
  const FamilyMembersPage({super.key});

  @override
  State<FamilyMembersPage> createState() => _FamilyMembersPageState();
}

class _FamilyMembersPageState extends State<FamilyMembersPage> {
  @override
  void initState() {
    super.initState();
    context.read<ProfileBloc>().add(ProfileFetchRequested());
  }

  String _capitalizeName(String name) {
    return name
        .trim()
        .split(RegExp(r'\s+'))
        .map((word) =>
    word.isEmpty ? word : word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }

  void _openAddPage() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AddFamilyMembersPage(),
      ),
    );
  }

  void _openDetailsPage(FamilyMember member) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FamilyMemberDetailsPage(member: member),
      ),
    );
  }

  void _openEditPage(FamilyMember member) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddFamilyMembersPage(member: member),
      ),
    );
  }

  void _deleteMember(String id, String name) {
    AppDialog.show(
      context,
      title: 'Remove Family Member?',
      message: 'Are you sure you want to remove $name?',
      confirmText: 'Remove',
      isDestructive: true,
      onConfirm: () {
        context.read<ProfileBloc>().add(
          FamilyMemberDeleteRequested(id),
        );
      },
    );
  }

  Widget _buildAddButton() {
    return SizedBox(
      height: 38,
      child: ElevatedButton.icon(
        onPressed: _openAddPage,
        icon: const Icon(Icons.add_rounded, size: 17),
        label: const Text(
          'Add Family Member',
          style: TextStyle(fontSize: 12),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryDark,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.borderRadiusButton,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'No family members added',
              textAlign: TextAlign.center,
              style: AppTextStyles.h3().copyWith(fontSize: 16),
            ),
            const SizedBox(height: 6),
            Text(
              'Add family members for appointments and records.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySmall(
                color: AppColors.textSecondary,
              ).copyWith(fontSize: 11),
            ),
            const SizedBox(height: 16),
            SizedBox(width: 200, child: _buildAddButton()),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      height: 30,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 13),
        label: Text(label, style: const TextStyle(fontSize: 11)),
        style: OutlinedButton.styleFrom(
          foregroundColor: color,
          side: BorderSide(color: color),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(6),
          ),
        ),
      ),
    );
  }

  Widget _buildMemberCard(FamilyMember member, int number) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.borderRadiusCardSmall,
        border: Border.all(color: Colors.black45),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '$number. ${_capitalizeName(member.fullName)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.title().copyWith(fontSize: 14),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: () => _openDetailsPage(member),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Text(
                        'View Full Details',
                        style: AppTextStyles.bodySmall(
                          color: AppColors.primaryDark,
                        ).copyWith(fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(width: 3),
                      const Icon(
                        Icons.arrow_forward_rounded,
                        size: 13,
                        color: AppColors.primaryDark,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: _buildActionButton(
                  icon: Icons.edit_rounded,
                  label: 'Edit',
                  color: AppColors.primary,
                  onPressed: () => _openEditPage(member),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildActionButton(
                  icon: Icons.delete_outline_rounded,
                  label: 'Delete',
                  color: AppColors.error,
                  onPressed: () => _deleteMember(
                    member.id,
                    _capitalizeName(member.fullName),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeScaffold(
      appBar: const AppAppBar(title: 'Family Members'),
      body: BlocBuilder<ProfileBloc, ProfileState>(
        builder: (context, state) {
          if (state is ProfileLoading) {
            return const Padding(
              padding: EdgeInsets.all(20),
              child: ShimmerList(
                itemCount: 4,
                itemHeight: 75,
              ),
            );
          }

          if (state is ProfileLoaded) {
            final members = state.familyMembers
                .where((member) => member.isActive)
                .toList();

            if (members.isEmpty) {
              return _buildEmptyState();
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: members.length,
              itemBuilder: (context, index) {
                return _buildMemberCard(members[index], index + 1);
              },
            );
          }

          if (state is ProfileFailureState) {
            return Center(
              child: Text(
                state.message,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodySmall(
                  color: AppColors.error,
                ),
              ),
            );
          }

          return const SizedBox();
        },
      ),
    );
  }
}


class FamilyMemberDetailsPage extends StatelessWidget {
  final FamilyMember member;

  const FamilyMemberDetailsPage({super.key, required this.member});

  Widget _detailRow(String label, String? value, double labelWidth) {
    if (value == null || value.trim().isEmpty) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: labelWidth,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
            ),
          ),
          const SizedBox(
            width: 24,
            child: Text(
              ':-',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
          ),
          Expanded(
            child: label == 'Address'
                ? Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black87,
              ),
            )
                : FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                maxLines: 1,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.black87,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _section(
      String title,
      Map<String, String?> fields, {
        double labelWidth = 170,
      }) {
    final hasData = fields.values.any(
          (value) => value != null && value.trim().isNotEmpty,
    );
    if (!hasData) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTextStyles.title().copyWith(
              fontSize: 16,
              color: AppColors.primaryDark,
            ),
          ),
          const Divider(height: 16, color: Colors.black45),
          for (final field in fields.entries)
            _detailRow(field.key, field.value, labelWidth),
        ],
      ),
    );
  }

  String? _formatBloodGroup(String? value) {
    if (value == null) return null;
    return value
        .replaceAll('_positive', '+')
        .replaceAll('_negative', '-')
        .toUpperCase();
  }

  String? _capitalize(String? value) {
    if (value == null) return null;
    return value
        .split(' ')
        .map((w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1))
        .join(' ');
  }

  @override
  Widget build(BuildContext context) {
    return SafeScaffold(
      appBar: const AppAppBar(title: 'View Full Details'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _section('Personal Information', {
            'Full Name': _capitalize(member.fullName),
            'Date of Birth': member.dateOfBirth,
            'Gender': _capitalize(member.gender),
            'Blood Group': _formatBloodGroup(member.bloodGroup),
            'Relationship': _capitalize(member.relationshipToGuardian),
            'Nationality': member.nationality,
          }),
          _section('Contact Information', {
            'Mobile': member.mobile,
            'Alternate Mobile': member.alternateMobile,
            'WhatsApp': member.whatsapp,
            'Email': member.email,
          }, labelWidth: 125),
          _section('Address', {
            'Address': member.address,
            'City': member.city,
            'District': member.district,
            'Sub District': member.subDistrict,
            'Village / Area': member.villageOrArea,
            'State': member.state,
            'Country': member.country,
            'Pincode': member.pincode,
          }),
          _section('Identity', {
            'National ID Type': member.nationalIdType,
            'National ID Number': member.nationalIdNumber,
          }),
          _section('Insurance', {
            'Insurance Provider': member.insuranceProvider,
            'Insurance Policy Name': member.insurancePolicyName,
            'Insurance Policy Number': member.insurancePolicyNumber,
          }),
          _section('Guardian', {
            'Guardian Name': member.attendantName,
            'Guardian Phone': member.attendantPhone,
            'Guardian Relation': member.attendantRelation,
          }),
        ],
      ),
    );
  }
}
