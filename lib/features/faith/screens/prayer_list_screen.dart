import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants.dart';
import '../../../core/strings.dart';
import '../../../core/theme.dart';
import '../models/prayer.dart';
import '../providers/faith_providers.dart';

class PrayerListScreen extends ConsumerWidget {
  const PrayerListScreen({super.key, required this.category});

  final String category;

  static String _categoryLabel(String key) {
    switch (key) {
      case 'daily_life':
        return S.catDailyLife;
      case 'hard_times':
        return S.catHardTimes;
      case 'marriage':
        return S.catMarriage;
      case 'family':
        return S.catFamily;
      case 'by_saint':
        return S.catBySaint;
      case 'novenas':
        return S.catNovenas;
      case 'seasonal':
        return S.catSeasonal;
      case 'healing':
        return S.catHealing;
      case 'gratitude':
        return S.catGratitude;
      case 'work':
        return S.catWork;
      default:
        return key;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prayersAsync = ref.watch(prayersByCategoryProvider(category));

    return Scaffold(
      backgroundColor: AppColors.faithBg,
      appBar: AppBar(
        backgroundColor: AppColors.faithBg,
        title: Text(
          _categoryLabel(category),
          style: AppTheme.faithSubheading.copyWith(fontSize: 18),
        ),
        centerTitle: true,
      ),
      body: prayersAsync.when(
        data: (prayers) {
          if (prayers.isEmpty) {
            return Center(
              child: Text(
                S.noTasks,
                style: const TextStyle(
                  fontSize: 15,
                  color: AppColors.gray,
                ),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.base),
            itemCount: prayers.length,
            separatorBuilder: (e, s) =>
                const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, index) {
              final prayer = prayers[index];
              return _PrayerCard(
                prayer: prayer,
                onTap: () => _showPrayerDetail(context, prayer),
              );
            },
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.faithGold),
        ),
        error: (e, s) => const Center(
          child: Text(
            'Greska pri ucitavanju.',
            style: TextStyle(color: AppColors.gray),
          ),
        ),
      ),
    );
  }

  static void _showPrayerDetail(BuildContext context, Prayer prayer) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.faithBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.95,
        minChildSize: 0.4,
        expand: false,
        builder: (context, scrollController) => SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: AppColors.lightGray,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Text(
                prayer.title,
                style: AppTheme.faithHeading.copyWith(fontSize: 22),
              ),
              const SizedBox(height: AppSpacing.base),
              Text(prayer.body, style: AppTheme.faithPrayer),
              if (prayer.source != null) ...[
                const SizedBox(height: AppSpacing.lg),
                Text(
                  prayer.source!,
                  style: const TextStyle(
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                    color: AppColors.gray,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PrayerCard extends StatelessWidget {
  const _PrayerCard({required this.prayer, required this.onTap});

  final Prayer prayer;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final preview = prayer.body.length > 80
        ? '${prayer.body.substring(0, 80)}...'
        : prayer.body;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.base),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(AppRadius.card),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              prayer.title,
              style: AppTheme.faithSubheading.copyWith(fontSize: 16),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              preview,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.gray,
                height: 1.4,
              ),
            ),
            if (prayer.source != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: AppColors.faithGold.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Text(
                  prayer.source!,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.faithGold,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
