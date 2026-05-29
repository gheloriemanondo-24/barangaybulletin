import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';
import '../../models/announcement.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_strings.dart';
import '../../widgets/app_widgets.dart';
import 'announcement_form_screen.dart';

class AnnouncementDetailScreen extends StatefulWidget {
  final Announcement announcement;

  const AnnouncementDetailScreen({super.key, required this.announcement});

  @override
  State<AnnouncementDetailScreen> createState() =>
      _AnnouncementDetailScreenState();
}

class _AnnouncementDetailScreenState extends State<AnnouncementDetailScreen> {
  // We keep a local mutable copy so that pin/edit changes reflect immediately
  // without having to close and reopen the screen.
  late Announcement _announcement;

  @override
  void initState() {
    super.initState();
    // Start with the data passed from the list
    _announcement = widget.announcement;
  }

  Future<void> _openEdit() async {
    final result = await Navigator.push<Announcement>(
      context,
      MaterialPageRoute(
        // Pass the current announcement to the form
        builder: (_) => AnnouncementFormScreen(announcement: _announcement),
      ),
    );

    // If the user saved (not cancelled), result is non-null
    if (result != null) {
      // Get the open Hive box by name
      final box = Hive.box<Announcement>(AppStrings.announcementsBox);
      // If a record with that key already exists, it's OVERWRITTEN (update).
      await box.put(result.id, result);

      // setState causes this screen to rebuild with the new data
      setState(() => _announcement = result);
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
      // Create a copy with isDeleted=true and deletedAt set to now
      final deleted = _announcement.copyWith(
        isDeleted: true,
        deletedAt: DateTime.now(),
      );
      final box = Hive.box<Announcement>(AppStrings.announcementsBox);
      await box.put(deleted.id, deleted);

      // Pop back to the list. The list will reload and this item will be filtered out.
      if (mounted) Navigator.pop(context);
    }
  }

  Future<void> _togglePin() async {
    final toggled = _announcement.copyWith(isPinned: !_announcement.isPinned);
    final box = Hive.box<Announcement>(AppStrings.announcementsBox);
    await box.put(toggled.id, toggled);
    // Rebuild the screen to show the new pin state
    setState(() => _announcement = toggled);
  }

  @override
  Widget build(BuildContext context) {
    // Format the datePosted into a human-readable string like "May 9, 2026"
    final dateStr =
        DateFormat('MMMM d, yyyy • h:mm a').format(_announcement.datePosted);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('Announcement'),
        actions: [
          // Pin / Unpin toggle in AppBar
          IconButton(
            icon: Icon(
              _announcement.isPinned ? Icons.push_pin : Icons.push_pin_outlined,
            ),
            tooltip: _announcement.isPinned ? 'Unpin' : 'Pin to top',
            onPressed: _togglePin,
          ),

          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit',
            onPressed: _openEdit,
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Archive',
            onPressed: _softDelete,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  )
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category badge + pin indicator row
                  Row(
                    children: [
                      CategoryBadge(label: _announcement.category),
                      const Spacer(),
                      if (_announcement.isPinned) ...[
                        Icon(Icons.push_pin, size: 16, color: AppColors.pinned),
                        const SizedBox(width: 4),
                        Text('Pinned',
                            style: TextStyle(
                                color: AppColors.pinned,
                                fontSize: 12,
                                fontWeight: FontWeight.w600)),
                      ],
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Title
                  Text(
                    _announcement.title,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Date
                  Row(
                    children: [
                      Icon(Icons.schedule,
                          size: 14, color: AppColors.textSecondary),
                      const SizedBox(width: 4),
                      Text(
                        dateStr,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  )
                ],
              ),
              child: Text(
                _announcement.body,
                style: const TextStyle(
                  fontSize: 15,
                  color: AppColors.textPrimary,
                  height: 1.7, // line height for readability
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
