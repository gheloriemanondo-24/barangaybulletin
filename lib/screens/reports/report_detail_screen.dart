import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';
import '../../models/issue_report.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_strings.dart';
import '../../widgets/app_widgets.dart';
import 'report_form_screen.dart';

class ReportDetailScreen extends StatefulWidget {
  final IssueReport report;

  const ReportDetailScreen({super.key, required this.report});

  @override
  State<ReportDetailScreen> createState() => _ReportDetailScreenState();
}

class _ReportDetailScreenState extends State<ReportDetailScreen> {
  late IssueReport _report;

  @override
  void initState() {
    super.initState();
    _report = widget.report;
  }

  Future<void> _openEdit() async {
    final result = await Navigator.push<IssueReport>(
      context,
      MaterialPageRoute(builder: (_) => ReportFormScreen(report: _report)),
    );
    if (result != null) {
      final box = Hive.box<IssueReport>(AppStrings.reportsBox);
      await box.put(result.id, result);
      setState(() => _report = result);
    }
  }

  Future<void> _softDelete() async {
    final confirmed = await showConfirmDialog(
      context,
      title: AppStrings.deleteConfirmTitle,
      body: AppStrings.deleteConfirmBody,
      confirmLabel: 'Archive',
      confirmColor: Colors.orange,
    );
    if (confirmed) {
      final deleted =
          _report.copyWith(isDeleted: true, deletedAt: DateTime.now());
      final box = Hive.box<IssueReport>(AppStrings.reportsBox);
      await box.put(deleted.id, deleted);
      if (mounted) Navigator.pop(context);
    }
  }

  Future<void> _updateStatus(String newStatus) async {
    final updated = _report.copyWith(status: newStatus);
    final box = Hive.box<IssueReport>(AppStrings.reportsBox);
    await box.put(updated.id, updated);
    setState(() => _report = updated);
  }

  @override
  Widget build(BuildContext context) {
    final dateStr =
        DateFormat('MMMM d, yyyy • h:mm a').format(_report.dateReported);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Issue Report'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: 'Edit',
              onPressed: _openEdit),
          IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Archive',
              onPressed: _softDelete),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      ReportCategoryBadge(label: _report.category),
                      const Spacer(),
                      StatusBadge(status: _report.status),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _report.title,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.schedule,
                          size: 14, color: AppColors.textSecondary),
                      const SizedBox(width: 4),
                      Text(dateStr,
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.textSecondary)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Update Status',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<String>(
                    segments: AppStrings.reportStatuses
                        .map((s) => ButtonSegment<String>(
                              value: s,
                              label:
                                  Text(s, style: const TextStyle(fontSize: 12)),
                            ))
                        .toList(),
                    selected: {_report.status},
                    onSelectionChanged: (newSet) {
                      _updateStatus(newSet.first);
                    },
                    style: ButtonStyle(
                      backgroundColor:
                          WidgetStateProperty.resolveWith((states) {
                        if (states.contains(WidgetState.selected)) {
                          return AppColors.forStatus(_report.status)
                              .withOpacity(0.15);
                        }
                        return null;
                      }),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Description',
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _report.description,
                    style: const TextStyle(
                      fontSize: 15,
                      color: AppColors.textPrimary,
                      height: 1.7,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2))
        ],
      ),
      child: child,
    );
  }
}
