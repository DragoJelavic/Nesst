import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants.dart';
import '../../../core/strings.dart';
import '../../../core/theme.dart';
import '../../auth/providers/auth_provider.dart';
import '../models/prayer.dart';
import '../providers/faith_providers.dart';
import '../widgets/saint_card.dart';

class FaithHomeScreen extends ConsumerWidget {
  const FaithHomeScreen({super.key});

  static const _categoryData = <String, (IconData, String)>{
    'daily_life': (Icons.wb_sunny_outlined, 'catDailyLife'),
    'hard_times': (Icons.favorite_border, 'catHardTimes'),
    'marriage': (Icons.people_outline, 'catMarriage'),
    'family': (Icons.home_outlined, 'catFamily'),
    'by_saint': (Icons.church_outlined, 'catBySaint'),
    'novenas': (Icons.auto_stories_outlined, 'catNovenas'),
    'seasonal': (Icons.calendar_month_outlined, 'catSeasonal'),
    'healing': (Icons.healing_outlined, 'catHealing'),
    'gratitude': (Icons.volunteer_activism_outlined, 'catGratitude'),
    'work': (Icons.work_outline, 'catWork'),
  };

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
    final now = DateTime.now();
    final weekNumber =
        (now.difference(DateTime(now.year, 1, 1)).inDays / 7 + 1).floor();

    final saintAsync = ref.watch(saintOfTheDayProvider);
    final hasPrayedAsync = ref.watch(hasPrayedTodayProvider);
    final streakAsync = ref.watch(prayerStreakProvider);
    final user = ref.watch(currentUserProvider).valueOrNull;
    final searchQuery = ref.watch(prayerSearchProvider);

    return Scaffold(
      backgroundColor: AppColors.faithBg,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.base),
          children: [
            const SizedBox(height: AppSpacing.md),

            // Header
            Text(
              S.faith,
              style: AppTheme.faithSubheading.copyWith(fontSize: 26),
            ),
            const SizedBox(height: 2),
            Text(
              '${S.ordinaryTime} \u00b7 $weekNumber. tjedan',
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.faithGold,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Saint of the Day card
            saintAsync.when(
              data: (saint) {
                if (saint == null) return const SizedBox.shrink();
                final hasPrayed = hasPrayedAsync.valueOrNull ?? false;
                final isMale = user?.isMale ?? true;
                return SaintCard(
                  saint: saint,
                  hasPrayed: hasPrayed,
                  isMale: isMale,
                  onTap: () => context.push('/home/saint'),
                  onPray: ref.read(prayForSaintProvider),
                );
              },
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(AppSpacing.xl),
                  child: CircularProgressIndicator(color: AppColors.faithGold),
                ),
              ),
              error: (e, s) => const SizedBox.shrink(),
            ),
            const SizedBox(height: AppSpacing.base),

            // Prayer streak card
            streakAsync.when(
              data: (streak) => Container(
                padding: const EdgeInsets.all(AppSpacing.base),
                decoration: BoxDecoration(
                  color: AppColors.faithWarm,
                  borderRadius: BorderRadius.circular(AppRadius.card),
                ),
                child: Row(
                  children: [
                    const Text('\ud83d\udd25', style: TextStyle(fontSize: 24)),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$streak dana zaredom',
                            style: AppTheme.faithSubheading.copyWith(
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            S.prayerStreak,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.gray,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              loading: () => const SizedBox.shrink(),
              error: (e, s) => const SizedBox.shrink(),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Search bar
            TextField(
              onChanged: (value) =>
                  ref.read(prayerSearchProvider.notifier).state = value,
              decoration: InputDecoration(
                hintText: S.searchPlaceholder,
                hintStyle: const TextStyle(
                  fontSize: 14,
                  color: AppColors.gray,
                ),
                prefixIcon:
                    const Icon(Icons.search, color: AppColors.gray, size: 20),
                filled: true,
                fillColor: AppColors.card,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.base,
                  vertical: AppSpacing.md,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            // Search results
            if (searchQuery.trim().isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              _SearchResults(
                onPrayerTap: (prayer) => _showPrayerDetail(context, prayer),
              ),
            ],
            const SizedBox(height: AppSpacing.xl),

            // Category grid title
            Text(
              S.browsePrayers,
              style: AppTheme.faithSubheading.copyWith(fontSize: 18),
            ),
            const SizedBox(height: AppSpacing.md),

            // Category grid
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: AppSpacing.md,
              crossAxisSpacing: AppSpacing.md,
              childAspectRatio: 2.2,
              children: _categoryData.entries.map((entry) {
                final icon = entry.value.$1;
                final label = _categoryLabel(entry.key);
                return _CategoryCard(
                  icon: icon,
                  label: label,
                  onTap: () => context.push('/faith/prayers', extra: entry.key),
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.xl),
          ],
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

class _SearchResults extends ConsumerWidget {
  const _SearchResults({required this.onPrayerTap});

  final void Function(Prayer) onPrayerTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final results = ref.watch(searchPrayersProvider);

    return results.when(
      data: (prayers) {
        if (prayers.isEmpty) return const SizedBox.shrink();
        return Column(
          children: prayers.map((prayer) {
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: GestureDetector(
                onTap: () => onPrayerTap(prayer),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Text(
                    prayer.title,
                    style: AppTheme.faithSubheading.copyWith(fontSize: 15),
                  ),
                ),
              ),
            );
          }).toList(),
        );
      },
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.base),
          child: CircularProgressIndicator(color: AppColors.faithGold),
        ),
      ),
      error: (e, s) => const SizedBox.shrink(),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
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
        child: Row(
          children: [
            Icon(icon, color: AppColors.faithGold, size: 22),
            const SizedBox(width: AppSpacing.sm),
            Flexible(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.brand,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
