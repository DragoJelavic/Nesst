import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nesst/features/dashboard/widgets/couple_pulse_badge.dart';
import 'package:nesst/features/dashboard/widgets/stats_row.dart';
import '../../../helpers/pump_app.dart';

void main() {
  group('CouplePulseBadge', () {
    testWidgets('displays score', (tester) async {
      await tester.pumpApp(const CouplePulseBadge(score: 3));
      expect(find.text('3'), findsOneWidget);
    });

    testWidgets('displays heart icon', (tester) async {
      await tester.pumpApp(const CouplePulseBadge(score: 5));
      expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);
    });
  });

  group('StatsRow', () {
    testWidgets('displays all three stats', (tester) async {
      await tester.pumpApp(
        const StatsRow(completedToday: 2, prayerStreak: 5, coupleWeekDays: 3),
      );
      expect(find.text('2'), findsOneWidget);
      expect(find.text('5'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
    });

    testWidgets('displays Croatian labels', (tester) async {
      await tester.pumpApp(
        const StatsRow(completedToday: 0, prayerStreak: 0, coupleWeekDays: 0),
      );
      expect(find.text('Gotovo danas'), findsOneWidget);
      expect(find.text('Molitveni niz'), findsOneWidget);
      expect(find.text('Ovaj tjedan'), findsOneWidget);
    });
  });
}
