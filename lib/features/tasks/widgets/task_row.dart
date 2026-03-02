import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/constants.dart';
import '../models/task_summary.dart';

class TaskRow extends StatelessWidget {
  const TaskRow({super.key, required this.task});

  final TaskSummary task;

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

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            key: Key('task-checkbox-${task.id}'),
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: _priorityColor, width: 2),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              task.title,
              style: const TextStyle(fontSize: 15, color: AppColors.brand),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (task.dueDate != null)
            Text(
              DateFormat('d. MMM', 'hr').format(task.dueDate!),
              style: const TextStyle(fontSize: 12, color: AppColors.gray),
            ),
        ],
      ),
    );
  }
}
