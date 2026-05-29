class AppStrings {
  static const String tabAnnouncements = 'Announcements';
  static const String tabReports = 'Reports';
  static const String tabArchive = 'Archive';

  static const List<String> announcementCategories = [
    'Info',
    'Event',
    'Emergency',
    'Health'
  ];

  static const List<String> reportCategories = [
    'Road',
    'Power',
    'Water',
    'Safety',
    'Other'
  ];

  static const List<String> reportStatuses = [
    'Pending',
    'In Progress',
    'Resolved'
  ];

  static const List<String> archiveFilters = [
    'All',
    'Announcements Only',
    'Reports Only'
  ];

  static const String announcementsBox = 'announcements';
  static const String reportsBox = 'issue_reports';

  static const String deleteConfirmTitle = 'Move to Archive?';
  static const String deleteConfirmBody =
      'This item will be moved to the Archive. You can restore it later.';
  static const String hardDeleteTitle = 'Permanently Delete?';
  static const String hardDeleteBody =
      'This cannot be undone. The item will be removed forever.';
  static const String confirm = 'Confirm';
  static const String cancel = 'Cancel';
  static const String delete = 'Delete';

  static const String emptyAnnouncements =
      'No announcements yet.\nTap + to post one!';
  static const String emptyReports =
      'No reports filed yet.\nTap + to report an issue.';
  static const String emptyArchive = 'Nothing in the archive.';

  static const String newAnnouncement = 'New Announcement';
  static const String editAnnouncement = 'Edit Announcement';
  static const String newReport = 'New Report';
  static const String editReport = 'Edit Report';
}
