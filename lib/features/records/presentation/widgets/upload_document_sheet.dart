import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:health192_patient/core/network/dio_client.dart';
import 'package:health192_patient/features/records/domain/entities/upload_report_entity.dart';
import 'package:health192_patient/features/records/presentation/bloc/records_bloc.dart';
import 'package:health192_patient/features/records/presentation/bloc/records_event.dart';
import 'package:health192_patient/features/records/presentation/bloc/records_state.dart';

import 'package:health192_patient/shared/theme/app_colors.dart';
import 'package:health192_patient/shared/theme/app_radius.dart';
import 'package:health192_patient/shared/theme/app_spacing.dart';
import 'package:health192_patient/shared/theme/app_text_styles.dart';

import 'package:health192_patient/shared/widgets/buttons/app_primary_button.dart';
import 'package:health192_patient/shared/widgets/feedback/app_snackbar.dart';

import '../pages/document_preview_page.dart';

class UploadDocumentSheet extends StatefulWidget {
  const UploadDocumentSheet({
    super.key,
  });

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const UploadDocumentSheet(),
    );
  }

  @override
  State<UploadDocumentSheet> createState() =>
      _UploadDocumentSheetState();
}

class _UploadDocumentSheetState
    extends State<UploadDocumentSheet> {
  String? _selectedFileName;
  String? _selectedFilePath;

  UploadReportEntity? _uploadedReport;

  Future<void> _pickFile() async {
    try {
      final result =
      await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: [
          'pdf',
          'png',
          'jpg',
          'jpeg',
        ],
        allowMultiple: false,
      );

      if (result == null ||
          result.files.isEmpty) {
        return;
      }

      final file = result.files.first;

      if (file.path == null ||
          file.path!.isEmpty) {
        if (!mounted) {
          return;
        }

        AppSnackBar.showError(
          context,
          'Unable to access the selected file.',
        );

        return;
      }

      setState(() {
        _selectedFileName = file.name;
        _selectedFilePath = file.path;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }

      AppSnackBar.showError(
        context,
        'Unable to select the file.',
      );
    }
  }

  void _onUploadPressed() {
    if (_selectedFilePath == null ||
        _selectedFilePath!.isEmpty) {
      AppSnackBar.showError(
        context,
        'Please select a document file.',
      );

      return;
    }

    context.read<RecordsBloc>().add(
      RecordUploadRequested(
        filePath: _selectedFilePath!,
      ),
    );
  }

  void _openUploadedReport(
      UploadReportEntity report) {
    if (report.fileUrl.isEmpty) {
      AppSnackBar.showError(
        context,
        'Preview is not available.',
      );

      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DocumentPreviewPage(
          title: report.title.isEmpty
              ? 'Uploaded Report'
              : report.title,
          category: report.category,
          date: report.createdAt,
          fileUrl: report.fileUrl,
          dio: context.read<DioClient>().dio,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<RecordsBloc, RecordsState>(
      listener: (context, state) {
        if (state is LatestUploadedReportLoaded) {
          setState(() {
            _uploadedReport = state.report;
          });
        }

        if (state is RecordUploadSuccess) {
          setState(() {
            _uploadedReport = state.report;
            _selectedFileName = null;
            _selectedFilePath = null;
          });

          AppSnackBar.showSuccess(
            context,
            'Report uploaded successfully.',
          );
        }

        if (state is RecordsFailureState) {
          AppSnackBar.showError(
            context,
            state.message,
          );
        }
      },
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context)
              .viewInsets
              .bottom,
        ),
        child: Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(
                AppRadius.card,
              ),
            ),
          ),
          padding: const EdgeInsets.all(
            AppSpacing.lg,
          ),
          child: ListView(
            shrinkWrap: true,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.textSecondary
                        .withOpacity(0.3),
                    borderRadius:
                    BorderRadius.circular(4),
                  ),
                ),
              ),

              const SizedBox(
                height: AppSpacing.lg,
              ),

              Text(
                'Upload Medical Report',
                style: AppTextStyles.h2(),
              ),

              const SizedBox(
                height: AppSpacing.xs,
              ),

              Text(
                'Upload your medical report securely.',
                style: AppTextStyles.bodyMedium(
                  color: AppColors.textSecondary,
                ),
              ),

              const SizedBox(
                height: AppSpacing.lg,
              ),

              GestureDetector(
                onTap: _pickFile,
                child: Container(
                  width: double.infinity,
                  padding:
                  const EdgeInsets.all(
                    AppSpacing.lg,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: AppColors.border,
                    ),
                    borderRadius:
                    BorderRadius.circular(
                      AppRadius.card,
                    ),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons
                            .cloud_upload_outlined,
                        size: 42,
                      ),
                      const SizedBox(
                        height: AppSpacing.sm,
                      ),
                      Text(
                        _selectedFileName ??
                            'Select medical report',
                        textAlign:
                        TextAlign.center,
                        style:
                        AppTextStyles.bodyMedium(),
                      ),
                      const SizedBox(
                        height: AppSpacing.xs,
                      ),
                      Text(
                        'PDF, PNG, JPG or JPEG',
                        style:
                        AppTextStyles.caption(
                          color: AppColors
                              .textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(
                height: AppSpacing.lg,
              ),

              BlocBuilder<RecordsBloc,
                  RecordsState>(
                builder: (context, state) {
                  return AppPrimaryButton(
                    label: 'Upload Report',
                    isLoading:
                    state is RecordsLoading,
                    onPressed:
                    state is RecordsLoading
                        ? null
                        : _onUploadPressed,
                  );
                },
              ),

              if (_uploadedReport != null) ...[
                const SizedBox(
                  height: AppSpacing.xl,
                ),
                _buildUploadedReportCard(
                  _uploadedReport!,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUploadedReportCard(
      UploadReportEntity report) {
    return GestureDetector(
      onTap: () {
        _openUploadedReport(report);
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(
          AppSpacing.lg,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(
            color: AppColors.border,
          ),
          borderRadius:
          BorderRadius.circular(
            AppRadius.card,
          ),
        ),
        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.description_outlined,
                ),
                const SizedBox(
                  width: AppSpacing.sm,
                ),
                Expanded(
                  child: Text(
                    report.title.isEmpty
                        ? 'Uploaded Report'
                        : report.title,
                    style:
                    AppTextStyles.bodyMedium(),
                  ),
                ),
                const Icon(
                  Icons.chevron_right,
                ),
              ],
            ),

            const SizedBox(
              height: AppSpacing.md,
            ),

            _buildResponseRow(
              'ID',
              report.id,
            ),

            _buildResponseRow(
              'Patient',
              report.patientId,
            ),

            _buildResponseRow(
              'Category',
              report.category,
            ),

            _buildResponseRow(
              'Title',
              report.title,
            ),

            _buildResponseRow(
              'File',
              report.file,
            ),

            _buildResponseRow(
              'Notes',
              report.notes,
            ),

            _buildResponseRow(
              'Uploaded By',
              report.uploadedBy,
            ),

            _buildResponseRow(
              'Created At',
              report.createdAt,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResponseRow(
      String label,
      String value) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: AppSpacing.sm,
      ),
      child: Row(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: AppTextStyles.caption(
                color:
                AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(
            width: AppSpacing.sm,
          ),
          Expanded(
            child: Text(
              value.isEmpty ? '-' : value,
              style:
              AppTextStyles.bodyMedium(),
            ),
          ),
        ],
      ),
    );
  }
}