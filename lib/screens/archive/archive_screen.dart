import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';
import '../../models/announcement.dart';
import '../../models/issue_report.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_strings.dart';
import '../../widgets/app_widgets.dart';

class ArchiveItem {
  final Announcement? announcement;
  final IssueReport? report;

  ArchiveItem.fromAnnouncement(Announcement a)
      : announcement = a,
        report = null;

  ArchiveItem.fromReport(IssueReport r)
      : report = r,
        announcement = null;

  bool get isAnnouncement => announcement != null;
  String get title => announcement?.title ?? report!.title;
  DateTime? get deletedAt => announcement?.deletedAt ?? report?.deletedAt;
  // Hive uses the object's own key property (comes from HiveObject base class)
  dynamic get hiveKey => announcement?.key ?? report?.key;
}

class ArchiveScreen extends StatefulWidget {
  const ArchiveScreen({super.key});

  @override
  State<ArchiveScreen> createState() => _ArchiveScreenState();
}

class _ArchiveScreenState extends State<ArchiveScreen> {
  List<ArchiveItem> _allItems = [];
  List<ArchiveItem> _filteredItems = [];
  String _selectedFilter = 'All'; // 'All', 'Announcements Only', 'Reports Only'

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    // Read soft-deleted items from the Announcements box
    final announcementsBox =
        Hive.box<Announcement>(AppStrings.announcementsBox);
    final deletedAnnouncements = announcementsBox.values
        .where((a) => a.isDeleted)
        .map((a) => ArchiveItem.fromAnnouncement(a))
        .toList();

    // Read soft-deleted items from the Reports box
    final reportsBox = Hive.box<IssueReport>(AppStrings.reportsBox);
    final deletedReports = reportsBox.values
        .where((r) => r.isDeleted)
        .map((r) => ArchiveItem.fromReport(r))
        .toList();

    // Combine both lists and sort by deletedAt descending
    final combined = [...deletedAnnouncements, ...deletedReports];
    combined.sort((a, b) {
      final aDate = a.deletedAt ?? DateTime(1970);
      final bDate = b.deletedAt ?? DateTime(1970);
      return bDate.compareTo(aDate); // newest deletion first
    });

    setState(() {
      _allItems = combined;
      _applyFilter();
    });
  }

  void _applyFilter() {
    setState(() {
      switch (_selectedFilter) {
        case 'Announcements Only':
          _filteredItems = _allItems.where((i) => i.isAnnouncement).toList();
          break;
        case 'Reports Only':
          _filteredItems = _allItems.where((i) => !i.isAnnouncement).toList();
          break;
        default: // 'All'
          _filteredItems = List.from(_allItems);
      }
    });
  }

  // Restore
  // Sets isDeleted=false and deletedAt=null - item reappears in its original list.
  Future<void> _restore(ArchiveItem item) async {
    if (item.isAnnouncement) {
      final a = item.announcement!.copyWith(
        isDeleted: false,
        clearDeletedAt: true, // our custom flag to set deletedAt=null
      );
      final box = Hive.box<Announcement>(AppStrings.announcementsBox);
      await box.put(a.id, a);
    } else {
      final r = item.report!.copyWith(
        isDeleted: false,
        clearDeletedAt: true,
      );
      final box = Hive.box<IssueReport>(AppStrings.reportsBox);
      await box.put(r.id, r);
    }
    _loadData(); // reload to remove the restored item from archive view
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Item restored successfully.')),
      );
    }
  }

  // Hard Delete
  Future<void> _hardDelete(ArchiveItem item) async {
    final confirmed = await showConfirmDialog(
      context,
      title: AppStrings.hardDeleteTitle,
      body: AppStrings.hardDeleteBody,
      confirmLabel: 'Delete Forever',
      confirmColor: Colors.red,
    );

    if (confirmed) {
      if (item.isAnnouncement) {
        final box = Hive.box<Announcement>(AppStrings.announcementsBox);
        // box.delete(key) — key is the Hive object key (same as the UUID we used in put())
        await box.delete(item.hiveKey);
      } else {
        final box = Hive.box<IssueReport>(AppStrings.reportsBox);
        await box.delete(item.hiveKey);
      }
      _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Archive'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          FilterChipRow(
            options: AppStrings.archiveFilters,
            selectedValue: _selectedFilter,
            onSelected: (value) {
              setState(() => _selectedFilter = value);
              _applyFilter();
            },
          ),
          Expanded(
            child: _filteredItems.isEmpty
                ? const EmptyState(
                    message: AppStrings.emptyArchive,
                    icon: Icons.archive_outlined,
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: _filteredItems.length,
                    itemBuilder: (context, index) {
                      final item = _filteredItems[index];
                      return _ArchiveTile(
                        item: item,
                        onRestore: () => _restore(item),
                        onDelete: () => _hardDelete(item),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

// Private tile widget for an archived item
class _ArchiveTile extends StatelessWidget {
  final ArchiveItem item;
  final VoidCallback onRestore;
  final VoidCallback onDelete;

  const _ArchiveTile({
    required this.item,
    required this.onRestore,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final deletedStr = item.deletedAt != null
        ? DateFormat('MMM d, yyyy').format(item.deletedAt!)
        : 'Unknown date';

    final typeColor = item.isAnnouncement
        ? AppColors.archiveAnnouncement
        : AppColors.archiveReport;
    final typeLabel = item.isAnnouncement ? 'Announcement' : 'Report';

    return Dismissible(
      key: ValueKey(item.hiveKey),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Colors.green.shade50,
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.restore, color: Colors.green),
            Text('Restore',
                style: TextStyle(
                    color: Colors.green,
                    fontSize: 12,
                    fontWeight: FontWeight.w600)),
          ],
        ),
      ),
      onDismissed: (_) => onRestore(),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey.shade100),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 2))
          ],
        ),
        child: ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          // Type label (Announcement / Report)
          leading: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: typeColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              typeLabel,
              style: TextStyle(
                  color: typeColor, fontSize: 11, fontWeight: FontWeight.w600),
            ),
          ),
          title: Text(
            item.title,
            style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(
            'Archived on $deletedStr',
            style:
                const TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          // Trailing: restore + delete buttons
          trailing: Row(
            mainAxisSize: MainAxisSize.min, // don't expand
            children: [
              // Restore button
              IconButton(
                icon: const Icon(Icons.restore, color: Colors.green),
                tooltip: 'Restore',
                onPressed: onRestore,
              ),
              // Hard delete button
              IconButton(
                icon: const Icon(Icons.delete_forever, color: Colors.red),
                tooltip: 'Delete forever',
                onPressed: onDelete,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
