import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/constants.dart';
import '../../../core/strings.dart';
import '../../auth/providers/auth_provider.dart';
import '../../faith/providers/faith_providers.dart';
import '../../faith/widgets/saint_card.dart';
import '../../tasks/providers/task_providers.dart';
import '../../tasks/widgets/task_row.dart';
import '../widgets/couple_pulse_badge.dart';
import '../widgets/stats_row.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final dateStr = DateFormat('EEEE, d. MMMM', 'hr').format(now);

    final user = ref.watch(currentUserProvider).valueOrNull;
    final saint = ref.watch(saintOfTheDayProvider).valueOrNull;
    final hasPrayed = ref.watch(hasPrayedTodayProvider).valueOrNull ?? false;
    final streak = ref.watch(prayerStreakProvider).valueOrNull ?? 0;
    final coupleWeekDays =
        ref.watch(couplePrayerDaysProvider).valueOrNull ?? 0;
    final myTasks = ref.watch(myTasksTodayProvider).valueOrNull ?? [];
    final partnerTasks =
        ref.watch(partnerTasksTodayProvider).valueOrNull ?? [];
    final completedToday =
        ref.watch(completedTodayCountProvider).valueOrNull ?? 0;

    final userName = user?.name;
    final isMale = user?.isMale ?? true;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.base),
        children: [
          const SizedBox(height: AppSpacing.md),
          // Header row: greeting + date on left, CouplePulseBadge on right
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      userName != null
                          ? '${S.greeting()}, $userName'
                          : S.greeting(),
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        color: AppColors.brand,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      dateStr,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.gray,
                      ),
                    ),
                  ],
                ),
              ),
              CouplePulseBadge(score: coupleWeekDays),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),

          // Saint card
          if (saint != null)
            SaintCard(
              saint: saint,
              hasPrayed: hasPrayed,
              isMale: isMale,
              onTap: () => context.go('/home/saint'),
              onPray: ref.read(prayForSaintProvider),
            ),
          const SizedBox(height: AppSpacing.lg),

          // My tasks section
          if (myTasks.isNotEmpty) ...[
            Text(
              S.myTasks,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.brand,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(AppRadius.card),
              ),
              child: Column(
                children: myTasks.map((t) => TaskRow(task: t)).toList(),
              ),
            ),
            const SizedBox(height: AppSpacing.base),
          ],

          // Partner tasks section (0.7 opacity)
          if (partnerTasks.isNotEmpty) ...[
            Text(
              S.partnerTasks(!(user?.isMale ?? true)),
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.brand,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Opacity(
              opacity: 0.7,
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(AppRadius.card),
                ),
                child: Column(
                  children:
                      partnerTasks.map((t) => TaskRow(task: t)).toList(),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.base),
          ],

          // Stats row
          StatsRow(
            completedToday: completedToday,
            prayerStreak: streak,
            coupleWeekDays: coupleWeekDays,
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }
}
