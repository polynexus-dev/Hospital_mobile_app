import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:health192_patient/core/network/dio_client.dart';
import 'package:health192_patient/shared/widgets/cards/record_tile.dart';
import 'package:health192_patient/shared/widgets/feedback/empty_state.dart';

import '../bloc/records_bloc.dart';
import '../bloc/records_event.dart';
import '../bloc/records_state.dart';
import '../widgets/upload_document_sheet.dart';
import 'document_preview_page.dart';
import 'prescription_detail_page.dart';

class RecordsPage extends StatefulWidget {
  const RecordsPage({
    super.key,
  });

  @override
  State<RecordsPage> createState() => _RecordsPageState();
}

class _RecordsPageState
    extends State<RecordsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();

    _tabController = TabController(
      length: 5,
      vsync: this,
    );

    _tabController.addListener(() {
      if (!_tabController.indexIsChanging && mounted) {
        setState(() {});
        _fetchRecords();
      }
    });

    _fetchRecords();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _fetchRecords() {
    final index = _tabController.index;

    if (index == 0) {
      context.read<RecordsBloc>().add(
        const PrescriptionsFetchRequested(),
      );
    } else if (index == 1) {
      context.read<RecordsBloc>().add(
        const ReportsFetchRequested(
          type: 'lab',
        ),
      );
    } else if (index == 2) {
      context.read<RecordsBloc>().add(
        const VisitsFetchRequested(),
      );
    } else if (index == 3) {
      context.read<RecordsBloc>().add(
        const UploadedDocumentsFetchRequested(),
      );
    } else if (index == 4) {
      context.read<RecordsBloc>().add(
        const LatestUploadedReportFetchRequested(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Medical Records',
        ),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          padding: EdgeInsets.zero,
          tabs: const [
            Tab(
              text: 'Prescriptions',
            ),
            Tab(
              text: 'Lab Reports',
            ),
            Tab(
              text: 'Visit History',
            ),
            Tab(
              text: 'Other Documents',
            ),
            Tab(
              text: 'Upload Report',
            ),
          ],
        ),
      ),
      body: BlocBuilder<RecordsBloc, RecordsState>(
        builder: (context, state) {
          final currentTab = _tabController.index;

          if (currentTab == 4) {
            return const UploadDocumentSheet();
          }

          if (state is RecordsLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (state is RecordsFailureState) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  state.message,
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (state is PrescriptionsLoaded) {
            if (state.prescriptions.isEmpty) {
              return const EmptyState(
                title: 'No Prescriptions Found',
                subtitle:
                'Your doctor prescriptions will appear here.',
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: state.prescriptions.length,
              itemBuilder: (context, index) {
                final prescription =
                state.prescriptions[index];

                return RecordTile(
                  title: prescription.doctorName,
                  subtitle: prescription.hospitalName,
                  date: prescription.date,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            PrescriptionDetailPage(
                              prescription: prescription,
                            ),
                      ),
                    );
                  },
                );
              },
            );
          }

          if (state is ReportsLoaded) {
            if (state.reports.isEmpty) {
              return const EmptyState(
                title: 'No Lab Reports Found',
                subtitle:
                'Your lab reports will appear here.',
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: state.reports.length,
              itemBuilder: (context, index) {
                final report = state.reports[index];

                return RecordTile(
                  title: report.title.isEmpty
                      ? 'Lab Report'
                      : report.title,
                  subtitle: report.category,
                  date: report.date,
                  onTap: () {
                    if (report.fileUrl.isEmpty) {
                      return;
                    }

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            DocumentPreviewPage(
                              title: report.title.isEmpty
                                  ? 'Lab Report'
                                  : report.title,
                              category: report.category,
                              date: report.date,
                              fileUrl: report.fileUrl,
                              dio: context
                                  .read<DioClient>()
                                  .dio,
                            ),
                      ),
                    );
                  },
                );
              },
            );
          }

          if (state is VisitsLoaded) {
            if (state.visits.isEmpty) {
              return const EmptyState(
                title: 'No Visit History Found',
                subtitle:
                'Your visit history will appear here.',
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: state.visits.length,
              itemBuilder: (context, index) {
                final visit = state.visits[index];

                return Card(
                  child: ListTile(
                    title: Text(
                      visit['doctor_name']?.toString() ??
                          'Doctor Visit',
                    ),
                    subtitle: Text(
                      visit['hospital_name']?.toString() ??
                          '',
                    ),
                    trailing: Text(
                      visit['date']?.toString() ?? '',
                    ),
                  ),
                );
              },
            );
          }

          if (state is UploadedDocumentsLoaded) {
            if (state.documents.isEmpty) {
              return const EmptyState(
                title: 'No Documents Found',
                subtitle:
                'Your uploaded health documents will appear here.',
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: state.documents.length,
              itemBuilder: (context, index) {
                final document = state.documents[index];

                return RecordTile(
                  title: document.title.isEmpty
                      ? 'Uploaded Document'
                      : document.title,
                  subtitle: document.category,
                  date: document.date,
                  onTap: () {
                    if (document.fileUrl.isEmpty) {
                      return;
                    }

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            DocumentPreviewPage(
                              title: document.title.isEmpty
                                  ? 'Uploaded Document'
                                  : document.title,
                              category: document.category,
                              date: document.date,
                              fileUrl: document.fileUrl,
                              dio: context
                                  .read<DioClient>()
                                  .dio,
                            ),
                      ),
                    );
                  },
                );
              },
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}