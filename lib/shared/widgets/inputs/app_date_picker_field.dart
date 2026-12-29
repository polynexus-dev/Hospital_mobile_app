
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:health192_patient/shared/widgets/inputs/app_text_field.dart';

class AppDatePickerField extends StatelessWidget {
  final String? label;
  final String? hintText;
  final DateTime? selectedDate;
  final ValueChanged<DateTime> onDateSelected;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final bool compact;

  const AppDatePickerField({
    super.key,
    this.label,
    this.hintText = 'YYYY-MM-DD',
    this.selectedDate,
    required this.onDateSelected,
    this.firstDate,
    this.lastDate,
    this.compact = false,
  });

  Future<void> _openDatePicker(BuildContext context) async {
    final now = DateTime.now();

    final minimumDate = firstDate ?? DateTime(1900);
    final maximumDate = lastDate ?? DateTime(2100);

    DateTime initialDate = selectedDate ?? now;

    if (initialDate.isBefore(minimumDate)) {
      initialDate = minimumDate;
    } else if (initialDate.isAfter(maximumDate)) {
      initialDate = maximumDate;
    }

    final pickedDate = await showDialog<DateTime>(
      context: context,
      builder: (dialogContext) {
        return _CompactDatePickerDialog(
          initialDate: initialDate,
          firstDate: minimumDate,
          lastDate: maximumDate,
        );
      },
    );

    if (pickedDate != null) {
      onDateSelected(pickedDate);
    }
  }

  @override
  Widget build(BuildContext context) {
    final formatted = selectedDate != null
        ? DateFormat('yyyy-MM-dd').format(selectedDate!)
        : '';

    return AppTextField(
      label: label,
      hintText: hintText,
      controller: TextEditingController(text: formatted),
      readOnly: true,
      compact: compact,
      suffixIcon: const Icon(Icons.calendar_today_rounded),
      onTap: () => _openDatePicker(context),
    );
  }
}

class _CompactDatePickerDialog extends StatefulWidget {
  final DateTime initialDate;
  final DateTime firstDate;
  final DateTime lastDate;

  const _CompactDatePickerDialog({
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
  });

  @override
  State<_CompactDatePickerDialog> createState() =>
      _CompactDatePickerDialogState();
}

class _CompactDatePickerDialogState
    extends State<_CompactDatePickerDialog> {
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.initialDate;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    return Dialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(
        horizontal: 28,
        vertical: 24,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Select date',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade700,
                ),
              ),
            ),

            const SizedBox(height: 9),

            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                DateFormat('EEE, MMM d').format(_selectedDate),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w400,
                  color: Colors.black87,
                ),
              ),
            ),

            const Divider(height: 18, thickness: 0.6),

            Theme(
              data: theme.copyWith(
                colorScheme: theme.colorScheme.copyWith(
                  primary: primaryColor,
                  onPrimary: Colors.white,
                ),
                textTheme: theme.textTheme.copyWith(
                  titleSmall: const TextStyle(
                    fontSize: 17,
                    color: Colors.black87,
                  ),
                  titleMedium: const TextStyle(
                    fontSize: 20,
                    color: Colors.black87,
                  ),
                  bodySmall: const TextStyle(
                    fontSize: 16,
                    color: Colors.black87,
                  ),
                  bodyMedium: const TextStyle(
                    fontSize: 17,
                    color: Colors.black87,
                  ),
                  labelSmall: const TextStyle(
                    fontSize: 15,
                    color: Colors.black87,
                  ),
                ),
                datePickerTheme: const DatePickerThemeData(
                  headerHeadlineStyle: TextStyle(
                    fontSize: 23,
                    color: Colors.black87,
                  ),
                  headerHelpStyle: TextStyle(
                    fontSize: 13,
                    color: Colors.black87,
                  ),
                  weekdayStyle: TextStyle(
                    fontSize: 16,
                    color: Colors.black87,
                  ),
                  dayStyle: TextStyle(
                    fontSize: 17,
                    color: Colors.black87,
                  ),
                  yearStyle: TextStyle(
                    fontSize: 17,
                    color: Colors.black87,
                  ),
                ),
              ),
              child: ClipRect(
                child: SizedBox(
                  width: 300,
                  height: 260,
                  child: OverflowBox(
                    alignment: Alignment.topCenter,
                    minWidth: 300,
                    maxWidth: 300,
                    minHeight: 280,
                    maxHeight: 280,
                    child: SizedBox(
                      width: 300,
                      height: 280,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: SizedBox(
                          width: 336,
                          height: 336,
                          child: CalendarDatePicker(
                            initialDate: _selectedDate,
                            firstDate: widget.firstDate,
                            lastDate: widget.lastDate,
                            onDateChanged: (date) {
                              setState(() {
                                _selectedDate = date;
                              });
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 2),

            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: primaryColor,
                    minimumSize: const Size(48, 34),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(fontSize: 13),
                  ),
                ),
                const SizedBox(width: 4),
                TextButton(
                  onPressed: () {
                    Navigator.pop(context, _selectedDate);
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: primaryColor,
                    minimumSize: const Size(42, 34),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    'OK',
                    style: TextStyle(fontSize: 13),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

