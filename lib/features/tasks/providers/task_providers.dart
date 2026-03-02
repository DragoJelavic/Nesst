import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/supabase_client.dart';
import '../../auth/providers/auth_provider.dart';
import '../models/task.dart';
import '../models/task_summary.dart';

// ---------------------------------------------------------------------------
// Dashboard providers (existing — do not modify)
// ---------------------------------------------------------------------------

/// My incomplete tasks due today or overdue (max 4 for Dashboard).
final myTasksTodayProvider = StreamProvider<List<TaskSummary>>((ref) {
  final user = ref.watch(currentUserProvider).valueOrNull;
  if (user == null || user.coupleId == null) return Stream.value([]);

  final todayStr = DateTime.now().toIso8601String().split('T').first;

  return SupabaseConfig.client
      .from('tasks')
      .stream(primaryKey: ['id'])
      .eq('couple_id', user.coupleId!)
      .map((rows) {
        return rows
            .where((r) =>
                r['assigned_to'] == user.id &&
                r['is_completed'] == false &&
                r['due_date'] != null &&
                (r['due_date'] as String).compareTo(todayStr) <= 0)
            .take(4)
            .map((r) => TaskSummary.fromJson(r))
            .toList();
      });
});

/// Partner's incomplete tasks due today or overdue (max 3 for Dashboard).
final partnerTasksTodayProvider = StreamProvider<List<TaskSummary>>((ref) {
  final user = ref.watch(currentUserProvider).valueOrNull;
  if (user == null || user.coupleId == null) return Stream.value([]);

  final todayStr = DateTime.now().toIso8601String().split('T').first;

  return SupabaseConfig.client
      .from('tasks')
      .stream(primaryKey: ['id'])
      .eq('couple_id', user.coupleId!)
      .map((rows) {
        return rows
            .where((r) =>
                r['assigned_to'] != null &&
                r['assigned_to'] != user.id &&
                r['is_completed'] == false &&
                r['due_date'] != null &&
                (r['due_date'] as String).compareTo(todayStr) <= 0)
            .take(3)
            .map((r) => TaskSummary.fromJson(r))
            .toList();
      });
});

/// Count of tasks completed today for the couple.
final completedTodayCountProvider = FutureProvider<int>((ref) async {
  final user = ref.watch(currentUserProvider).valueOrNull;
  if (user == null || user.coupleId == null) return 0;

  final todayStr = DateTime.now().toIso8601String().split('T').first;

  final response = await SupabaseConfig.client
      .from('tasks')
      .select('id')
      .eq('couple_id', user.coupleId!)
      .eq('is_completed', true)
      .gte('completed_at', todayStr);

  return (response as List).length;
});

// ---------------------------------------------------------------------------
// Tasks screen providers (new)
// ---------------------------------------------------------------------------

/// Which segment is selected on the Tasks screen.
final taskSegmentProvider = StateProvider<String>((ref) => 'today');

/// All couple tasks — realtime stream.
final allCoupleTasksProvider = StreamProvider<List<Task>>((ref) {
  final user = ref.watch(currentUserProvider).valueOrNull;
  if (user == null || user.coupleId == null) return Stream.value([]);

  return SupabaseConfig.client
      .from('tasks')
      .stream(primaryKey: ['id'])
      .eq('couple_id', user.coupleId!)
      .map((rows) => rows.map((r) => Task.fromJson(r)).toList());
});

/// Filtered + sorted list based on selected segment.
final filteredTasksProvider = Provider<List<Task>>((ref) {
  final segment = ref.watch(taskSegmentProvider);
  final tasks = ref.watch(allCoupleTasksProvider).valueOrNull ?? [];
  final user = ref.watch(currentUserProvider).valueOrNull;

  List<Task> filtered;

  switch (segment) {
    case 'today':
      final todayStr = DateTime.now().toIso8601String().split('T').first;
      filtered = tasks.where((t) {
        if (t.isCompleted) return false;
        if (t.dueDate != null) {
          final dueDateStr =
              t.dueDate!.toIso8601String().split('T').first;
          return dueDateStr.compareTo(todayStr) <= 0;
        }
        // No due date — include if created today
        if (t.createdAt != null) {
          final createdStr =
              t.createdAt!.toIso8601String().split('T').first;
          return createdStr == todayStr;
        }
        return false;
      }).toList();
    case 'all':
      filtered = tasks.where((t) => !t.isCompleted).toList();
    case 'mine':
      filtered = tasks
          .where((t) => t.assignedTo == user?.id && !t.isCompleted)
          .toList();
    case 'done':
      filtered = tasks.where((t) => t.isCompleted).toList();
    default:
      filtered = tasks.where((t) => !t.isCompleted).toList();
  }

  // Sort: priority (high > medium > low), then due_date ascending (nulls last)
  const priorityOrder = {'high': 0, 'medium': 1, 'low': 2};
  filtered.sort((a, b) {
    final pa = priorityOrder[a.priority] ?? 1;
    final pb = priorityOrder[b.priority] ?? 1;
    if (pa != pb) return pa.compareTo(pb);

    // Due date: nulls last
    if (a.dueDate == null && b.dueDate == null) return 0;
    if (a.dueDate == null) return 1;
    if (b.dueDate == null) return -1;
    return a.dueDate!.compareTo(b.dueDate!);
  });

  return filtered;
});

/// Create a new task.
final createTaskProvider =
    Provider<Future<void> Function(Map<String, dynamic>)>((ref) {
  return (data) async {
    await SupabaseConfig.client.from('tasks').insert(data);
  };
});

/// Toggle task completion state.
final toggleTaskCompleteProvider =
    Provider<Future<void> Function(Task)>((ref) {
  return (task) async {
    final user = ref.read(currentUserProvider).valueOrNull;
    final completing = !task.isCompleted;

    await SupabaseConfig.client.from('tasks').update({
      'is_completed': completing,
      'completed_at': completing ? DateTime.now().toUtc().toIso8601String() : null,
      'completed_by': completing ? user?.id : null,
    }).eq('id', task.id);
  };
});

/// Delete a task by id.
final deleteTaskProvider =
    Provider<Future<void> Function(String taskId)>((ref) {
  return (taskId) async {
    await SupabaseConfig.client.from('tasks').delete().eq('id', taskId);
  };
});
