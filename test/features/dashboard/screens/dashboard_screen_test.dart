import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:nesst/features/auth/models/app_user.dart';
import 'package:nesst/features/auth/providers/auth_provider.dart';
import 'package:nesst/features/dashboard/screens/dashboard_screen.dart';
import 'package:nesst/features/faith/models/saint.dart';
import 'package:nesst/features/faith/providers/faith_providers.dart';
import 'package:nesst/features/tasks/models/task.dart';
import 'package:nesst/features/tasks/models/task_summary.dart';
import 'package:nesst/features/tasks/providers/task_providers.dart';

import '../../../helpers/pump_app.dart';

final _testUser = AppUser(
  id: 'user-1',
  email: 'test@test.com',
  name: 'Drago',
  gender: 'M',
  coupleId: 'couple-1',
);

final _testSaint = Saint(
  id: 'saint-1',
  name: 'Sveti Kazimir',
  feastMonth: DateTime.now().month,
  feastDay: DateTime.now().day,
  biography: 'Bio text',
  patronage: 'Zaštitnik mladih',
  prayer: 'Prayer text',
);

final _testTasks = [
  TaskSummary(
    id: '1',
    title: 'Kupiti kruh',
    priority: 'high',
    createdBy: 'user-1',
  ),
  TaskSummary(
    id: '2',
    title: 'Oprati suđe',
    priority: 'medium',
    createdBy: 'user-1',
  ),
];

List<Override> get _overrides => [
      currentUserProvider.overrideWith((ref) async => _testUser),
      saintOfTheDayProvider.overrideWith((ref) async => _testSaint),
      hasPrayedTodayProvider.overrideWith((ref) => Stream.value(false)),
      prayerStreakProvider.overrideWith((ref) async => 5),
      couplePrayerDaysProvider.overrideWith((ref) async => 3),
      myTasksTodayProvider.overrideWith((ref) => Stream.value(_testTasks)),
      partnerTasksTodayProvider
          .overrideWith((ref) => Stream.value(<TaskSummary>[])),
      allCoupleTasksProvider.overrideWith((ref) => Stream.value(<Task>[])),
      completedTodayCountProvider.overrideWith((ref) async => 2),
      prayForSaintProvider.overrideWithValue(() async {}),
    ];

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await initializeDateFormatting('hr');
  });

  group('DashboardScreen', () {
    testWidgets('shows greeting', (tester) async {
      await tester.pumpApp(const DashboardScreen(), overrides: _overrides);
      await tester.pumpAndSettle();
      expect(
        find.textContaining(RegExp(r'Dobro jutro|Dobar dan|Dobra večer')),
        findsOneWidget,
      );
    });

    testWidgets('shows saint card with saint name', (tester) async {
      await tester.pumpApp(const DashboardScreen(), overrides: _overrides);
      await tester.pumpAndSettle();
      expect(find.text('Sveti Kazimir'), findsOneWidget);
      expect(find.text('SVETAC DANA'), findsOneWidget);
    });

    testWidgets('shows my tasks', (tester) async {
      await tester.pumpApp(const DashboardScreen(), overrides: _overrides);
      await tester.pumpAndSettle();
      expect(find.text('Moji zadaci'), findsOneWidget);
      expect(find.text('Kupiti kruh'), findsOneWidget);
      expect(find.text('Oprati suđe'), findsOneWidget);
    });

    testWidgets('shows stats row', (tester) async {
      await tester.pumpApp(const DashboardScreen(), overrides: _overrides);
      await tester.pumpAndSettle();
      expect(find.text('Gotovo danas'), findsOneWidget);
      expect(find.text('Molitveni niz'), findsOneWidget);
      expect(find.text('Ovaj tjedan'), findsOneWidget);
    });
  });
}
