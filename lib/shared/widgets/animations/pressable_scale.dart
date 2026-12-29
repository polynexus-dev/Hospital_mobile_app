import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:health192_patient/shared/theme/app_durations.dart';

class PressableScale extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double scaleFactor;
  final bool enableHaptic;

  const PressableScale({
    super.key,
    required this.child,
    this.onTap,
    this.scaleFactor = 0.97,
    this.enableHaptic = true,
  });

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _isPressed = false;

  // Handle the button press-down state and optional haptic feedback.
  void _onTapDown(TapDownDetails details) {
    if (widget.onTap == null) return;

    setState(() => _isPressed = true);

    if (widget.enableHaptic) {
      HapticFeedback.lightImpact();
    }
  }

  // Reset the pressed state when the tap is completed.
  void _onTapUp(TapUpDetails details) {
    if (_isPressed) {
      setState(() => _isPressed = false);
    }
  }

  // Reset the pressed state if the tap gesture is cancelled.
  void _onTapCancel() {
    if (_isPressed) {
      setState(() => _isPressed = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.of(context).disableAnimations;

    // Use a standard gesture detector when animations are disabled or tapping is unavailable.
    if (disableAnimations || widget.onTap == null) {
      return GestureDetector(
        onTap: widget.onTap,
        child: widget.child,
      );
    }

    // Apply the press-scale animation while preserving the widget's original tap behavior.
    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      onTap: widget.onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedScale(
        scale: _isPressed ? widget.scaleFactor : 1.0,
        duration: AppDurations.fast,
        curve: AppDurations.curveFast,
        child: widget.child,
      ),
    );
  }
}