import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';
import '../../models/announcement.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_strings.dart';
import '../../widgets/app_widgets.dart';
import 'announcement_detail_screen.dart';
import 'announcement_form_screen.dart';

class AnnouncementsListScreen extends StatefulWidget {
  const AnnouncementsListScreen({super.key});

  @override
  State<AnnouncementsListScreen> createState() =>
      _AnnouncementsListScreenState();
}

class _AnnouncementsListScreenState extends State<AnnouncementsListScreen> {
  List<Announcement> _allAnnouncements = [];
  List<Announcement> _filteredAnnouncements = [];
  String _selectedCategory = 'All';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    final box = Hive.box<Announcement>(AppStrings.announcementsBox);
    final all = box.values.where((a) => !a.isDeleted).toList();

    all.sort((a, b) {
      if (a.isPinned && !b.isPinned) return -1; // a comes first
      if (!a.isPinned && b.isPinned) return 1; // b comes first
      // Both pinned or both not pinned → sort by date descending (newest first)
      return b.datePosted.compareTo(a.datePosted);
    });

    // setState triggers a rebuild with the new data
    setState(() {
      _allAnnouncements = all;
      _applyFilter(); // recompute the filtered list
    });
  }

  void _applyFilter() {
    setState(() {
      if (_selectedCategory == 'All') {
        _filteredAnnouncements = List.from(_allAnnouncements);
      } else {
        _filteredAnnouncements = _allAnnouncements
            .where((a) => a.category == _selectedCategory)
            .toList();
      }
    });
  }

  Future<void> _openCreateForm() async {
    // Pass null → form knows this is create mode
    final result = await Navigator.push<Announcement>(
      context,
      MaterialPageRoute(
        builder: (_) => const AnnouncementFormScreen(announcement: null),
      ),
    );

    if (result != null) {
      final box = Hive.box<Announcement>(AppStrings.announcementsBox);
      await box.put(result.id, result);
      _loadData();
    }
  }

  void _openDetail(Announcement announcement) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AnnouncementDetailScreen(announcement: announcement),
      ),
    ).then((_) {
      _loadData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Announcements'),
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
        children: [
          FilterChipRow(
            // 'All' prepended to the category list for the filter
            options: ['All', ...AppStrings.announcementCategories],
            selectedValue: _selectedCategory,
            onSelected: (value) {
              setState(() => _selectedCategory = value);
              _applyFilter();
            },
          ),
          Expanded(
            child: _filteredAnnouncements.isEmpty
                ? const EmptyState(
                    message: AppStrings.emptyAnnouncements,
                    icon: Icons.campaign_outlined,
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 80),
                    itemCount: _filteredAnnouncements.length,
                    itemBuilder: (context, index) {
                      final item = _filteredAnnouncements[index];
                      return _AnnouncementTile(
                        announcement: item,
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

class _AnnouncementTile extends StatelessWidget {
  final Announcement announcement;
  final VoidCallback onTap;

  const _AnnouncementTile({required this.announcement, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('MMM d, yyyy').format(announcement.datePosted);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: announcement.isPinned
            ? BorderSide(color: AppColors.pinned, width: 3)
            : BorderSide(color: Colors.grey.shade200),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CategoryBadge(label: announcement.category),
                  const Spacer(),
                  if (announcement.isPinned)
                    Icon(Icons.push_pin, size: 16, color: AppColors.pinned),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                announcement.title,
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
