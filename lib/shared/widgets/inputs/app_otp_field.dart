import 'package:flutter/material.dart';
import 'package:health192_patient/shared/theme/app_colors.dart';
import 'package:health192_patient/shared/theme/app_radius.dart';
import 'package:health192_patient/shared/theme/app_text_styles.dart';

class AppOtpField extends StatefulWidget {
  final int length;
  final String? initialValue;
  final ValueChanged<String> onCompleted;
  final ValueChanged<String>? onChanged;

  const AppOtpField({
    super.key,
    this.length = 6,
    this.initialValue,
    required this.onCompleted,
    this.onChanged,
  });

  @override
  State<AppOtpField> createState() => _AppOtpFieldState();
}

class _AppOtpFieldState extends State<AppOtpField> {
  late List<TextEditingController> _controllers;
  late List<FocusNode> _focusNodes;

  @override
  void initState() {
    super.initState();

    // Initialize each OTP box with its corresponding initial digit.
    _controllers = List.generate(widget.length, (i) {
      final initialChar =
      (widget.initialValue != null &&
          i < widget.initialValue!.length)
          ? widget.initialValue![i]
          : '';

      return TextEditingController(text: initialChar);
    });

    // Create a separate focus node for each OTP input box.
    _focusNodes = List.generate(
      widget.length,
          (_) => FocusNode(),
    );
  }

  @override
  void dispose() {
    // Release all text controllers and focus nodes when the widget is removed.
    for (var c in _controllers) {
      c.dispose();
    }

    for (var f in _focusNodes) {
      f.dispose();
    }

    super.dispose();
  }

  // Handle OTP input, move focus between boxes, and notify the parent of changes.
  void _onTextChange(int index, String value) {
    if (value.length == 1) {
      if (index < widget.length - 1) {
        _focusNodes[index + 1].requestFocus();
      }
    } else if (value.isEmpty) {
      if (index > 0) {
        _focusNodes[index - 1].requestFocus();
      }
    }

    final otp = _controllers.map((c) => c.text).join();

    widget.onChanged?.call(otp);

    // Automatically submit the OTP when all required digits are entered.
    if (otp.length == widget.length) {
      widget.onCompleted(otp);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Calculate the OTP box width from the available screen space to prevent overflow.
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 8.0;

        final boxWidth =
            (constraints.maxWidth - (spacing * (widget.length - 1))) /
                widget.length;

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(
            widget.length,
                (index) => SizedBox(
              width: boxWidth,
              height: 56,
              child: TextFormField(
                controller: _controllers[index],
                focusNode: _focusNodes[index],
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                maxLength: 1,
                style: AppTextStyles.h2(),
                decoration: const InputDecoration(
                  counterText: '',
                  contentPadding: EdgeInsets.zero,
                  filled: true,
                  fillColor: AppColors.inputBackground,
                  border: OutlineInputBorder(
                    borderRadius: AppRadius.borderRadiusInput,
                    borderSide: BorderSide(
                      color: AppColors.border,
                      width: 1.5,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: AppRadius.borderRadiusInput,
                    borderSide: BorderSide(
                      color: AppColors.primary,
                      width: 2,
                    ),
                  ),
                ),
                onChanged: (val) => _onTextChange(index, val),
              ),
            ),
          ),
        );
      },
    );
  }
}