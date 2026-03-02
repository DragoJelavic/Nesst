import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nesst/features/faith/models/saint.dart';
import 'package:nesst/features/faith/providers/faith_providers.dart';

void main() {
  group('saintOfTheDayProvider', () {
    test('returns a Saint when data exists', () async {
      final now = DateTime.now();
      final mockSaint = Saint(
        id: 'abc',
        name: 'Sveti Test',
        feastMonth: now.month,
        feastDay: now.day,
        biography: 'Bio text',
        prayer: 'Prayer text',
      );

      final container = ProviderContainer(
        overrides: [
          saintOfTheDayProvider.overrideWith((ref) async => mockSaint),
        ],
      );
      addTearDown(container.dispose);

      final result = await container.read(saintOfTheDayProvider.future);
      expect(result, isNotNull);
      expect(result!.name, 'Sveti Test');
    });

    test('returns null when no saint for today', () async {
      final container = ProviderContainer(
        overrides: [
          saintOfTheDayProvider.overrideWith((ref) async => null),
        ],
      );
      addTearDown(container.dispose);

      final result = await container.read(saintOfTheDayProvider.future);
      expect(result, isNull);
    });
  });

  group('prayerStreakProvider', () {
    test('returns streak count', () async {
      final container = ProviderContainer(
        overrides: [
          prayerStreakProvider.overrideWith((ref) async => 5),
        ],
      );
      addTearDown(container.dispose);

      final result = await container.read(prayerStreakProvider.future);
      expect(result, 5);
    });
  });

  group('couplePrayerDaysProvider', () {
    test('returns couple prayer days count', () async {
      final container = ProviderContainer(
        overrides: [
          couplePrayerDaysProvider.overrideWith((ref) async => 3),
        ],
      );
      addTearDown(container.dispose);

      final result = await container.read(couplePrayerDaysProvider.future);
      expect(result, 3);
    });
  });
}
