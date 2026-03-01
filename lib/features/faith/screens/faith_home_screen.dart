import 'package:flutter/material.dart';
import '../../../core/constants.dart';
import '../../../core/strings.dart';
import '../../../core/theme.dart';

class FaithHomeScreen extends StatelessWidget {
  const FaithHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 12),
            Text(S.faith, style: AppTheme.faithSubheading.copyWith(fontSize: 26)),
            const SizedBox(height: 2),
            Text(
              '${S.ordinaryTime} · 8. tjedan',
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.faithGold,
                fontStyle: FontStyle.italic,
              ),
            ),
            const Spacer(),
            Center(
              child: Text(
                S.faith,
                style: const TextStyle(fontSize: 18, color: AppColors.gray),
              ),
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}
