import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:health192_patient/features/doctors/presentation/bloc/doctors_bloc.dart';
import 'package:health192_patient/features/doctors/presentation/bloc/doctors_event.dart';
import 'package:health192_patient/features/doctors/presentation/bloc/doctors_state.dart';
import 'package:health192_patient/features/doctors/presentation/pages/doctor_detail_page.dart';

import 'package:health192_patient/shared/theme/app_colors.dart';
import 'package:health192_patient/shared/theme/app_text_styles.dart';
import 'package:health192_patient/shared/widgets/cards/app_card.dart';
import 'package:health192_patient/shared/widgets/feedback/empty_state.dart';
import 'package:health192_patient/shared/widgets/feedback/error_state.dart';
import 'package:health192_patient/shared/widgets/feedback/shimmer_list.dart';
import 'package:health192_patient/shared/widgets/inputs/app_search_bar.dart';
import 'package:health192_patient/shared/widgets/layout/safe_scaffold.dart';
import 'package:health192_patient/shared/widgets/navigation/app_app_bar.dart';

class DoctorsPage extends StatefulWidget {
  const DoctorsPage({super.key});

  @override
  State<DoctorsPage> createState() => _DoctorsPageState();
}

class _DoctorsPageState extends State<DoctorsPage> {
  final TextEditingController _searchController = TextEditingController();

  String? _selectedDeptId;
  String? _selectedHospitalName;

  @override
  void initState() {
    super.initState();

    context.read<DoctorsBloc>().add(
      const DoctorsFetchRequested(),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearch(String query) {
    context.read<DoctorsBloc>().add(
      DoctorsFetchRequested(
        departmentId: _selectedDeptId,
        query: query,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeScaffold(
      appBar: const AppAppBar(
        title: 'Find Doctors & Specialists',
        showBack: false,
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(
              16,
              8,
              16,
              5,
            ),
            child: AppSearchBar(
              controller: _searchController,
              hintText: 'Search by doctor name or specialty...',
              onChanged: _onSearch,
              onClear: () => _onSearch(''),
            ),
          ),

          // Hospital + department filters
          BlocBuilder<DoctorsBloc, DoctorsState>(
            builder: (context, state) {
              if (state is! DoctorsLoaded) {
                return const SizedBox();
              }

              final hospitals = state.hospitals;
              final departments = state.departments;

              return LayoutBuilder(
                builder: (context, constraints) {
                  final pageWidth = constraints.maxWidth;
                  final filterWidth = pageWidth - 32;

                  final firstHospitals =
                  hospitals.take(2).toList();
                  final remainingHospitals =
                  hospitals.skip(2);

                  final firstDepartments =
                  departments.take(2).toList();
                  final remainingDepartments =
                  departments.skip(2);

                  final hasSecondPage =
                      remainingHospitals.isNotEmpty ||
                          remainingDepartments.isNotEmpty;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Hospital filter title
                      if (hospitals.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            16,
                            0,
                            16,
                            3,
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.local_hospital_rounded,
                                size: 12,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Filter by Hospital Facility',
                                style: AppTextStyles.labelTiny(
                                  color: AppColors.primaryDark,
                                ).copyWith(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  height: 1.1,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      // One scroll for both rows, snaps page by page
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        physics: const PageScrollPhysics(),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Screen 1
                            SizedBox(
                              width: pageWidth,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  children: [
                                    // Hospital chips
                                    if (hospitals.isNotEmpty)
                                      SizedBox(
                                        width: filterWidth,
                                        child: Row(
                                          mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                          children: [
                                            ChoiceChip(
                                              showCheckmark: false,
                                              visualDensity:
                                              const VisualDensity(
                                                horizontal: -1,
                                                vertical: -1,
                                              ),
                                              materialTapTargetSize:
                                              MaterialTapTargetSize
                                                  .shrinkWrap,
                                              avatar:
                                              _selectedHospitalName ==
                                                  null
                                                  ? null
                                                  : const Icon(
                                                Icons
                                                    .apartment_rounded,
                                                size: 13,
                                                color:
                                                AppColors.primary,
                                              ),
                                              label: const Text(
                                                'All Hospitals',
                                                maxLines: 1,
                                                softWrap: false,
                                              ),
                                              selected:
                                              _selectedHospitalName ==
                                                  null,
                                              selectedColor:
                                              AppColors.primaryDark,
                                              labelStyle: TextStyle(
                                                color:
                                                _selectedHospitalName ==
                                                    null
                                                    ? Colors.white
                                                    : AppColors
                                                    .textPrimary,
                                                fontSize: 11,
                                                fontWeight:
                                                FontWeight.w500,
                                                height: 1.15,
                                              ),
                                              onSelected: (_) {
                                                setState(() {
                                                  _selectedHospitalName =
                                                  null;
                                                });
                                              },
                                            ),

                                            if (firstHospitals.isNotEmpty)
                                              const SizedBox(width: 8),

                                            if (firstHospitals.isNotEmpty)
                                              Flexible(
                                                child: ChoiceChip(
                                                  showCheckmark: false,
                                                  visualDensity:
                                                  const VisualDensity(
                                                    horizontal: -1,
                                                    vertical: -1,
                                                  ),
                                                  materialTapTargetSize:
                                                  MaterialTapTargetSize
                                                      .shrinkWrap,
                                                  avatar:
                                                  _selectedHospitalName ==
                                                      firstHospitals
                                                          .first
                                                          .name
                                                      ? null
                                                      : const Icon(
                                                    Icons
                                                        .local_hospital_rounded,
                                                    size: 13,
                                                    color: AppColors
                                                        .primary,
                                                  ),
                                                  label: Text(
                                                    firstHospitals
                                                        .first.name,
                                                    maxLines: 1,
                                                    softWrap: false,
                                                    overflow: TextOverflow
                                                        .ellipsis,
                                                  ),
                                                  selected:
                                                  _selectedHospitalName ==
                                                      firstHospitals
                                                          .first
                                                          .name,
                                                  selectedColor:
                                                  AppColors.primaryDark,
                                                  labelStyle: TextStyle(
                                                    color:
                                                    _selectedHospitalName ==
                                                        firstHospitals
                                                            .first
                                                            .name
                                                        ? Colors.white
                                                        : AppColors
                                                        .textPrimary,
                                                    fontSize: 11,
                                                    fontWeight:
                                                    FontWeight.w500,
                                                    height: 1.15,
                                                  ),
                                                  onSelected: (_) {
                                                    setState(() {
                                                      _selectedHospitalName =
                                                          firstHospitals
                                                              .first
                                                              .name;
                                                    });
                                                  },
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),

                                    const SizedBox(height: 5),

                                    // Department chips
                                    SizedBox(
                                      width: filterWidth,
                                      child: Row(
                                        mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                        children: [
                                          ChoiceChip(
                                            visualDensity:
                                            const VisualDensity(
                                              horizontal: -1,
                                              vertical: -1,
                                            ),
                                            materialTapTargetSize:
                                            MaterialTapTargetSize
                                                .shrinkWrap,
                                            label: const Text(
                                              'All Departments',
                                              maxLines: 1,
                                              softWrap: false,
                                            ),
                                            selected:
                                            _selectedDeptId == null,
                                            selectedColor:
                                            AppColors.primaryDark,
                                            labelStyle: TextStyle(
                                              color:
                                              _selectedDeptId == null
                                                  ? Colors.white
                                                  : AppColors
                                                  .textPrimary,
                                              fontSize: 11,
                                              fontWeight:
                                              FontWeight.w500,
                                              height: 1.15,
                                            ),
                                            onSelected: (_) {
                                              setState(() {
                                                _selectedDeptId = null;
                                              });

                                              _onSearch(
                                                _searchController.text,
                                              );
                                            },
                                          ),

                                          ...firstDepartments.map(
                                                (dept) => Flexible(
                                              child: Padding(
                                                padding:
                                                const EdgeInsets.only(
                                                  left: 8,
                                                ),
                                                child: ChoiceChip(
                                                  visualDensity:
                                                  const VisualDensity(
                                                    horizontal: -1,
                                                    vertical: -1,
                                                  ),
                                                  materialTapTargetSize:
                                                  MaterialTapTargetSize
                                                      .shrinkWrap,
                                                  label: Text(
                                                    dept.name,
                                                    maxLines: 1,
                                                    softWrap: false,
                                                    overflow:
                                                    TextOverflow
                                                        .ellipsis,
                                                  ),
                                                  selected:
                                                  _selectedDeptId ==
                                                      dept.id,
                                                  selectedColor:
                                                  AppColors.primaryDark,
                                                  labelStyle: TextStyle(
                                                    color:
                                                    _selectedDeptId ==
                                                        dept.id
                                                        ? Colors.white
                                                        : AppColors
                                                        .textPrimary,
                                                    fontSize: 11,
                                                    fontWeight:
                                                    FontWeight.w500,
                                                    height: 1.15,
                                                  ),
                                                  onSelected: (_) {
                                                    setState(() {
                                                      _selectedDeptId =
                                                          dept.id;
                                                    });

                                                    _onSearch(
                                                      _searchController
                                                          .text,
                                                    );
                                                  },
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

                            // Screen 2
                            if (hasSecondPage)
                              SizedBox(
                                width: pageWidth,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      // Remaining hospital chips
                                      if (hospitals.isNotEmpty)
                                        SizedBox(
                                          width: filterWidth,
                                          child: FittedBox(
                                            fit: BoxFit.scaleDown,
                                            alignment:
                                            Alignment.centerLeft,
                                            child: Row(
                                              mainAxisSize:
                                              MainAxisSize.min,
                                              children: [
                                                ...remainingHospitals.map(
                                                      (hosp) => Padding(
                                                    padding:
                                                    const EdgeInsets
                                                        .only(
                                                      right: 8,
                                                    ),
                                                    child: ChoiceChip(
                                                      showCheckmark: false,
                                                      visualDensity:
                                                      const VisualDensity(
                                                        horizontal: -1,
                                                        vertical: -1,
                                                      ),
                                                      materialTapTargetSize:
                                                      MaterialTapTargetSize
                                                          .shrinkWrap,
                                                      avatar:
                                                      _selectedHospitalName ==
                                                          hosp.name
                                                          ? null
                                                          : const Icon(
                                                        Icons
                                                            .local_hospital_rounded,
                                                        size: 13,
                                                        color: AppColors
                                                            .primary,
                                                      ),
                                                      label: Text(
                                                        hosp.name,
                                                        maxLines: 1,
                                                        softWrap: false,
                                                      ),
                                                      selected:
                                                      _selectedHospitalName ==
                                                          hosp.name,
                                                      selectedColor:
                                                      AppColors
                                                          .primaryDark,
                                                      labelStyle:
                                                      TextStyle(
                                                        color:
                                                        _selectedHospitalName ==
                                                            hosp.name
                                                            ? Colors.white
                                                            : AppColors
                                                            .textPrimary,
                                                        fontSize: 11,
                                                        fontWeight:
                                                        FontWeight
                                                            .w500,
                                                        height: 1.15,
                                                      ),
                                                      onSelected: (_) {
                                                        setState(() {
                                                          _selectedHospitalName =
                                                              hosp.name;
                                                        });
                                                      },
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),

                                      const SizedBox(height: 5),

                                      // Remaining department chips
                                      SizedBox(
                                        width: filterWidth,
                                        child: FittedBox(
                                          fit: BoxFit.scaleDown,
                                          alignment:
                                          Alignment.centerLeft,
                                          child: Row(
                                            mainAxisSize:
                                            MainAxisSize.min,
                                            children: [
                                              ...remainingDepartments.map(
                                                    (dept) => Padding(
                                                  padding:
                                                  const EdgeInsets.only(
                                                    right: 8,
                                                  ),
                                                  child: ChoiceChip(
                                                    visualDensity:
                                                    const VisualDensity(
                                                      horizontal: -1,
                                                      vertical: -1,
                                                    ),
                                                    materialTapTargetSize:
                                                    MaterialTapTargetSize
                                                        .shrinkWrap,
                                                    label: Text(
                                                      dept.name,
                                                      maxLines: 1,
                                                      softWrap: false,
                                                    ),
                                                    selected:
                                                    _selectedDeptId ==
                                                        dept.id,
                                                    selectedColor:
                                                    AppColors
                                                        .primaryDark,
                                                    labelStyle: TextStyle(
                                                      color:
                                                      _selectedDeptId ==
                                                          dept.id
                                                          ? Colors.white
                                                          : AppColors
                                                          .textPrimary,
                                                      fontSize: 11,
                                                      fontWeight:
                                                      FontWeight.w500,
                                                      height: 1.15,
                                                    ),
                                                    onSelected: (_) {
                                                      setState(() {
                                                        _selectedDeptId =
                                                            dept.id;
                                                      });

                                                      _onSearch(
                                                        _searchController
                                                            .text,
                                                      );
                                                    },
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          ),

          const SizedBox(height: 7),

          // Doctors list
          Expanded(
            child: BlocBuilder<DoctorsBloc, DoctorsState>(
              builder: (context, state) {
                if (state is DoctorsLoading) {
                  return const Padding(
                    padding: EdgeInsets.all(14),
                    child: ShimmerList(
                      itemCount: 4,
                      itemHeight: 135,
                    ),
                  );
                }

                if (state is DoctorsFailureState) {
                  return ErrorState(
                    message: state.message,
                    onRetry: () =>
                        _onSearch(_searchController.text),
                  );
                }

                if (state is DoctorsLoaded) {
                  final filteredDoctors =
                  _selectedHospitalName == null
                      ? state.doctors
                      : state.doctors.where((d) {
                    return d.hospitalName
                        .toLowerCase()
                        .contains(
                      _selectedHospitalName!
                          .toLowerCase(),
                    ) ||
                        _selectedHospitalName!
                            .toLowerCase()
                            .contains(
                          d.hospitalName
                              .toLowerCase(),
                        );
                  }).toList();

                  if (filteredDoctors.isEmpty) {
                    return EmptyState(
                      title: 'No doctors found',
                      subtitle:
                      _selectedHospitalName != null
                          ? 'No doctors found at '
                          '$_selectedHospitalName for '
                          'the chosen criteria.'
                          : 'Try changing your search query '
                          'or department filter.',
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(
                      16,
                      7,
                      16,
                      12,
                    ),
                    itemCount: filteredDoctors.length,
                    itemBuilder: (context, index) {
                      final doc = filteredDoctors[index];

                      void openDetail() {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (ctx) => DoctorDetailPage(
                              doctor: doc,
                            ),
                          ),
                        );
                      }

                      return Padding(
                        padding: const EdgeInsets.only(
                          bottom: 10,
                        ),
                        child: _DoctorListCard(
                          name: doc.name,
                          qualification: doc.qualification,
                          department: doc.displayDepartment,
                          hospitalName: doc.hospitalName,
                          experience: '${doc.experienceYears}',
                          rating: '${doc.rating}',
                          onBook: openDetail,
                          onTap: openDetail,
                        ),
                      );
                    },
                  );
                }

                return const SizedBox();
              },
            ),
          ),
        ],
      ),
    );
  }
}

// Doctor card styled to match the approved appointment card
class _DoctorListCard extends StatelessWidget {
  const _DoctorListCard({
    required this.name,
    required this.qualification,
    required this.department,
    required this.hospitalName,
    required this.experience,
    required this.rating,
    required this.onBook,
    required this.onTap,
  });

  final String name;
  final String qualification;
  final String department;
  final String hospitalName;
  final String experience;
  final String rating;
  final VoidCallback onBook;
  final VoidCallback onTap;

  // Works for both "10" and "10 yrs" so "yrs" is never repeated
  String get _experienceText {
    final value = experience.trim();
    if (value.toLowerCase().contains('yr')) {
      return '$value exp';
    }
    return '$value yrs exp';
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar
          const CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.gradientStart,
            child: Icon(
              Icons.person,
              color: AppColors.primary,
              size: 22,
            ),
          ),

          const SizedBox(width: 9),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Doctor name
                Text(
                  name,
                  style: AppTextStyles.h3().copyWith(
                    fontSize: 16,
                    height: 1.2,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),

                const SizedBox(height: 1),

                // Qualification and department
                Text(
                  '$qualification • $department',
                  style: AppTextStyles.bodySmall(
                    color: AppColors.textSecondary,
                  ).copyWith(
                    fontSize: 11,
                    height: 1.2,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),

                const SizedBox(height: 6),

                // Hospital
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(
                      alpha: 0.08,
                    ),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.local_hospital_rounded,
                        size: 10,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 3),
                      Flexible(
                        child: Text(
                          hospitalName,
                          style: AppTextStyles.labelTiny(
                            color: AppColors.primaryDark,
                          ).copyWith(
                            fontSize: 12,
                            letterSpacing: 0.4,
                            height: 1.1,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 4),

                // Rating and experience right below the hospital
                SizedBox(
                  height: 17,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        size: 13,
                        color: Color(0xFFF5A623),
                      ),
                      const SizedBox(width: 3),
                      Text(
                        rating,
                        style: AppTextStyles.bodySmall(
                          color: AppColors.textPrimary,
                        ).copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          height: 1.0,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          _experienceText,
                          style: AppTextStyles.bodySmall(
                            color: AppColors.textSecondary,
                          ).copyWith(
                            fontSize: 11,
                            height: 1.0,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          // Book circle + text always together; top padding puts the circle beside the
          // hospital row and the "Book" text on the same axis as rating and experience
          Padding(
            padding: const EdgeInsets.only(top: 14),
            child: InkWell(
              onTap: onBook,
              borderRadius: BorderRadius.circular(22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(
                        alpha: 0.2,
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(5),
                          border: Border.all(
                            color: AppColors.primaryDark,
                            width: 2,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(3),
                          child: Column(
                            children: [
                              Container(
                                height: 6,
                                color: AppColors.primaryDark,
                              ),
                              const Expanded(
                                child: Center(
                                  child: Icon(
                                    Icons.check_rounded,
                                    size: 10,
                                    color: AppColors.primaryDark,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Book',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}