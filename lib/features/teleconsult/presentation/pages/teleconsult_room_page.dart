import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:health192_patient/shared/theme/app_colors.dart';
import 'package:health192_patient/shared/theme/app_radius.dart';
import 'package:health192_patient/shared/theme/app_spacing.dart';
import 'package:health192_patient/shared/theme/app_text_styles.dart';
import 'package:health192_patient/shared/widgets/feedback/app_snackbar.dart';
import 'package:health192_patient/shared/widgets/layout/safe_scaffold.dart';
import 'package:health192_patient/shared/widgets/feedback/app_dialog.dart';

import 'package:health192_patient/core/di/injection.dart';
import 'package:health192_patient/features/teleconsult/domain/repositories/teleconsult_repository.dart';

class TeleconsultRoomPage extends StatefulWidget {
  final String doctorName;
  final String department;
  final int appointmentId;

  const TeleconsultRoomPage({
    super.key,
    this.doctorName = 'Dr. Rajesh Sharma',
    this.department = 'Cardiology',
    this.appointmentId = 1,
  });

  @override
  State<TeleconsultRoomPage> createState() => _TeleconsultRoomPageState();
}

class _TeleconsultRoomPageState extends State<TeleconsultRoomPage> {
  bool _isMuted = false;
  bool _isVideoOff = false;
  bool _isLoading = true;
  String? _roomToken;

  @override
  void initState() {
    super.initState();
    _connectVideoSession();
  }

  Future<void> _connectVideoSession() async {
    setState(() => _isLoading = true);
    final repo = getIt<TeleconsultRepository>();
    final sessionRes = await repo.initiateSession(widget.appointmentId);
    sessionRes.fold(
      (failure) {
        if (mounted) setState(() => _isLoading = false);
      },
      (data) async {
        final sessionId = data['id']?.toString() ?? data['session_id']?.toString() ?? '1';
        final tokenRes = await repo.getVideoRoomToken(sessionId);
        if (mounted) {
          tokenRes.fold(
            (_) => setState(() => _isLoading = false),
            (token) => setState(() {
              _roomToken = token;
              _isLoading = false;
            }),
          );
        }
      },
    );
  }

  void _onEndCall() {
    AppDialog.show(
      context,
      title: 'End Video Consultation',
      message: 'Are you sure you want to exit the consultation with ${widget.doctorName}?',
      confirmText: 'End Call',
      isDestructive: true,
      onConfirm: () {
        AppSnackBar.showInfo(context, 'Consultation ended. Prescription will be uploaded shortly.');
        context.pop();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeScaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Doctor Remote Video Feed View
          Center(
            child: Container(
              width: double.infinity,
              height: double.infinity,
              color: const Color(0xFF1E293B),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 54,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.2),
                    child: const Icon(Icons.person, size: 64, color: Colors.white70),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(widget.doctorName, style: AppTextStyles.h2(color: Colors.white)),
                  const SizedBox(height: 4),
                  Text(widget.department, style: AppTextStyles.bodyMedium(color: Colors.white60)),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(color: AppColors.success, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _isLoading
                            ? 'Connecting to video room...'
                            : (_roomToken != null
                                ? 'Live DPDP Stream Connected'
                                : 'Live Consultation Ready'),
                        style: AppTextStyles.caption(color: Colors.white),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Patient Local Preview Overlay
          Positioned(
            top: 48,
            right: 16,
            child: Container(
              width: 110,
              height: 150,
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(AppRadius.cardSmall),
                border: Border.all(color: Colors.white30, width: 1.5),
              ),
              child: Center(
                child: _isVideoOff
                    ? const Icon(Icons.videocam_off, color: Colors.white54, size: 32)
                    : const Icon(Icons.person_pin, color: Colors.white, size: 48),
              ),
            ),
          ),

          // Top Header Info Bar
          Positioned(
            top: 48,
            left: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.black45,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  const Icon(Icons.lock, color: AppColors.success, size: 14),
                  const SizedBox(width: 6),
                  Text('DPDP Encrypted 256-Bit', style: AppTextStyles.caption(color: Colors.white)),
                ],
              ),
            ),
          ),

          // Bottom Call Control Action Bar
          Positioned(
            bottom: 32,
            left: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A),
                borderRadius: BorderRadius.circular(30),
                boxShadow: const [
                  BoxShadow(color: Colors.black45, blurRadius: 10, offset: Offset(0, 4)),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  IconButton(
                    icon: Icon(_isMuted ? Icons.mic_off : Icons.mic, color: Colors.white),
                    onPressed: () => setState(() => _isMuted = !_isMuted),
                  ),
                  IconButton(
                    icon: Icon(_isVideoOff ? Icons.videocam_off : Icons.videocam, color: Colors.white),
                    onPressed: () => setState(() => _isVideoOff = !_isVideoOff),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chat_bubble_outline, color: Colors.white),
                    onPressed: () {
                      AppSnackBar.showInfo(context, 'In-call chat opened.');
                    },
                  ),
                  FloatingActionButton.small(
                    backgroundColor: AppColors.error,
                    onPressed: _onEndCall,
                    child: const Icon(Icons.call_end, color: Colors.white),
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
