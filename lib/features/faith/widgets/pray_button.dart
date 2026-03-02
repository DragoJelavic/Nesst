import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/constants.dart';
import '../../../core/strings.dart';

class PrayButton extends StatelessWidget {
  const PrayButton({
    super.key,
    required this.hasPrayed,
    required this.isMale,
    required this.onPray,
  });

  final bool hasPrayed;
  final bool isMale;
  final VoidCallback onPray;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.card),
          gradient: hasPrayed
              ? null
              : const LinearGradient(
                  colors: [AppColors.faithGold, Color(0xFFD4A843)],
                ),
          color: hasPrayed ? AppColors.success : null,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.card),
            onTap: hasPrayed
                ? null
                : () {
                    HapticFeedback.mediumImpact();
                    onPray();
                  },
            child: Center(
              child: Text(
                hasPrayed ? S.prayedBlessing : S.prayedStatus(isMale),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
