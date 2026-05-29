import 'package:hive/hive.dart';

part 'announcement.g.dart';

@HiveType(typeId: 0)
class Announcement extends HiveObject {
  @HiveField(0)
  String id; // UUID v4 string
  @HiveField(1)
  String title; // Short headline. Max 120 characters enforced in the form.

  @HiveField(2)
  String body; // Full text of the announcement.

  @HiveField(3)
  String category; // One of: 'Info', 'Event', 'Emergency', 'Health'

  @HiveField(4)
  DateTime datePosted; // Auto-set to DateTime.now() when the object is created.

  @HiveField(5)
  bool isPinned; // true = always appears at the top of the list.

  @HiveField(6)
  bool
      isDeleted; // Soft-delete flag. true = hidden from list, shown in Archive.

  @HiveField(7)
  DateTime? deletedAt; // Null until soft-deleted. The ? means it can be null.

  Announcement({
    required this.id,
    required this.title,
    required this.body,
    required this.category,
    required this.datePosted,
    this.isPinned = false,
    this.isDeleted = false,
    this.deletedAt,
  });

  Announcement copyWith({
    String? id,
    String? title,
    String? body,
    String? category,
    DateTime? datePosted,
    bool? isPinned,
    bool? isDeleted,
    DateTime? deletedAt,
    bool clearDeletedAt = false,
  }) {
    return Announcement(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      category: category ?? this.category,
      datePosted: datePosted ?? this.datePosted,
      isPinned: isPinned ?? this.isPinned,
      isDeleted: isDeleted ?? this.isDeleted,
      deletedAt: clearDeletedAt ? null : (deletedAt ?? this.deletedAt),
    );
  }
}
