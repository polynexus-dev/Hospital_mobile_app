import 'package:flutter/material.dart';

import 'package:health192_patient/features/doctors/domain/entities/doctor_entity.dart';
import 'package:health192_patient/features/doctors/domain/entities/doctor_slot_entity.dart';
import 'package:health192_patient/shared/theme/app_colors.dart';

class BookingReviewSummaryPage extends StatefulWidget {
  final DoctorEntity doctor;
  final String hospitalName;
  final String hospitalLocation;
  final DateTime selectedDate;
  final DoctorSlotEntity selectedSlot;
  final String selectedMode;
  final String bookingFor;
  final VoidCallback onPayNow;

  /// Opens the payment gateway. Return true only when payment succeeds.
  final Future<bool> Function()? onOnlinePayment;

  const BookingReviewSummaryPage({
    super.key,
    required this.doctor,
    required this.hospitalName,
    required this.hospitalLocation,
    required this.selectedDate,
    required this.selectedSlot,
    required this.selectedMode,
    required this.bookingFor,
    required this.onPayNow,
    this.onOnlinePayment,
  });

  @override
  State<BookingReviewSummaryPage> createState() =>
      _BookingReviewSummaryPageState();
}

class _BookingReviewSummaryPageState extends State<BookingReviewSummaryPage> {
  String? _paymentMethod;
  bool _isProcessing = false;

  String get _formattedFee => '₹500';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.white,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back,
            color: AppColors.primary,
          ),
        ),
        title: const Text(
          'Review Summary',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDoctorDetails(),
              const SizedBox(height: 12),
              const Divider(color: Colors.black, height: 1),
              const SizedBox(height: 12),
              _buildHeading('Appointment Details'),
              _buildDetailRow(
                'Date :-',
                _formatDate(widget.selectedDate),
              ),
              const SizedBox(height: 12),
              _buildDetailRow(
                'Time :-',
                widget.selectedSlot.displayTime,
              ),
              const SizedBox(height: 12),
              _buildDetailRow('Mode :-', widget.selectedMode),
              const SizedBox(height: 12),
              _buildDetailRow('Booking for :-', widget.bookingFor),
              const SizedBox(height: 12),
              const Divider(color: Colors.black, height: 1),
              const SizedBox(height: 12),
              _buildHeading('Billing Details', bottom: 12),
              _buildAmountRow('Consultation fee :-', _formattedFee),
              const SizedBox(height: 12),
              _buildAmountRow('Total Payable :-', _formattedFee, isTotal: true),
              const SizedBox(height: 12),
              const Divider(color: Colors.black, height: 1),
              const SizedBox(height: 10),
              Row(
                children: [
                  _buildPaymentOption('Cash', 'Pay at clinic'),
                  const Spacer(),
                  _buildPaymentOption('Online', 'Pay online'),
                ],
              ),
              const SizedBox(height: 20),
              Center(
                child: SizedBox(
                  width: 170,
                  height: 34,
                  child: ElevatedButton(
                    onPressed: _isProcessing ? null : _handleBooking,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Book Appointment',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 3),
                        const Icon(
                          Icons.arrow_forward,
                          size: 12,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleBooking() async {
    if (_paymentMethod == null) {
      _showMessage('Please select a payment option');
      return;
    }

    if (_paymentMethod == 'Online') {
      final pay = widget.onOnlinePayment;
      if (pay == null) {
        _showMessage('Online payment is not available yet');
        return;
      }

      setState(() => _isProcessing = true);
      var paid = false;
      try {
        paid = await pay();
      } catch (_) {
        paid = false;
      }
      if (!mounted) return;
      setState(() => _isProcessing = false);

      if (!paid) {
        _showMessage('Payment failed. Appointment not booked');
        return;
      }
    }

    widget.onPayNow();
    Navigator.pop(context);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: const TextStyle(color: Colors.white),
          ),
          backgroundColor: Colors.red,
        ),
      );
  }

  Widget _buildDoctorDetails() {
    final avatarUrl = widget.doctor.avatarUrl;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        CircleAvatar(
          radius: 26,
          backgroundColor: AppColors.gradientStart,
          backgroundImage: avatarUrl != null && avatarUrl.trim().isNotEmpty
              ? NetworkImage(avatarUrl)
              : null,
          child: avatarUrl == null || avatarUrl.trim().isEmpty
              ? const Icon(
            Icons.person,
            size: 28,
            color: AppColors.primary,
          )
              : null,
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.doctor.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${widget.doctor.displayDepartment}, Nagpur',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  height: 1.0,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHeading(String title, {double bottom = 14}) {
    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.black,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAmountRow(
      String label,
      String value, {
        bool isTotal = false,
      }) {
    final style = TextStyle(
      fontSize: 14,
      fontWeight: isTotal ? FontWeight.w700 : FontWeight.w400,
      color: Colors.black,
    );

    return Row(
      children: [
        Expanded(child: Text(label, style: style)),
        Text(
          value,
          style: isTotal ? style : style.copyWith(fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  Widget _buildPaymentOption(String method, String label) {
    final isSelected = _paymentMethod == method;

    return InkWell(
      onTap: () => setState(() => _paymentMethod = method),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
            const SizedBox(width: 7),
            Icon(
              isSelected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: isSelected ? AppColors.primary : Colors.black,
              size: 21,
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return '${date.day.toString().padLeft(2, '0')} '
        '${months[date.month - 1]} ${date.year}';
  }
}
