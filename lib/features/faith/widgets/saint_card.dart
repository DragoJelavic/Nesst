import 'package:flutter/material.dart';
import '../../../core/constants.dart';
import '../../../core/strings.dart';
import '../../../core/theme.dart';
import '../models/saint.dart';
import 'pray_button.dart';

class SaintCard extends StatelessWidget {
  const SaintCard({
    super.key,
    required this.saint,
    required this.hasPrayed,
    required this.isMale,
    required this.onTap,
    required this.onPray,
  });

  final Saint saint;
  final bool hasPrayed;
  final bool isMale;
  final VoidCallback onTap;
  final VoidCallback onPray;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.faithBg, AppColors.faithWarm],
        ),
        border: Border.all(
          color: AppColors.faithGold.withValues(alpha: 0.15),
        ),
      ),
      padding: const EdgeInsets.all(AppSpacing.base),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SVETAC DANA',
                      style: AppTheme.faithLabel,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      saint.name,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: AppColors.brand,
                      ),
                    ),
                    if (saint.patronage != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        saint.patronage!,
                        style: const TextStyle(
                          fontSize: 13,
                          fontStyle: FontStyle.italic,
                          color: AppColors.gray,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.faithGold.withValues(alpha: 0.12),
                ),
                child: const Center(
                  child: Text('\u{1F64F}', style: TextStyle(fontSize: 24)),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Flexible(
                child: GestureDetector(
                  onTap: onTap,
                  child: Text(
                    S.readPrayer,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.accent,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              SizedBox(
                width: 140,
                height: 36,
                child: PrayButton(
                  hasPrayed: hasPrayed,
                  isMale: isMale,
                  onPray: onPray,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
