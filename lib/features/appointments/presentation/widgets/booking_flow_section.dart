import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:health192_patient/features/doctors/domain/entities/department_entity.dart';
import 'package:health192_patient/features/doctors/domain/entities/doctor_entity.dart';
import 'package:health192_patient/features/doctors/domain/entities/hospital_entity.dart';
import 'package:health192_patient/features/doctors/domain/entities/doctor_slot_entity.dart';
import 'package:health192_patient/features/appointments/presentation/widgets/booking_date_slots.dart';
import 'package:health192_patient/features/doctors/presentation/bloc/doctors_bloc.dart';
import 'package:health192_patient/features/doctors/presentation/bloc/doctors_state.dart';
import 'package:health192_patient/shared/theme/app_colors.dart';
import 'package:health192_patient/shared/theme/app_radius.dart';
import 'package:health192_patient/shared/theme/app_text_styles.dart';
import 'package:health192_patient/shared/widgets/inputs/app_search_bar.dart';

class BookingFlowSection extends StatefulWidget {
  final HospitalEntity? selectedHospital;
  final DoctorEntity? selectedDoctor;
  final ValueChanged<HospitalEntity> onHospitalSelected;
  final VoidCallback onHospitalChanged;
  final ValueChanged<DoctorEntity> onDoctorSelected;
  final VoidCallback onDoctorChanged;
  final DateTime selectedDate;
  final DoctorSlotEntity? selectedSlot;
  final VoidCallback onPickCustomDate;
  final ValueChanged<DateTime> onDateSelected;
  final ValueChanged<DoctorSlotEntity?> onSlotSelected;
  final VoidCallback onTakeAppointment;
  final bool isBooking;
  final bool showModeSelection;
  final VoidCallback onModeSelectionRequested;
  final ValueChanged<String> onModeConfirmed;

  const BookingFlowSection({
    super.key,
    required this.selectedHospital,
    required this.selectedDoctor,
    required this.onHospitalSelected,
    required this.onHospitalChanged,
    required this.onDoctorSelected,
    required this.onDoctorChanged,
    required this.selectedDate,
    required this.selectedSlot,
    required this.onPickCustomDate,
    required this.onDateSelected,
    required this.onSlotSelected,
    required this.onTakeAppointment,
    required this.showModeSelection,
    required this.onModeSelectionRequested,
    required this.onModeConfirmed,
    this.isBooking = false,
  });

  @override
  State<BookingFlowSection> createState() => _BookingFlowSectionState();
}

class _BookingFlowSectionState extends State<BookingFlowSection>
    with WidgetsBindingObserver {
  static const double _searchHeadingLeftShift = 10;

  static const double _searchBarRightInset = 8;

  static const double _sectionHeadingLeftShift = 6;

  static const double _doctorPageFraction = 1.06;

  final TextEditingController _doctorSearchController =
  TextEditingController();

  final PageController _doctorPageController =
  PageController(viewportFraction: _doctorPageFraction);

  final Object _searchTapGroup = Object();

  String? _selectedDepartmentFilter;
  bool _searchFocused = false;
  bool _keyboardWasOpen = false;
  String _selectedMode = 'In Person';

  void _resetDoctorPage() {
    if (_doctorPageController.hasClients) {
      _doctorPageController.jumpToPage(0);
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didUpdateWidget(covariant BookingFlowSection oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.selectedDoctor?.id != widget.selectedDoctor?.id &&
        widget.selectedDoctor != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final now = DateTime.now();
        widget.onDateSelected(DateTime(now.year, now.month, now.day));
      });
    }
  }

  @override
  void didChangeMetrics() {
    final bottom = WidgetsBinding
        .instance.platformDispatcher.views.first.viewInsets.bottom;
    if (bottom > 0) {
      _keyboardWasOpen = true;
    } else if (_keyboardWasOpen) {
      _keyboardWasOpen = false;
      if (!mounted) return;
      FocusManager.instance.primaryFocus?.unfocus();
      _doctorSearchController.clear();
      setState(() => _searchFocused = false);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _doctorSearchController.dispose();
    _doctorPageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.showModeSelection && widget.selectedDoctor != null) {
      return _buildSelectModeSection();
    }

    if (widget.selectedDoctor != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSelectedDoctorSummaryCard(),
          const SizedBox(height: 24),
          BookingDateSlots(
            selectedDate: widget.selectedDate,
            selectedDoctor: widget.selectedDoctor,
            selectedSlot: widget.selectedSlot,
            onPickCustomDate: widget.onPickCustomDate,
            onDateSelected: widget.onDateSelected,
            onSlotSelected: widget.onSlotSelected,
          ),
          const SizedBox(height: 18),
          Center(
            child: SizedBox(
              width: 260,
              height: 36,
              child: OutlinedButton(
                onPressed: !widget.isBooking
                    ? widget.onModeSelectionRequested
                    : null,
                style: OutlinedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: AppColors.primary,
                  disabledForegroundColor: Colors.white,
                  side: const BorderSide(
                    color: AppColors.primary,
                    width: 1.5,
                  ),
                  shape: const StadiumBorder(),
                  textStyle: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                child: widget.isBooking
                    ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : const Text('Take Appointment'),
              ),
            ),
          ),
        ],
      );
    }

    return _buildDoctorSelectionList();
  }

  Widget _buildSelectModeSection() {
    final doctor = widget.selectedDoctor!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Select Mode', style: TextStyle(
          fontSize: 18, fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        )),
        const SizedBox(height: 16),
        _buildModeOption('In Person', doctor),
        const SizedBox(height: 12),
        _buildModeOption('Video Call', doctor),
        const SizedBox(height: 22),
        Center(child: SizedBox(
          width: 210,
          height: 36,
          child: ElevatedButton(
            onPressed: () {
              widget.onModeConfirmed(_selectedMode);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: const StadiumBorder(),
              textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            child: const Text('Select'),
          ),
        )),
      ],
    );
  }

  Widget _buildModeOption(String mode, DoctorEntity doctor) {
    return RadioListTile<String>(
      value: mode,
      groupValue: _selectedMode,
      onChanged: (value) => setState(() => _selectedMode = value!),
      activeColor: AppColors.primary,
      contentPadding: EdgeInsets.zero,
      dense: true,
      title: Text(mode, style: AppTextStyles.title().copyWith(
        fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary,
      )),
      subtitle: Text('${doctor.name}, ${doctor.displayDepartment}',
        maxLines: 1, overflow: TextOverflow.ellipsis,
        style: AppTextStyles.bodySmall(color: AppColors.textSecondary).copyWith(fontSize: 12),
      ),
      secondary: Text('₹500', style: AppTextStyles.title().copyWith(
        fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.primary,
      )),
    );
  }

  Widget _buildSelectedDoctorSummaryCard() {
    final doctor = widget.selectedDoctor!;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        CircleAvatar(
          radius: 28,
          backgroundColor: AppColors.gradientStart,
          backgroundImage: doctor.avatarUrl != null &&
              doctor.avatarUrl!.trim().isNotEmpty
              ? NetworkImage(doctor.avatarUrl!)
              : null,
          child: doctor.avatarUrl == null || doctor.avatarUrl!.trim().isEmpty
              ? const Icon(
            Icons.person,
            color: AppColors.primary,
            size: 30,
          )
              : null,
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                doctor.name,
                style: AppTextStyles.h3().copyWith(
                  fontSize: 16,
                  height: 1.2,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 3),
              Text(
                '${doctor.displayDepartment}, Nagpur',
                style: AppTextStyles.bodySmall(
                  color: AppColors.textSecondary,
                ).copyWith(
                  fontSize: 12,
                  height: 1.2,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDoctorSelectionList() {
    return BlocBuilder<DoctorsBloc, DoctorsState>(
      builder: (context, state) {
        if (state is DoctorsLoading) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (state is! DoctorsLoaded) {
          return const SizedBox();
        }

        final departments = state.departments;
        final allDoctors = state.doctors;

        // These doctors appear under both IPD and OPD categories.
        bool worksInBothIpdOpd(DoctorEntity doctor) {
          final name = doctor.name.toLowerCase();
          return name.contains('ramesh kulkarni') ||
              name.split(RegExp(r'[\s.]+')).any((w) => w.startsWith('swap'));
        }

        final ipdOpdDepartmentIds = departments
            .where((d) {
          final words = d.name.toLowerCase().split(RegExp(r'\s+'));
          return words.contains('ipd') || words.contains('opd');
        })
            .map((d) => d.id.toString())
            .toSet();

        bool inCategory(DoctorEntity doctor, String departmentId) {
          if (doctor.departmentId.toString() == departmentId) return true;
          return worksInBothIpdOpd(doctor) &&
              ipdOpdDepartmentIds.contains(departmentId);
        }

        var doctors = allDoctors;

        if (_selectedDepartmentFilter != null) {
          doctors = doctors
              .where((doctor) => inCategory(doctor, _selectedDepartmentFilter!))
              .toList();
        }

        // Search suggestions match doctor names and department names.
        final query = _doctorSearchController.text.trim().toLowerCase();

        String deptNameOf(DoctorEntity doctor) {
          if (worksInBothIpdOpd(doctor)) return 'OPD, IPD';

          for (final d in departments) {
            if (d.id.toString() == doctor.departmentId.toString()) {
              return d.name;
            }
          }
          return doctor.departmentName;
        }

        bool matchesWordStart(String text, String q) {
          final lower =
          text.toLowerCase().replaceFirst(RegExp(r'^dr\.?\s*'), '');
          return lower.split(RegExp(r'\s+')).any((w) => w.startsWith(q));
        }

        void clearSearch() {
          _doctorSearchController.clear();
          FocusScope.of(context).unfocus();
        }

        Widget buildSuggestions() {
          final matched = allDoctors
              .where(
                (d) =>
            matchesWordStart(d.name, query) ||
                matchesWordStart(deptNameOf(d), query),
          )
              .toList();

          return Padding(
            padding: const EdgeInsets.only(
              top: 6,
              right: _searchBarRightInset,
            ),
            child: TapRegion(
              groupId: _searchTapGroup,
              child: Container(
                constraints: const BoxConstraints(maxHeight: 170),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: matched.isEmpty
                      ? const Padding(
                    padding: EdgeInsets.all(10),
                    child: Text(
                      'No doctor found.',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  )
                      : ListView.builder(
                    shrinkWrap: true,
                    padding: EdgeInsets.zero,
                    itemCount: matched.length,
                    itemBuilder: (context, i) {
                      final doctor = matched[i];
                      return InkWell(
                        onTap: () {
                          clearSearch();
                          setState(() {});
                          widget.onDoctorSelected(doctor);
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          child: Row(
                            children: [
                              const CircleAvatar(
                                radius: 12,
                                backgroundColor:
                                AppColors.gradientStart,
                                child: Icon(
                                  Icons.person,
                                  size: 14,
                                  color: AppColors.primary,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      doctor.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    Text(
                                      '${deptNameOf(doctor)} • ${doctor.hospitalName}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 10,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          );
        }

        Widget buildCategoryChip(
            DepartmentEntity department, {
              bool closeAfterSelect = false,
            }) {
          final isSelected =
              _selectedDepartmentFilter == department.id.toString();

          final name = department.name.trim().toLowerCase();

          final double fontSize =
          (name == 'ipd' || name == 'opd') ? 11 : 12;

          return GestureDetector(
            onTap: () {
              setState(
                    () => _selectedDepartmentFilter =
                isSelected ? null : department.id.toString(),
              );
              _resetDoctorPage();
              if (closeAfterSelect) Navigator.pop(context);
            },
            child: Container(
              width: 90,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(
                horizontal: 4,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: isSelected ? Colors.white : AppColors.primary,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.primary),
              ),
              child: Text(
                department.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isSelected ? AppColors.primary : Colors.white,
                  fontSize: fontSize,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(
                    left: _searchHeadingLeftShift,
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: Text(
                      'Search Doctor from ${widget.selectedHospital?.name ?? 'Polynexus Demo Hospital'}',
                      textAlign: TextAlign.start,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Focus(
                  canRequestFocus: false,
                  skipTraversal: true,
                  onFocusChange: (hasFocus) =>
                      setState(() => _searchFocused = hasFocus),
                  child: TapRegion(
                    groupId: _searchTapGroup,
                    onTapOutside: (_) =>
                        FocusManager.instance.primaryFocus?.unfocus(),
                    child: Padding(
                      padding: const EdgeInsets.only(
                        right: _searchBarRightInset,
                      ),
                      child: SizedBox(
                        width: double.infinity,
                        height: 38,
                        child: AppSearchBar(
                          controller: _doctorSearchController,
                          hintText: 'Search doctor',
                          onChanged: (_) => setState(() {}),
                          onClear: () {
                            _doctorSearchController.clear();
                            setState(() {});
                          },
                        ),
                      ),
                    ),
                  ),
                ),
                if (_searchFocused && query.isNotEmpty) buildSuggestions(),
              ],
            ),
            const SizedBox(height: 22),

            Padding(
              padding: const EdgeInsets.only(
                left: _sectionHeadingLeftShift,
                right: _searchBarRightInset,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Categories',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: AppColors.surface,
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(20),
                          ),
                        ),
                        builder: (sheetContext) {
                          return SafeArea(
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxHeight:
                                  MediaQuery.of(sheetContext).size.height * 0.65,
                                ),
                                child: SingleChildScrollView(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Text(
                                        'All Departments',
                                        style: TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 18),
                                      Wrap(
                                        spacing: 10,
                                        runSpacing: 12,
                                        children: departments.map((department) {
                                          return buildCategoryChip(
                                            department,
                                            closeAfterSelect: true,
                                          );
                                        }).toList(),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                        'View All',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              height: 34,
              child: PageView.builder(
                controller: PageController(viewportFraction: 1),
                itemCount: (departments.length / 4).ceil(),
                itemBuilder: (context, pageIndex) {
                  final startIndex = pageIndex * 4;
                  final pageDepartments = departments
                      .skip(startIndex)
                      .take(4)
                      .toList();

                  if (pageDepartments.length == 1) {
                    return Padding(
                      padding: const EdgeInsets.only(
                        left: _sectionHeadingLeftShift,
                        right: _searchBarRightInset,
                      ),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: SizedBox(
                          width: 90,
                          child: buildCategoryChip(pageDepartments.first),
                        ),
                      ),
                    );
                  }

                  return Padding(
                    padding: const EdgeInsets.only(
                      left: _sectionHeadingLeftShift,
                      right: _searchBarRightInset,
                    ),
                    child: Row(
                      children: [
                        for (int i = 0; i < pageDepartments.length; i++) ...[
                          Expanded(
                            flex: (pageDepartments[i].name.toLowerCase() == 'ipd' ||
                                pageDepartments[i].name.toLowerCase() == 'opd')
                                ? 2
                                : 4,
                            child: buildCategoryChip(pageDepartments[i]),
                          ),
                          if (i != pageDepartments.length - 1)
                            const SizedBox(width: 8),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 28),
            const Padding(
              padding: EdgeInsets.only(left: _sectionHeadingLeftShift),
              child: Text(
                'Popular Doctors',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(height: 14),
            if (doctors.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: AppRadius.borderRadiusCardSmall,
                  border: Border.all(color: AppColors.border),
                ),
                child: Center(
                  child: Text(
                    'No doctors found matching criteria.',
                    style: AppTextStyles.bodySmall(),
                  ),
                ),
              )
            else
              SizedBox(
                height: 120,
                child: PageView.builder(
                  controller: _doctorPageController,
                  itemCount: doctors.length,
                  itemBuilder: (context, index) {
                    final doctor = doctors[index];
                    final isSelected = widget.selectedDoctor?.id == doctor.id;

                    return FractionallySizedBox(
                      widthFactor: 1 / _doctorPageFraction,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.gradientStart
                              : AppColors.surface,
                          borderRadius: AppRadius.borderRadiusCardSmall,
                          border: Border.all(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.border,
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 21,
                                  backgroundColor: isSelected
                                      ? AppColors.primary
                                      : AppColors.gradientStart,
                                  child: Icon(
                                    Icons.person,
                                    color: isSelected
                                        ? Colors.white
                                        : AppColors.primary,
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        doctor.name,
                                        style: AppTextStyles.h3().copyWith(
                                          fontSize: 15,
                                          height: 1.2,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      Text(
                                        deptNameOf(doctor),
                                        style: AppTextStyles.bodySmall(
                                          color: AppColors.textSecondary,
                                        ).copyWith(
                                          fontSize: 11,
                                          height: 1.2,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 7),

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
                                      doctor.hospitalName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyles.labelTiny(
                                        color: AppColors.primaryDark,
                                      ).copyWith(
                                        fontSize: 11,
                                        letterSpacing: 0.3,
                                        height: 1.1,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const Spacer(),

                            Row(
                              mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Fee: ₹${doctor.consultationFee}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.labelTiny(
                                    color: AppColors.primaryDark,
                                  ).copyWith(
                                    fontSize: 12,
                                    height: 1.1,
                                  ),
                                ),
                                Material(
                                  color: AppColors.primary,
                                  borderRadius: BorderRadius.circular(8),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(8),
                                    onTap: () =>
                                        widget.onDoctorSelected(doctor),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      child: Text(
                                        'Tap to Select',
                                        maxLines: 1,
                                        style: AppTextStyles.labelTiny(
                                          color: Colors.white,
                                        ).copyWith(
                                          fontSize: 11,
                                          height: 1.1,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}
