import 'package:flutter/material.dart';

import 'package:health192_patient/shared/theme/app_colors.dart';
import 'package:health192_patient/shared/theme/app_text_styles.dart';
import 'package:health192_patient/shared/widgets/cards/app_card.dart';

class DoctorCard extends StatelessWidget {
  final String name;
  final String qualification;
  final String department;
  final String experience;
  final double rating;
  final String? hospitalName;
  final VoidCallback? onBook;
  final VoidCallback? onTap;

  const DoctorCard({
    super.key,
    required this.name,
    required this.qualification,
    required this.department,
    required this.experience,
    this.rating = 4.8,
    this.hospitalName,
    this.onBook,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ----------------------------------------------------------
          // DOCTOR INFORMATION
          // ----------------------------------------------------------
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.gradientStart,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.person_rounded,
                  size: 22,
                  color: AppColors.primary,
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
                        fontWeight: FontWeight.w600,
                        height: 1.2,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),

                    const SizedBox(height: 3),

                    // Qualification + Department
                    Text(
                      '$qualification • $department',
                      style: AppTextStyles.bodySmall().copyWith(
                        fontSize: 11,
                        height: 1.2,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),

                    // Hospital
                    if (hospitalName != null &&
                        hospitalName!.isNotEmpty) ...[
                      const SizedBox(height: 3),

                      Row(
                        children: [
                          const Icon(
                            Icons.local_hospital_rounded,
                            size: 10,
                            color: AppColors.primary,
                          ),

                          const SizedBox(width: 3),

                          Expanded(
                            child: Text(
                              hospitalName!,
                              style: AppTextStyles.labelTiny(
                                color: AppColors.primaryDark,
                              ).copyWith(
                                fontSize: 10.5,
                                letterSpacing: 0.1,
                                height: 1.2,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],

                    const SizedBox(height: 4),

                    // Rating + Experience
                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          size: 11,
                          color: AppColors.warning,
                        ),

                        const SizedBox(width: 3),

                        Text(
                          '$rating',
                          style: AppTextStyles.bodySmall(
                            color: AppColors.textPrimary,
                          ).copyWith(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            height: 1.2,
                          ),
                        ),

                        const SizedBox(width: 10),

                        Text(
                          '$experience exp',
                          style: AppTextStyles.bodySmall().copyWith(
                            fontSize: 11,
                            height: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          // ----------------------------------------------------------
          // BOOK APPOINTMENT BUTTON
          // ----------------------------------------------------------
          if (onBook != null) ...[
            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              height: 28,
              child: ElevatedButton(
                onPressed: onBook,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryDark,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: EdgeInsets.zero,
                  minimumSize: const Size.fromHeight(28),
                  maximumSize: const Size.fromHeight(28),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(7),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Text(
                      'Book Appointment',
                      maxLines: 1,
                      softWrap: false,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        height: 1.0,
                      ),
                    ),
                    SizedBox(width: 5),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 12,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}