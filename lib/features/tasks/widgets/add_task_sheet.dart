import 'package:flutter/material.dart';

import '../../../core/constants.dart';
import '../../../core/strings.dart';

/// Modal bottom sheet for creating a new task.
/// All UI text is in Croatian via the [S] class.
class AddTaskSheet extends StatefulWidget {
  const AddTaskSheet({
    super.key,
    required this.currentUserId,
    required this.coupleId,
    this.partnerName,
    required this.onSave,
  });

  final String currentUserId;
  final String coupleId;
  final String? partnerName;
  final void Function(Map<String, dynamic> taskData) onSave;

  @override
  State<AddTaskSheet> createState() => _AddTaskSheetState();
}

class _AddTaskSheetState extends State<AddTaskSheet> {
  final _titleController = TextEditingController();
  final _notesController = TextEditingController();

  // Assignee: 'me', 'partner', 'either'
  String _selectedAssignee = 'me';

  // Priority: 'low', 'medium', 'high'
  String _selectedPriority = 'medium';

  // Due: 'today', 'tomorrow', 'next_week', 'none'
  String _selectedDue = 'today';

  // Category: 'general', 'household', 'errands', 'bills', 'shopping'
  String _selectedCategory = 'general';

  bool get _canSave => _titleController.text.trim().isNotEmpty;

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  DateTime? _computeDueDate() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    switch (_selectedDue) {
      case 'today':
        return today;
      case 'tomorrow':
        return today.add(const Duration(days: 1));
      case 'next_week':
        return today.add(const Duration(days: 7));
      default:
        return null;
    }
  }

  String? _resolveAssignedTo() {
    switch (_selectedAssignee) {
      case 'me':
        return widget.currentUserId;
      case 'either':
        return null;
      default:
        // 'partner' — we don't have partner's userId here,
        // so we pass null and let the provider resolve it.
        return null;
    }
  }

  void _handleSave() {
    if (!_canSave) return;
    final dueDate = _computeDueDate();
    widget.onSave({
      'title': _titleController.text.trim(),
      'couple_id': widget.coupleId,
      'created_by': widget.currentUserId,
      'assigned_to': _resolveAssignedTo(),
      'due_date': dueDate?.toIso8601String().split('T').first,
      'priority': _selectedPriority,
      'category': _selectedCategory,
      'description':
          _notesController.text.trim().isEmpty
              ? null
              : _notesController.text.trim(),
    });
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: AppSpacing.base,
          right: AppSpacing.base,
          top: AppSpacing.sm,
          bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.base,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drag handle
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: AppSpacing.base),
                  decoration: BoxDecoration(
                    color: AppColors.gray,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              // Title field
              TextFormField(
                controller: _titleController,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: S.taskPlaceholder,
                  hintStyle: const TextStyle(color: AppColors.gray),
                  border: InputBorder.none,
                ),
                style: const TextStyle(
                  fontSize: 17,
                  color: AppColors.brand,
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: AppSpacing.md),

              // Assignee row
              _buildSectionRow(
                label: S.assignTo,
                children: [
                  _buildChip(
                    label: S.me,
                    value: 'me',
                    groupValue: _selectedAssignee,
                    onTap: () => setState(() => _selectedAssignee = 'me'),
                  ),
                  if (widget.partnerName != null)
                    _buildChip(
                      label: widget.partnerName!,
                      value: 'partner',
                      groupValue: _selectedAssignee,
                      onTap:
                          () => setState(() => _selectedAssignee = 'partner'),
                    ),
                  _buildChip(
                    label: S.either,
                    value: 'either',
                    groupValue: _selectedAssignee,
                    onTap: () => setState(() => _selectedAssignee = 'either'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),

              // Priority row
              _buildSectionRow(
                label: S.priority,
                children: [
                  _buildChip(
                    label: S.priorityLow,
                    value: 'low',
                    groupValue: _selectedPriority,
                    onTap: () => setState(() => _selectedPriority = 'low'),
                    dotColor: AppColors.lightGray,
                  ),
                  _buildChip(
                    label: S.priorityMedium,
                    value: 'medium',
                    groupValue: _selectedPriority,
                    onTap: () => setState(() => _selectedPriority = 'medium'),
                    dotColor: AppColors.accent,
                  ),
                  _buildChip(
                    label: S.priorityHigh,
                    value: 'high',
                    groupValue: _selectedPriority,
                    onTap: () => setState(() => _selectedPriority = 'high'),
                    dotColor: AppColors.pulse,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),

              // Due date row
              _buildSectionRow(
                label: S.due,
                children: [
                  _buildChip(
                    label: S.today,
                    value: 'today',
                    groupValue: _selectedDue,
                    onTap: () => setState(() => _selectedDue = 'today'),
                  ),
                  _buildChip(
                    label: S.tomorrow,
                    value: 'tomorrow',
                    groupValue: _selectedDue,
                    onTap: () => setState(() => _selectedDue = 'tomorrow'),
                  ),
                  _buildChip(
                    label: S.nextWeek,
                    value: 'next_week',
                    groupValue: _selectedDue,
                    onTap: () => setState(() => _selectedDue = 'next_week'),
                  ),
                  _buildChip(
                    label: S.noDate,
                    value: 'none',
                    groupValue: _selectedDue,
                    onTap: () => setState(() => _selectedDue = 'none'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),

              // Category row
              _buildSectionRow(
                label: S.category,
                children: [
                  _buildChip(
                    label: S.categoryGeneral,
                    value: 'general',
                    groupValue: _selectedCategory,
                    onTap:
                        () => setState(() => _selectedCategory = 'general'),
                  ),
                  _buildChip(
                    label: S.categoryHousehold,
                    value: 'household',
                    groupValue: _selectedCategory,
                    onTap:
                        () => setState(() => _selectedCategory = 'household'),
                  ),
                  _buildChip(
                    label: S.categoryErrands,
                    value: 'errands',
                    groupValue: _selectedCategory,
                    onTap:
                        () => setState(() => _selectedCategory = 'errands'),
                  ),
                  _buildChip(
                    label: S.categoryBills,
                    value: 'bills',
                    groupValue: _selectedCategory,
                    onTap: () => setState(() => _selectedCategory = 'bills'),
                  ),
                  _buildChip(
                    label: S.categoryShopping,
                    value: 'shopping',
                    groupValue: _selectedCategory,
                    onTap:
                        () => setState(() => _selectedCategory = 'shopping'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),

              // Notes field
              TextFormField(
                controller: _notesController,
                maxLines: 2,
                decoration: InputDecoration(
                  hintText: S.addNotes,
                  hintStyle: const TextStyle(color: AppColors.gray),
                  border: InputBorder.none,
                ),
                style: const TextStyle(
                  fontSize: 15,
                  color: AppColors.brand,
                ),
              ),
              const SizedBox(height: AppSpacing.base),

              // Save button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _canSave ? _handleSave : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    disabledBackgroundColor: AppColors.lightGray,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.button),
                    ),
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.md,
                    ),
                  ),
                  child: const Text(
                    S.save,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionRow({
    required String label,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.gray,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: children
                .map(
                  (child) => Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.sm),
                    child: child,
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildChip({
    required String label,
    required String value,
    required String groupValue,
    required VoidCallback onTap,
    Color? dotColor,
  }) {
    final isSelected = value == groupValue;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.accent : AppColors.divider,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (dotColor != null) ...[
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: isSelected ? Colors.white : dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: isSelected ? Colors.white : AppColors.brand,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
