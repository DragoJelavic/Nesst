import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/constants.dart';
import '../../../core/strings.dart';
import '../../auth/providers/auth_provider.dart';
import '../models/task_summary.dart';
import '../providers/task_providers.dart';
import '../widgets/add_task_sheet.dart';
import '../widgets/task_row.dart';

class TasksScreen extends ConsumerWidget {
  const TasksScreen({super.key});

  static const _segments = ['today', 'all', 'mine', 'done'];

  static String _segmentLabel(String segment) {
    switch (segment) {
      case 'today':
        return S.today;
      case 'all':
        return S.all;
      case 'mine':
        return S.mine;
      case 'done':
        return S.done;
      default:
        return segment;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeSegment = ref.watch(taskSegmentProvider);
    final tasks = ref.watch(filteredTasksProvider);
    final userAsync = ref.watch(currentUserProvider);
    final user = userAsync.valueOrNull;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.base, AppSpacing.md, AppSpacing.base, 0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    S.tasks,
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      color: AppColors.brand,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    DateFormat('EEEE, d. MMMM', 'hr').format(DateTime.now()),
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.gray,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.base),

            // Segmented control
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.base),
              child: Row(
                children: _segments.map((segment) {
                  final isActive = segment == activeSegment;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: segment != _segments.last ? AppSpacing.sm : 0,
                      ),
                      child: GestureDetector(
                        onTap: () => ref
                            .read(taskSegmentProvider.notifier)
                            .state = segment,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.sm,
                          ),
                          decoration: BoxDecoration(
                            color: isActive
                                ? AppColors.accent
                                : AppColors.divider,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            _segmentLabel(segment),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: isActive ? Colors.white : AppColors.gray,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: AppSpacing.base),

            // Task list or empty state
            Expanded(
              child: tasks.isEmpty
                  ? _buildEmptyState(activeSegment)
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.base,
                      ),
                      itemCount: tasks.length,
                      itemBuilder: (context, index) {
                        final task = tasks[index];
                        final isMyTask =
                            user != null && task.assignedTo == user.id;

                        final summary = TaskSummary(
                          id: task.id,
                          title: task.title,
                          assignedTo: task.assignedTo,
                          dueDate: task.dueDate,
                          priority: task.priority,
                          isCompleted: task.isCompleted,
                          createdBy: task.createdBy,
                        );

                        return Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppSpacing.sm,
                          ),
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppColors.card,
                              borderRadius: BorderRadius.circular(
                                AppRadius.card,
                              ),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: AppSpacing.xs,
                            ),
                            child: TaskRow(
                              task: summary,
                              onComplete: () => ref
                                  .read(toggleTaskCompleteProvider)(task),
                              onDelete: () => ref
                                  .read(deleteTaskProvider)(task.id),
                              assigneeName:
                                  isMyTask ? user.name : null,
                              assigneeGender:
                                  isMyTask ? user.gender : null,
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.accent,
        onPressed: () {
          if (user == null || user.coupleId == null) return;
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: AppColors.card,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(AppRadius.xl),
              ),
            ),
            builder: (_) => AddTaskSheet(
              currentUserId: user.id,
              coupleId: user.coupleId!,
              partnerName: null,
              onSave: (data) => ref.read(createTaskProvider)(data),
            ),
          );
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildEmptyState(String segment) {
    final isCompletedTab = segment == 'done';
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isCompletedTab ? Icons.inbox_outlined : Icons.check_circle_outline,
            size: 48,
            color: AppColors.gray,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            isCompletedTab ? S.noTasks : S.allDone,
            style: const TextStyle(fontSize: 15, color: AppColors.gray),
          ),
        ],
      ),
    );
  }
}
