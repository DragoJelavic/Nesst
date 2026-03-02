import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/supabase_client.dart';
import '../../auth/providers/auth_provider.dart';
import '../models/saint.dart';

/// Today's saint based on feast_month and feast_day.
final saintOfTheDayProvider = FutureProvider<Saint?>((ref) async {
  final now = DateTime.now();
  final response = await SupabaseConfig.client
      .from('saints')
      .select()
      .eq('feast_month', now.month)
      .eq('feast_day', now.day)
      .maybeSingle();

  if (response == null) return null;
  return Saint.fromJson(response);
});

/// Whether the current user has prayed today (saint prayer type).
final hasPrayedTodayProvider = StreamProvider<bool>((ref) {
  final user = ref.watch(currentUserProvider).valueOrNull;
  if (user == null) return Stream.value(false);

  return SupabaseConfig.client
      .from('prayer_completions')
      .stream(primaryKey: ['id'])
      .eq('user_id', user.id)
      .map((rows) {
        final today = DateTime.now();
        return rows.any((row) {
          final completedAt = DateTime.parse(row['completed_at'] as String);
          return completedAt.year == today.year &&
              completedAt.month == today.month &&
              completedAt.day == today.day &&
              row['prayer_type'] == 'saint';
        });
      });
});

/// User's consecutive prayer streak (days).
final prayerStreakProvider = FutureProvider<int>((ref) async {
  final user = ref.watch(currentUserProvider).valueOrNull;
  if (user == null) return 0;

  final result = await SupabaseConfig.client
      .rpc('get_prayer_streak', params: {'p_user_id': user.id});

  return (result as int?) ?? 0;
});

/// Days this week both partners prayed.
final couplePrayerDaysProvider = FutureProvider<int>((ref) async {
  final user = ref.watch(currentUserProvider).valueOrNull;
  if (user == null || user.coupleId == null) return 0;

  final result = await SupabaseConfig.client.rpc(
    'get_couple_prayer_days_this_week',
    params: {'p_couple_id': user.coupleId},
  );

  return (result as int?) ?? 0;
});

/// Records a saint prayer completion for today.
final prayForSaintProvider = Provider<Future<void> Function()>((ref) {
  return () async {
    final user = ref.read(currentUserProvider).valueOrNull;
    if (user == null) return;

    await SupabaseConfig.client.from('prayer_completions').insert({
      'user_id': user.id,
      'couple_id': user.coupleId,
      'prayer_type': 'saint',
      'prayer_ref': 'saint_of_the_day',
    });

    ref.invalidate(hasPrayedTodayProvider);
    ref.invalidate(prayerStreakProvider);
    ref.invalidate(couplePrayerDaysProvider);
  };
});
