import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';
import '../../models/issue_report.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_strings.dart';
import '../../widgets/app_widgets.dart';
import 'report_detail_screen.dart';
import 'report_form_screen.dart';

class ReportsListScreen extends StatefulWidget {
  const ReportsListScreen({super.key});

  @override
  State<ReportsListScreen> createState() => _ReportsListScreenState();
}

class _ReportsListScreenState extends State<ReportsListScreen> {
  List<IssueReport> _allReports = [];
  List<IssueReport> _filteredReports = [];
  String _selectedStatus = 'All';
  String _selectedCategory = 'All';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    final box = Hive.box<IssueReport>(AppStrings.reportsBox);
    final all = box.values.where((r) => !r.isDeleted).toList();
    // Sort by dateReported descending (newest first)
    all.sort((a, b) => b.dateReported.compareTo(a.dateReported));
    setState(() {
      _allReports = all;
      _applyFilters();
    });
  }

  void _applyFilters() {
    setState(() {
      _filteredReports = _allReports.where((r) {
        // Check status filter
        final statusOk =
            _selectedStatus == 'All' || r.status == _selectedStatus;
        // Check category filter
        final categoryOk =
            _selectedCategory == 'All' || r.category == _selectedCategory;
        // Both must pass
        return statusOk && categoryOk;
      }).toList();
    });
  }

  Future<void> _openCreateForm() async {
    final result = await Navigator.push<IssueReport>(
      context,
      MaterialPageRoute(builder: (_) => const ReportFormScreen(report: null)),
    );
    if (result != null) {
      final box = Hive.box<IssueReport>(AppStrings.reportsBox);
      await box.put(result.id, result);
      _loadData();
    }
  }

  void _openDetail(IssueReport report) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ReportDetailScreen(report: report)),
    ).then((_) => _loadData()); // reload after returning from detail
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Reports'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openCreateForm,
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FilterChipRow(
            options: ['All', ...AppStrings.reportStatuses],
            selectedValue: _selectedStatus,
            onSelected: (value) {
              setState(() => _selectedStatus = value);
              _applyFilters();
            },
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Row(
              children: [
                const Text('Category: ',
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary)),
                const SizedBox(width: 8),
                // Expanded makes the dropdown take remaining width
                Expanded(
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedCategory,
                      isDense: true,
                      items: ['All', ...AppStrings.reportCategories]
                          .map((c) => DropdownMenuItem(
                              value: c,
                              child: Text(c,
                                  style: const TextStyle(fontSize: 13))))
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _selectedCategory = value);
                          _applyFilters();
                        }
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _filteredReports.isEmpty
                ? const EmptyState(
                    message: AppStrings.emptyReports,
                    icon: Icons.report_problem_outlined,
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 80),
                    itemCount: _filteredReports.length,
                    itemBuilder: (context, index) {
                      final item = _filteredReports[index];
                      return _ReportTile(
                        report: item,
                        onTap: () => _openDetail(item),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

// Private tile widget for a single report
class _ReportTile extends StatelessWidget {
  final IssueReport report;
  final VoidCallback onTap;

  const _ReportTile({required this.report, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('MMM d, yyyy').format(report.dateReported);
    final statusColor = AppColors.forStatus(report.status);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: statusColor, width: 3),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Status + category badges row
              Row(
                children: [
                  StatusBadge(status: report.status),
                  const SizedBox(width: 8),
                  ReportCategoryBadge(label: report.category),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                report.title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.schedule,
                      size: 13, color: AppColors.textSecondary),
                  const SizedBox(width: 4),
                  Text(
                    dateStr,
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
