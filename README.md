# 📢 Barangay Bulletin

An offline-first community reporting & announcements mobile app built with Flutter and Hive.

---

## 📁 Project Structure

```
lib/
├── main.dart                          ← App entry point: Hive init + BottomNavigationBar
├── constants/
│   ├── app_colors.dart                ← All color values in one place
│   └── app_strings.dart               ← All text strings and category lists
├── models/
│   ├── announcement.dart              ← Announcement Hive model (@HiveType typeId: 0)
│   ├── announcement.g.dart            ← AUTO-GENERATED TypeAdapter (don't edit!)
│   ├── issue_report.dart              ← IssueReport Hive model (@HiveType typeId: 1)
│   └── issue_report.g.dart            ← AUTO-GENERATED TypeAdapter (don't edit!)
├── screens/
│   ├── announcements/
│   │   ├── announcements_list_screen.dart   ← Tab 0 root: list + filter + FAB
│   │   ├── announcement_detail_screen.dart  ← Full detail view + edit/delete/pin
│   │   └── announcement_form_screen.dart    ← Create & Edit form (returns via pop)
│   ├── reports/
│   │   ├── reports_list_screen.dart         ← Tab 1 root: list + dual filters + FAB
│   │   ├── report_detail_screen.dart        ← Detail + inline status updater
│   │   └── report_form_screen.dart          ← Create & Edit form
│   └── archive/
│       └── archive_screen.dart              ← Tab 2: both deleted types, restore, hard-delete
└── widgets/
    └── app_widgets.dart               ← Shared: CategoryBadge, StatusBadge, EmptyState, etc.
```

---

## ⚡ Setup Instructions

### 1. Clone the repository
```bash
git clone <your-repo-url>
cd barangay_bulletin
```

### 2. Install Flutter dependencies
```bash
flutter pub get
```

### 3. Generate Hive TypeAdapters
> ⚠️ This step is REQUIRED after `flutter pub get`. Without it, the `.g.dart` files won't match
> and the app won't compile.
```bash
dart run build_runner build --delete-conflicting-outputs
```

### 4. Run the app
```bash
flutter run
```

---

## 🔨 Build APK

```bash
flutter build apk --debug
```
The APK will be at: `build/app/outputs/flutter-apk/app-debug.apk`

---

## 📋 Key Concepts Explained

### Why `build_runner`?
Hive stores data as binary. To know HOW to convert your Dart class to binary and back, it needs
a TypeAdapter. Writing this by hand is error-prone, so Hive uses code generation:
1. You annotate your class with `@HiveType` and `@HiveField`
2. You run `dart run build_runner build`
3. It generates the adapter class in a `.g.dart` file automatically

### Why `Navigator.pop(result)`?
The Form screens don't write to Hive directly. They return the data to the parent screen via
`Navigator.pop(result)`. The parent then saves it with `box.put(id, object)`.
This separation of concerns makes the form reusable for both create AND edit modes.

### Why `IndexedStack`?
`IndexedStack` keeps all three tab widgets alive simultaneously. If you used `if/else` to show
tabs, switching tabs would destroy and recreate them (losing scroll position and state).
`IndexedStack` hides inactive tabs instead of destroying them.

### Why `copyWith` on models?
Never mutate a Hive object directly before saving — it can cause reference-sharing bugs when
passing objects between screens. `copyWith` creates a new object with the changed values,
leaving the original untouched until you explicitly save.

---

## ✅ Milestone Checklist

### Milestone 1 (Day 3) — Foundation
- [x] Flutter project created
- [x] All required packages in pubspec.yaml
- [x] Announcement model with all 8 fields + correct annotations
- [x] IssueReport model with all 8 fields + correct annotations
- [x] `.g.dart` adapter files present
- [x] main() is async with Hive init + adapter registration + box opening
- [x] BottomNavigationBar with 3 tabs
- [x] Stub screens for all 8 screen types

### Milestone 2 (Day 7) — Core Features
- [x] Full CRUD for Announcements
- [x] Full CRUD for IssueReports
- [x] List → Detail → Form navigation with data passing
- [x] Navigator.pop(result) data flow working
- [x] Announcement category filter
- [x] Report status filter
- [x] Archive shows soft-deleted items from both boxes

### Milestone 3 (Day 14) — Polish & Submit
- [x] Restore from Archive
- [x] Hard delete from Archive with confirmation
- [x] Pin/unpin toggle + pinned-first sort
- [x] Archive type filter (All / Announcements / Reports)
- [x] Inline status update from ReportDetailScreen
- [x] Empty states on all 3 list screens
- [x] Custom color theme + status badges color-coded
- [x] Debug APK buildable
- [ ] Demo video covering all 6 required flows
- [x] README with setup steps

---

## 🎥 Demo Video Flows (required)
1. Create a new Announcement → observe it in the list
2. Edit that Announcement → verify data persists on return
3. Soft-delete the Announcement → confirm it moves to Archive
4. Create an Issue Report → change status from detail screen → soft-delete it
5. Go to Archive → restore one item → hard-delete another (with confirmation dialog)
6. Demonstrate any two active filters (e.g., category chip + status chip)

---

## ⚠️ Known Limitations
- No image attachments (offline-only design)
- No user authentication (single-user local app)
- The `.g.dart` files in this repo are pre-generated — re-run build_runner if you change the models
