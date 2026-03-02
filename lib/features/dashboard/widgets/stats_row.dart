import 'package:flutter/material.dart';
import '../../../core/constants.dart';
import '../../../core/strings.dart';

class StatsRow extends StatelessWidget {
  const StatsRow({
    super.key,
    required this.completedToday,
    required this.prayerStreak,
    required this.coupleWeekDays,
  });

  final int completedToday;
  final int prayerStreak;
  final int coupleWeekDays;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Row(
        children: [
          _StatItem(value: '$completedToday', label: S.doneToday),
          _divider(),
          _StatItem(value: '$prayerStreak', label: S.prayerStreak, emoji: '\u{1F525}'),
          _divider(),
          _StatItem(value: '$coupleWeekDays', label: S.thisWeek),
        ],
      ),
    );
  }

  Widget _divider() {
    return Container(width: 1, height: 32, color: AppColors.divider);
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({required this.value, required this.label, this.emoji});

  final String value;
  final String label;
  final String? emoji;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (emoji != null) ...[
                Text(emoji!, style: const TextStyle(fontSize: 14)),
                const SizedBox(width: 4),
              ],
              Text(
                value,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.brand,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 11, color: AppColors.gray)),
        ],
      ),
    );
  }
}
