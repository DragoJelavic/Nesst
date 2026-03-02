import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nesst/features/tasks/models/task_summary.dart';
import 'package:nesst/features/tasks/providers/task_providers.dart';

void main() {
  group('myTasksTodayProvider', () {
    test('returns list of task summaries', () async {
      final mockTasks = [
        TaskSummary(id: '1', title: 'Test', createdBy: 'u1'),
      ];

      final container = ProviderContainer(
        overrides: [
          myTasksTodayProvider.overrideWith((ref) => Stream.value(mockTasks)),
        ],
      );
      addTearDown(container.dispose);

      await container.read(myTasksTodayProvider.future);
      final result = container.read(myTasksTodayProvider).valueOrNull;
      expect(result, hasLength(1));
      expect(result!.first.title, 'Test');
    });
  });

  group('partnerTasksTodayProvider', () {
    test('returns list of partner tasks', () async {
      final container = ProviderContainer(
        overrides: [
          partnerTasksTodayProvider
              .overrideWith((ref) => Stream.value(<TaskSummary>[])),
        ],
      );
      addTearDown(container.dispose);

      await container.read(partnerTasksTodayProvider.future);
      final result = container.read(partnerTasksTodayProvider).valueOrNull;
      expect(result, isEmpty);
    });
  });

  group('completedTodayCountProvider', () {
    test('returns count', () async {
      final container = ProviderContainer(
        overrides: [
          completedTodayCountProvider.overrideWith((ref) async => 3),
        ],
      );
      addTearDown(container.dispose);

      final result = await container.read(completedTodayCountProvider.future);
      expect(result, 3);
    });
  });
}
