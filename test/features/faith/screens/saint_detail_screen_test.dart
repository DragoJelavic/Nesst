import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:nesst/features/auth/models/app_user.dart';
import 'package:nesst/features/auth/providers/auth_provider.dart';
import 'package:nesst/features/faith/models/saint.dart';
import 'package:nesst/features/faith/providers/faith_providers.dart';
import 'package:nesst/features/faith/screens/saint_detail_screen.dart';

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
  feastMonth: 3,
  feastDay: 4,
  biography: 'Sveti Kazimir bio je kraljevski princ Poljske i Litve.',
  patronage: 'Zaštitnik mladih i Litve',
  prayer: 'Sveti Kazimire, mladiću čista srca, pomozi nam.',
);

List<Override> get _overrides => [
      currentUserProvider.overrideWith((ref) async => _testUser),
      saintOfTheDayProvider.overrideWith((ref) async => _testSaint),
      hasPrayedTodayProvider.overrideWith((ref) => Stream.value(false)),
      prayerStreakProvider.overrideWith((ref) async => 5),
    ];

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await initializeDateFormatting('hr');
  });

  group('SaintDetailScreen', () {
    testWidgets('shows saint name', (tester) async {
      await tester.pumpApp(const SaintDetailScreen(), overrides: _overrides);
      await tester.pumpAndSettle();
      expect(find.text('Sveti Kazimir'), findsOneWidget);
    });

    testWidgets('shows BLAGDAN label', (tester) async {
      await tester.pumpApp(const SaintDetailScreen(), overrides: _overrides);
      await tester.pumpAndSettle();
      expect(find.text('BLAGDAN'), findsOneWidget);
    });

    testWidgets('shows patronage', (tester) async {
      await tester.pumpApp(const SaintDetailScreen(), overrides: _overrides);
      await tester.pumpAndSettle();
      expect(find.text('Zaštitnik mladih i Litve'), findsOneWidget);
    });

    testWidgets('shows biography', (tester) async {
      await tester.pumpApp(const SaintDetailScreen(), overrides: _overrides);
      await tester.pumpAndSettle();
      expect(find.textContaining('kraljevski princ'), findsOneWidget);
    });

    testWidgets('shows MOLITVA label', (tester) async {
      await tester.pumpApp(const SaintDetailScreen(), overrides: _overrides);
      await tester.pumpAndSettle();
      expect(find.text('MOLITVA'), findsOneWidget);
    });

    testWidgets('shows prayer text', (tester) async {
      await tester.pumpApp(const SaintDetailScreen(), overrides: _overrides);
      await tester.pumpAndSettle();
      expect(find.textContaining('čista srca'), findsOneWidget);
    });

    testWidgets('shows pray button', (tester) async {
      await tester.pumpApp(const SaintDetailScreen(), overrides: _overrides);
      await tester.pumpAndSettle();
      expect(find.text('Molio sam danas'), findsOneWidget);
    });

    testWidgets('has cream background', (tester) async {
      await tester.pumpApp(const SaintDetailScreen(), overrides: _overrides);
      await tester.pumpAndSettle();
      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
      expect(scaffold.backgroundColor, const Color(0xFFFDF6EF));
    });
  });
}
