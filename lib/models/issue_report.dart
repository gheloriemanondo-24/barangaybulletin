import 'package:hive/hive.dart';

part 'issue_report.g.dart';

// typeId: 1 — must be different from Announcement's typeId: 0
@HiveType(typeId: 1)
class IssueReport extends HiveObject {
  @HiveField(0)
  String id; // UUID v4 unique identifier

  @HiveField(1)
  String title; // Short issue description

  @HiveField(2)
  String description; // Full details of the issue.

  @HiveField(3)
  String category; // One of: 'Road', 'Power', 'Water', 'Safety', 'Other'

  @HiveField(4)
  String status;
  // One of: 'Pending', 'In Progress', 'Resolved'
  // Default is 'Pending' when a new report is created.

  @HiveField(5)
  DateTime dateReported; // Auto-set to DateTime.now() on creation.

  @HiveField(6)
  bool isDeleted; // Soft-delete flag — same pattern as Announcement.

  @HiveField(7)
  DateTime? deletedAt; // Null until soft-deleted.

  IssueReport({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    this.status = 'Pending',
    required this.dateReported,
    this.isDeleted = false,
    this.deletedAt,
  });

  IssueReport copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    String? status,
    DateTime? dateReported,
    bool? isDeleted,
    DateTime? deletedAt,
    bool clearDeletedAt = false,
  }) {
    return IssueReport(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      status: status ?? this.status,
      dateReported: dateReported ?? this.dateReported,
      isDeleted: isDeleted ?? this.isDeleted,
      deletedAt: clearDeletedAt ? null : (deletedAt ?? this.deletedAt),
    );
  }
}
