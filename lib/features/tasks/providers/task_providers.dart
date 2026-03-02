import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/supabase_client.dart';
import '../../auth/providers/auth_provider.dart';
import '../models/task_summary.dart';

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
