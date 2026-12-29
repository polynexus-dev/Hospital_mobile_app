import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import 'package:health192_patient/core/router/route_names.dart';
import 'package:health192_patient/features/appointments/domain/entities/appointment_entity.dart';
import 'package:health192_patient/features/appointments/presentation/bloc/appointments_bloc.dart';
import 'package:health192_patient/features/appointments/presentation/bloc/appointments_event.dart';
import 'package:health192_patient/features/appointments/presentation/bloc/appointments_state.dart';
import 'package:health192_patient/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:health192_patient/features/auth/presentation/bloc/auth_state.dart';
import 'package:health192_patient/features/doctors/domain/entities/doctor_entity.dart';
import 'package:health192_patient/features/doctors/presentation/bloc/doctors_bloc.dart';
import 'package:health192_patient/features/doctors/presentation/bloc/doctors_event.dart';
import 'package:health192_patient/features/doctors/presentation/bloc/doctors_state.dart';
import 'package:health192_patient/features/doctors/presentation/pages/doctors_page.dart';
import 'package:health192_patient/shared/theme/app_colors.dart';
import 'package:health192_patient/shared/theme/app_text_styles.dart';
import 'package:health192_patient/shared/widgets/layout/safe_scaffold.dart';

// Tab indices of the current 4-tab shell
const int _kTabAppointments = 1;
const int _kTabRecords = 2;

class HomePage extends StatefulWidget {
  final ValueChanged<int>? onNavigateTab;

  const HomePage({super.key, this.onNavigateTab});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _searchController = TextEditingController();
  final _pageController = PageController();
  final _catController = PageController();
  late final DoctorsBloc _doctorsBloc = GetIt.instance<DoctorsBloc>();
  late final AppointmentsBloc _appointmentsBloc =
  context.read<AppointmentsBloc>();

  Timer? _debounce;
  double _fullHeight = 0; // page height while the keyboard is closed
  String _query = '';
  List<DoctorEntity> _lastDoctors = const [];
  Map<String, String> _deptNames = const {};

  // Keep the last successful Upcoming list visible while another status loads.
  List<AppointmentEntity> _upcomingAppointments = const [];
  bool _hasLoadedUpcoming = false;

  // CHANGED: tracks whether the Home tab is currently the visible tab
  bool _tabActive = true;

  // Real department name from the departments list (by id)
  String _deptOf(DoctorEntity d) => _deptNames[d.departmentId] ?? d.departmentName;

  @override
  void initState() {
    super.initState();
    _doctorsBloc.add(DoctorsFetchRequested());

    // Reuse an already-loaded Upcoming result if one exists; otherwise load it
    // immediately on the first app launch.
    final currentAppointmentsState = _appointmentsBloc.state;
    if (currentAppointmentsState is AppointmentsLoaded &&
        currentAppointmentsState.activeStatus == 'upcoming') {
      _upcomingAppointments = currentAppointmentsState.appointments;
      _hasLoadedUpcoming = true;
    }
    _appointmentsBloc.add(const AppointmentsFetchRequested(status: 'upcoming'));
  }

  // CHANGED: the shell keeps this page alive when another tab is open, so initState
  // runs only once. A hidden tab has its tickers disabled (TickerMode), so when Home
  // becomes visible again we re-fetch the appointments and the upcoming card is
  // always up to date (new booking / reschedule / status change).
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final active = TickerMode.of(context);
    if (active && !_tabActive) {
      _appointmentsBloc.add(const AppointmentsFetchRequested());
    }
    _tabActive = active;
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _pageController.dispose();
    _catController.dispose();
    _doctorsBloc.close();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    setState(() => _query = value);
    _debounce?.cancel();

    final q = value.trim();
    if (q.isEmpty) {
      _lastDoctors = const [];
      return;
    }

    // Filtering happens locally in _buildSearchResults on the full doctors list
  }

  void _clearSearch() {
    _debounce?.cancel();
    _searchController.clear();
    _lastDoctors = const [];
    setState(() => _query = '');
  }

  Future<void> _openDoctor(DoctorEntity doctor) async {
    FocusScope.of(context).unfocus();
    await context.push(RouteNames.doctorDetail, extra: doctor);
    if (mounted) {
      _appointmentsBloc.add(const AppointmentsFetchRequested());
    }
  }

  Future<void> _openAppointment(AppointmentEntity appointment) async {
    await context.push(RouteNames.appointmentDetail, extra: appointment);
    if (mounted) _appointmentsBloc.add(const AppointmentsFetchRequested());
  }

  @override
  Widget build(BuildContext context) {
    // Real keyboard height. The Scaffold below is told there is no keyboard,
    // so it never resizes and the AI button stays exactly where it is.
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;

    // The shell around this page also shrinks when the keyboard opens. We measure how
    // much (against the keyboard-closed height) and push the button back down by it.
    return LayoutBuilder(
      builder: (context, box) {
        if (View.of(context).viewInsets.bottom == 0 || _fullHeight == 0) {
          _fullHeight = box.maxHeight;
        }
        final lift = (_fullHeight - box.maxHeight).clamp(0.0, double.infinity);

        return MediaQuery(
          data: MediaQuery.of(context).copyWith(viewInsets: EdgeInsets.zero),
          child: SafeScaffold(


            floatingActionButton: Padding(
              // 36px upper lift (real layout,   whole button tappable)
              padding: EdgeInsets.only(bottom: (36 - lift).clamp(0.0, double.infinity)),
              child: SizedBox(
                width: 46,
                height: 46,
                child: FloatingActionButton(
                  onPressed: () {
                    if (!mounted) return;
                    context.push(RouteNames.aiAssistant);
                  },
                  backgroundColor: AppColors.primary,
                  shape: const CircleBorder(),
                  child: const Icon(
                    Icons.smart_toy_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
              ),
            ),

            body: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.fromLTRB(16, 20, 16, 90 + keyboard),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 36),
                  Padding(
                    padding: const EdgeInsets.only(left: 16),
                    child: Text.rich(
                      TextSpan(
                        text: 'How are you feeling today? ',
                        style: AppTextStyles.bodySmall().copyWith(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                        ),
                        children: const [TextSpan(text: '👋', style: TextStyle(fontSize: 18))],
                      ),
                      textAlign: TextAlign.left,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _buildSearchBar(),
                  if (_query.trim().isNotEmpty) ...[
                    const SizedBox(height: 18),
                    _buildSearchResults(),
                  ] else ...[
                    const SizedBox(height: 44),
                    _SectionHeader(
                      'Upcoming Appointments',
                      actionText: 'View All',
                      onActionTap: () => widget.onNavigateTab?.call(_kTabAppointments),
                    ),
                    const SizedBox(height: 20),
                    _buildUpcoming(),
                    const SizedBox(height: 32),
                    _SectionHeader('Categories', actionText: 'View All', onActionTap: _showAllCategories),
                    const SizedBox(height: 30),
                    _buildCategories(),
                  ],
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final name = state is AuthAuthenticated
            ? (state.user.firstName ?? 'Patient')
            : 'Patient';

        return Row(
          children: [
            CircleAvatar(
              radius: 19.5,
              backgroundColor: AppColors.primaryDark,
              child: Text(
                name.isNotEmpty ? name[0].toUpperCase() : 'P',
                style: AppTextStyles.h3(color: Colors.white)
                    .copyWith(fontSize: 13, fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.h2().copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  height: 1.2,
                ),
              ),
            ),
            IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
              icon: const Stack(
                children: [
                  Icon(
                    Icons.notifications_none_rounded,
                    size: 25,
                    color: AppColors.textPrimary,
                  ),
                  Positioned(
                    right: 1,
                    top: 1,
                    child: CircleAvatar(radius: 3, backgroundColor: AppColors.error),
                  ),
                ],
              ),
              onPressed: () => context.push(RouteNames.notifications),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSearchBar() {
    final hint = AppColors.textSecondary.withValues(alpha: 0.5);

    return Container(
      height: 42,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: AppColors.textSecondary.withValues(alpha: 0.2)),
      ),
      child: TextField(
        controller: _searchController,
        textAlignVertical: TextAlignVertical.center,
        textInputAction: TextInputAction.search,
        onChanged: _onSearchChanged,
        style: AppTextStyles.bodySmall(color: AppColors.textPrimary)
            .copyWith(fontSize: 14),
        decoration: InputDecoration(
          hintText: 'Search',
          hintStyle: AppTextStyles.bodySmall(
            color: AppColors.textSecondary.withValues(alpha: 0.45),
          ).copyWith(fontSize: 12, fontWeight: FontWeight.w400),
          prefixIcon: Icon(Icons.search_rounded, size: 18, color: hint),
          suffixIcon: _query.isEmpty
              ? null
              : IconButton(
            icon: Icon(Icons.close_rounded, size: 17, color: hint),
            onPressed: _clearSearch,
          ),
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          disabledBorder: InputBorder.none,
          errorBorder: InputBorder.none,
          focusedErrorBorder: InputBorder.none,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }

  Widget _buildSearchResults() {
    return BlocBuilder<DoctorsBloc, DoctorsState>(
      bloc: _doctorsBloc,
      builder: (context, state) {
        if (state is DoctorsFailureState) return _Message(state.message);

        if (state is DoctorsLoaded) {
          final query = _query.trim().toLowerCase();
          _deptNames = {for (final d in state.departments) d.id: d.name};
          _lastDoctors = state.doctors.where((doctor) {
            final name = doctor.name
                .trim()
                .replaceFirst(
              RegExp(r'^(dr\.?|doctor)\s+', caseSensitive: false),
              '',
            );
            final firstName = name.split(RegExp(r'\s+')).first.toLowerCase();
            final department = _deptOf(doctor).trim().toLowerCase();
            // Only the first letter(s) of the doctor's first name or the department count
            return firstName.startsWith(query) || department.startsWith(query);
          }).toList();
          if (_lastDoctors.isEmpty) return const _Message('No doctors found');
        }

        final loading = state is! DoctorsLoaded;
        if (loading && _lastDoctors.isEmpty) return const _Loader(height: 70);

        return Column(
          children: [
            for (final d in _lastDoctors)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _Card(
                  onTap: () => _openDoctor(d),
                  child: _PersonRow(
                    name: d.name,
                    subtitle: [_deptOf(d), d.hospitalName]
                        .where((e) => e.trim().isNotEmpty)
                        .join(' • '),
                    avatarUrl: d.avatarUrl,
                    trailing: const Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  // Sort key for the upcoming cards: date first, then time (read from the displayed strings)
  DateTime _when(AppointmentEntity a) {
    final d = RegExp(r'(\d{1,2})\s+([A-Za-z]{3})\w*,?\s*(\d{4})?').firstMatch(a.displayDateOnly);
    final t = RegExp(r'(\d{1,2}):(\d{2})\s*([AaPp])').firstMatch(a.displayTime);
    if (d == null || t == null) return DateTime(9999);
    final month = 'janfebmaraprmayjunjulaugsepoctnovdec'.indexOf(d[2]!.toLowerCase()) ~/ 3 + 1;
    final hour = int.parse(t[1]!) % 12 + (t[3]!.toLowerCase() == 'p' ? 12 : 0);
    return DateTime(int.parse(d[3] ?? '${DateTime.now().year}'), month, int.parse(d[1]!), hour, int.parse(t[2]!));
  }

  Widget _buildUpcoming() {
    return BlocConsumer<AppointmentsBloc, AppointmentsState>(
      bloc: _appointmentsBloc,
      listener: (context, state) {
        // Update the Home cache only when the Upcoming request succeeds.
        // Completed/Cancelled loading must never clear the Home cards.
        if (state is AppointmentsLoaded && state.activeStatus == 'upcoming') {
          _upcomingAppointments = state.appointments;
          _hasLoadedUpcoming = true;
        }
      },
      builder: (context, state) {
        if (!_hasLoadedUpcoming) {
          if (state is AppointmentsFailureState) {
            return _Message(state.message);
          }
          return const _Loader();
        }

        // Keep showing the last successful Upcoming list while any refresh runs.
        // Only today and later dates are shown, nearest first.
        final today = DateUtils.dateOnly(DateTime.now());
        final list = ([..._upcomingAppointments.where((a) => !_when(a).isBefore(today))]
          ..sort((a, b) => _when(a).compareTo(_when(b))));
        if (list.isEmpty) return const _Message('No upcoming appointments');

        // Full-width card per page; cards are nudged apart by 12px only while swiping
        return SizedBox(
          height: 108,
          child: PageView.builder(
            controller: _pageController,
            itemCount: list.length,
            itemBuilder: (context, i) => AnimatedBuilder(
              animation: _pageController,
              builder: (context, child) {
                final ready = _pageController.hasClients &&
                    _pageController.position.haveDimensions;
                final page = ready ? (_pageController.page ?? 0.0) : 0.0;
                return Transform.translate(offset: Offset((i - page) * 12, 0), child: child);
              },
              child: _AppointmentCard(
                appointment: list[i],
                onTap: () => _openAppointment(list[i]),
              ),
            ),
          ),
        );
      },
    );
  }

  // Categories: chips are grouped into pages that each fit the card width. Every page
  // starts on the cards' left edge and the PageView clips on the cards' edges.
  List<List<String>> _pageCategories(List<String> names, double maxWidth) {
    final style = AppTextStyles.bodySmall(color: Colors.white)
        .copyWith(fontSize: 12, fontWeight: FontWeight.w600);
    final pages = <List<String>>[[]];
    var used = 0.0;
    for (final n in names) {
      final w = (TextPainter(
        text: TextSpan(text: n, style: style),
        textDirection: TextDirection.ltr,
        textScaler: MediaQuery.textScalerOf(context),
      )..layout()).width.ceilToDouble() + 30; // text + 2 x 14 padding + 2 safety
      if (pages.last.isNotEmpty && used + 10 + w > maxWidth) {
        pages.add([]);
        used = 0;
      }
      used += (pages.last.isEmpty ? 0 : 10) + w;
      pages.last.add(n);
    }
    return pages;
  }

  Widget _chip(String label) => Container(
    height: 38,
    padding: const EdgeInsets.symmetric(horizontal: 14),
    decoration: BoxDecoration(
      color: AppColors.primary,
      borderRadius: BorderRadius.circular(24),
    ),
    child: Center(
      widthFactor: 1,
      child: Text(
        label,
        style: AppTextStyles.bodySmall(color: Colors.white)
            .copyWith(fontSize: 12, fontWeight: FontWeight.w600),
      ),
    ),
  );

  // "View All" for Categories: every department in a bottom sheet
  void _showAllCategories() {
    final s = _doctorsBloc.state;
    if (s is! DoctorsLoaded) return;
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [for (final d in s.departments) _chip(d.name)],
          ),
        ),
      ),
    );
  }

  Widget _buildCategories() {
    return BlocBuilder<DoctorsBloc, DoctorsState>(
      bloc: _doctorsBloc,
      builder: (context, state) {
        if (state is! DoctorsLoaded || state.departments.isEmpty) {
          return const SizedBox();
        }

        return LayoutBuilder(
          builder: (context, box) {
            final pages = _pageCategories(
              state.departments.map((d) => d.name).toList(),
              box.maxWidth,
            );
            return SizedBox(
              height: 38,
              child: PageView.builder(
                controller: _catController,
                itemCount: pages.length,
                // Full pages spread edge-to-edge, last page left-aligned; pages are
                // nudged 12px apart while swiping so chips of two pages never touch.
                itemBuilder: (context, p) {
                  final spread = p < pages.length - 1;
                  return AnimatedBuilder(
                    animation: _catController,
                    builder: (context, child) {
                      final c = _catController;
                      final page = c.hasClients && c.position.haveDimensions ? (c.page ?? 0.0) : 0.0;
                      return Transform.translate(offset: Offset((p - page) * 12, 0), child: child);
                    },
                    child: Row(
                      mainAxisAlignment:
                      spread ? MainAxisAlignment.spaceBetween : MainAxisAlignment.start,
                      children: [
                        for (var i = 0; i < pages[p].length; i++) ...[
                          if (i > 0 && !spread) const SizedBox(width: 10),
                          _chip(pages[p][i]),
                        ],
                      ],
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}

class _Message extends StatelessWidget {
  final String text;

  const _Message(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Center(
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: AppTextStyles.bodySmall(color: AppColors.textSecondary)
              .copyWith(fontSize: 12),
        ),
      ),
    );
  }
}

class _Loader extends StatelessWidget {
  final double height;

  const _Loader({this.height = 108});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: const Center(
        child: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;
  final EdgeInsets padding;

  const _Card({
    required this.child,
    required this.onTap,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: child,
      ),
    );
  }
}

// Avatar + title + subtitle + trailing widget, shared by doctor and appointment cards
class _PersonRow extends StatelessWidget {
  final String name, subtitle;
  final String? avatarUrl;
  final Widget trailing;
  final bool large;

  const _PersonRow({
    required this.name,
    required this.subtitle,
    required this.trailing,
    this.avatarUrl,
    this.large = false,
  });

  @override
  Widget build(BuildContext context) {
    final url = avatarUrl;
    final hasAvatar = url != null && url.isNotEmpty;

    return Row(
      children: [
        CircleAvatar(
          radius: large ? 20 : 17,
          backgroundColor: AppColors.gradientStart,
          backgroundImage: hasAvatar ? NetworkImage(url) : null,
          child: hasAvatar
              ? null
              : Icon(Icons.person, color: AppColors.primary, size: large ? 22 : 19),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.h3().copyWith(
                  fontSize: large ? 15 : 13,
                  fontWeight: FontWeight.w600,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.bodySmall(color: AppColors.textSecondary)
                    .copyWith(fontSize: large ? 11 : 11, height: 1.2),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        trailing,
      ],
    );
  }
}

class _AppointmentCard extends StatelessWidget {
  final AppointmentEntity appointment;
  final VoidCallback onTap;

  const _AppointmentCard({required this.appointment, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyles.bodySmall(color: AppColors.textPrimary)
        .copyWith(fontSize: 12, height: 1.2);

    Widget iconText(IconData icon, String text) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: AppColors.primary),
        const SizedBox(width: 4),
        Text(text, style: style),
      ],
    );

    return _Card(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _PersonRow(
            large: true,
            name: appointment.doctorName,
            subtitle: appointment.departmentName,
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.info.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                appointment.displayStatus.toUpperCase(),
                style: AppTextStyles.labelTiny(color: AppColors.info)
                    .copyWith(fontSize: 10, fontWeight: FontWeight.w600),
              ),
            ),
          ),
          const Divider(height: 20),
          // Left padding aligns the calendar icon under the avatar
          Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Row(
              children: [
                iconText(
                  Icons.calendar_month_rounded,
                  appointment.displayDateOnly.replaceAll(RegExp(r',?\s*\d{4}$'), ''),
                ),
                const SizedBox(width: 14),
                iconText(Icons.access_time_rounded, appointment.displayTime),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String? actionText;
  final VoidCallback? onActionTap;

  const _SectionHeader(this.title, {this.actionText, this.onActionTap});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.h3()
                .copyWith(fontSize: 15, fontWeight: FontWeight.w700, height: 1.2),
          ),
        ),
        if (actionText != null)
          GestureDetector(
            onTap: onActionTap,
            child: Padding(
              padding: const EdgeInsets.only(left: 6),
              child: Text(
                actionText!,
                style: AppTextStyles.bodySmall(color: AppColors.primary)
                    .copyWith(fontSize: 12, fontWeight: FontWeight.w600, height: 1.2),
              ),
            ),
          ),
      ],
    );
  }
}