import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../models/announcement.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_strings.dart';

class AnnouncementFormScreen extends StatefulWidget {
  final Announcement? announcement;

  const AnnouncementFormScreen({super.key, this.announcement});

  @override
  State<AnnouncementFormScreen> createState() => _AnnouncementFormScreenState();
}

class _AnnouncementFormScreenState extends State<AnnouncementFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _titleController;
  late TextEditingController _bodyController;

  // Selected category from the dropdown
  String? _selectedCategory;
  // Pin toggle state
  bool _isPinned = false;

  // Determine mode once — used throughout the widget
  bool get _isEditMode => widget.announcement != null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(
      text: widget.announcement?.title ?? '',
    );
    _bodyController = TextEditingController(
      text: widget.announcement?.body ?? '',
    );
    _selectedCategory = widget.announcement?.category;
    _isPinned = widget.announcement?.isPinned ?? false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a category.')),
      );
      return;
    }

    Announcement result;

    if (_isEditMode) {
      result = widget.announcement!.copyWith(
        title: _titleController.text.trim(),
        body: _bodyController.text.trim(),
        category: _selectedCategory!,
        isPinned: _isPinned,
      );
    } else {
      result = Announcement(
        id: const Uuid().v4(),
        title: _titleController.text.trim(),
        body: _bodyController.text.trim(),
        category: _selectedCategory!,
        datePosted: DateTime.now(),
        isPinned: _isPinned,
        isDeleted: false,
      );
    }
    Navigator.pop(context, result);
  }

  void _cancel() {
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        // Title changes based on mode
        title: Text(_isEditMode
            ? AppStrings.editAnnouncement
            : AppStrings.newAnnouncement),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          // Cancel button in AppBar
          TextButton(
            onPressed: _cancel,
            child:
                const Text('Cancel', style: TextStyle(color: Colors.white70)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        // SingleChildScrollView prevents overflow when keyboard appears
        padding: const EdgeInsets.all(20),
        child: Form(
          // Form widget wraps all FormFields so we can validate them together
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildLabel('Title *'),
              const SizedBox(height: 6),
              TextFormField(
                controller: _titleController,
                maxLength: 120, // enforced by the spec
                decoration: _inputDecoration('Enter announcement title'),

                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Title is required.';
                  }
                  return null; // null means valid
                },
              ),
              const SizedBox(height: 16),
              _buildLabel('Content *'),
              const SizedBox(height: 6),
              TextFormField(
                controller: _bodyController,
                maxLines: 6, // multiline text area
                decoration:
                    _inputDecoration('Write the announcement content...'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Content is required.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              _buildLabel('Category *'),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: _inputDecoration('Select category'),
                // items: converts the string list into DropdownMenuItem widgets
                items: AppStrings.announcementCategories
                    .map((cat) => DropdownMenuItem(
                          value: cat,
                          child: Text(cat),
                        ))
                    .toList(),
                // onChanged: setState updates _selectedCategory when user picks one
                onChanged: (value) => setState(() => _selectedCategory = value),
                validator: (value) =>
                    value == null ? 'Please select a category.' : null,
              ),
              const SizedBox(height: 16),
              _buildLabel('Pin to Top'),
              const SizedBox(height: 6),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: SwitchListTile(
                  title: const Text('Pinned'),
                  subtitle:
                      const Text('Pinned items always appear at the top.'),
                  value: _isPinned,
                  // When the switch is toggled, update _isPinned with setState.
                  // setState triggers a rebuild so the Switch reflects the new value.
                  onChanged: (val) => setState(() => _isPinned = val),
                  activeColor: AppColors.primary,
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity, // full-width button
                child: ElevatedButton(
                  onPressed: _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    _isEditMode ? 'Save Changes' : 'Post Announcement',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.textSecondary,
        letterSpacing: 0.3,
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    );
  }
}
