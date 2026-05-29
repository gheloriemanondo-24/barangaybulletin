import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF1A56DB);
  static const Color primaryLight = Color(0xFFE8F0FE);

  // Background & surface
  static const Color background = Color(0xFFF5F7FA);
  static const Color surface = Colors.white;

  static const Color categoryInfo = Color(0xFF0284C7); // sky blue
  static const Color categoryEvent = Color(0xFF7C3AED); // violet
  static const Color categoryEmergency = Color(0xFFDC2626); // red
  static const Color categoryHealth = Color(0xFF16A34A); // green

  static const Color statusPending = Color(0xFFF97316); // orange
  static const Color statusInProgress = Color(0xFF2563EB); // blue
  static const Color statusResolved = Color(0xFF16A34A); // green

  static const Color categoryRoad = Color(0xFF78350F); // brown
  static const Color categoryPower = Color(0xFFD97706); // amber
  static const Color categoryWater = Color(0xFF0369A1); // ocean blue
  static const Color categorySafety = Color(0xFF991B1B); // dark red
  static const Color categoryOther = Color(0xFF4B5563); // gray

  static const Color pinned = Color(0xFFF59E0B); // amber/gold

  static const Color archiveAnnouncement = Color(0xFF1A56DB);
  static const Color archiveReport = Color(0xFF7C3AED);

  static const Color textPrimary = Color(0xFF111827);
  static const Color textSecondary = Color(0xFF6B7280);

  static Color forAnnouncementCategory(String category) {
    switch (category) {
      case 'Info':
        return categoryInfo;
      case 'Event':
        return categoryEvent;
      case 'Emergency':
        return categoryEmergency;
      case 'Health':
        return categoryHealth;
      default:
        return categoryInfo;
    }
  }

  static Color forStatus(String status) {
    switch (status) {
      case 'Pending':
        return statusPending;
      case 'In Progress':
        return statusInProgress;
      case 'Resolved':
        return statusResolved;
      default:
        return statusPending;
    }
  }

  static Color forReportCategory(String category) {
    switch (category) {
      case 'Road':
        return categoryRoad;
      case 'Power':
        return categoryPower;
      case 'Water':
        return categoryWater;
      case 'Safety':
        return categorySafety;
      default:
        return categoryOther;
    }
  }
}
