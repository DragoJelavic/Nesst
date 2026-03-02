import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants.dart';
import '../../../core/theme.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/faith_providers.dart';
import '../widgets/pray_button.dart';

class SaintDetailScreen extends ConsumerWidget {
  const SaintDetailScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saint = ref.watch(saintOfTheDayProvider).valueOrNull;
    final hasPrayed = ref.watch(hasPrayedTodayProvider).valueOrNull ?? false;
    final user = ref.watch(currentUserProvider).valueOrNull;
    final isMale = user?.isMale ?? true;

    if (saint == null) {
      return const Scaffold(
        backgroundColor: AppColors.faithBg,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.faithBg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_rounded, size: 20),
                    color: AppColors.brand,
                    onPressed: () => context.pop(),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding:
                    const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                children: [
                  const SizedBox(height: AppSpacing.base),
                  // 80x80 prayer circle
                  Center(
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppColors.faithGold.withValues(alpha: 0.15),
                            AppColors.faithGold.withValues(alpha: 0.08),
                          ],
                        ),
                      ),
                      child: const Center(
                        child: Text(
                          '\u{1F64F}',
                          style: TextStyle(fontSize: 36),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Center(child: Text('BLAGDAN', style: AppTheme.faithLabel)),
                  const SizedBox(height: 4),
                  Center(
                    child: Text(
                      saint.feastDateFormatted,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.gray,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.base),
                  Center(
                    child: Text(
                      saint.name,
                      style: AppTheme.faithHeading,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  if (saint.patronage != null) ...[
                    const SizedBox(height: 4),
                    Center(
                      child: Text(
                        saint.patronage!,
                        style: AppTheme.faithPatronage,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xl),
                  Text(saint.biography, style: AppTheme.faithBody),
                  const SizedBox(height: AppSpacing.xl),
                  // Gold gradient divider
                  Container(
                    height: 1,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          AppColors.faithGold.withValues(alpha: 0.5),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Center(
                    child: Text('MOLITVA', style: AppTheme.faithLabel),
                  ),
                  const SizedBox(height: AppSpacing.base),
                  Text(saint.prayer, style: AppTheme.faithPrayer),
                  const SizedBox(height: AppSpacing.xxl),
                  PrayButton(
                    hasPrayed: hasPrayed,
                    isMale: isMale,
                    onPray: ref.read(prayForSaintProvider),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
