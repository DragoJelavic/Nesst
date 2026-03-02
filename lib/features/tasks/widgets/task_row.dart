import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../../../core/constants.dart';
import '../models/task_summary.dart';

class TaskRow extends StatelessWidget {
  const TaskRow({
    super.key,
    required this.task,
    this.onComplete,
    this.onDelete,
    this.assigneeName,
    this.assigneeGender,
  });

  final TaskSummary task;
  final VoidCallback? onComplete;
  final VoidCallback? onDelete;
  final String? assigneeName;
  final String? assigneeGender; // 'M' or 'F'

  Color get _priorityColor {
    switch (task.priority) {
      case 'high':
        return AppColors.pulse;
      case 'medium':
        return AppColors.accent;
      default:
        return AppColors.lightGray;
    }
  }

  bool get _hasSwipe => onComplete != null || onDelete != null;

  @override
  Widget build(BuildContext context) {
    final row = Opacity(
      opacity: task.isCompleted ? 0.5 : 1.0,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            _buildCheckbox(),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                task.title,
                style: TextStyle(
                  fontSize: 15,
                  color: AppColors.brand,
                  decoration:
                      task.isCompleted ? TextDecoration.lineThrough : null,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (assigneeName != null) ...[
              const SizedBox(width: 8),
              _buildAssigneeCircle(),
            ],
            if (task.dueDate != null) ...[
              const SizedBox(width: 8),
              Text(
                DateFormat('d. MMM', 'hr').format(task.dueDate!),
                style: const TextStyle(fontSize: 12, color: AppColors.gray),
              ),
            ],
          ],
        ),
      ),
    );

    if (!_hasSwipe) return row;

    return Dismissible(
      key: ValueKey(task.id),
      background: Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 20),
        color: AppColors.success,
        child: const Icon(Icons.check, color: Colors.white),
      ),
      secondaryBackground: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: AppColors.pulse,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          onComplete?.call();
          return false;
        } else {
          onDelete?.call();
          return false;
        }
      },
      child: row,
    );
  }

  Widget _buildCheckbox() {
    final circle = Container(
      key: Key('task-checkbox-${task.id}'),
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: task.isCompleted ? AppColors.success : null,
        border: task.isCompleted
            ? null
            : Border.all(color: _priorityColor, width: 2),
      ),
      child: task.isCompleted
          ? const Icon(Icons.check, color: Colors.white, size: 14)
          : null,
    );

    if (onComplete == null) return circle;

    return GestureDetector(
      onTap: () {
        HapticFeedback.mediumImpact();
        onComplete?.call();
      },
      child: circle,
    );
  }

  Widget _buildAssigneeCircle() {
    final color =
        assigneeGender == 'M' ? AppColors.his : AppColors.hers;
    final initial = assigneeName!.isNotEmpty ? assigneeName![0] : '?';

    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.bold,
          height: 1,
        ),
      ),
    );
  }
}
