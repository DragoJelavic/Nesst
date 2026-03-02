import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:nesst/features/tasks/models/task_summary.dart';
import 'package:nesst/features/tasks/widgets/task_row.dart';
import '../../../helpers/pump_app.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('hr', null);
  });

  group('TaskRow', () {
    testWidgets('displays task title', (tester) async {
      final task = TaskSummary(id: '1', title: 'Kupiti kruh', priority: 'high', createdBy: 'u1');
      await tester.pumpApp(TaskRow(task: task));
      expect(find.text('Kupiti kruh'), findsOneWidget);
    });

    testWidgets('shows priority border', (tester) async {
      final task = TaskSummary(id: '1', title: 'Hitno', priority: 'high', createdBy: 'u1');
      await tester.pumpApp(TaskRow(task: task));
      final container = tester.widget<Container>(find.byKey(const Key('task-checkbox-1')));
      final decoration = container.decoration as BoxDecoration;
      expect(decoration.border, isNotNull);
    });

    testWidgets('shows due date when present', (tester) async {
      final task = TaskSummary(id: '1', title: 'Test', priority: 'medium', dueDate: DateTime(2026, 3, 2), createdBy: 'u1');
      await tester.pumpApp(TaskRow(task: task));
      // Croatian abbreviated month for March
      expect(find.textContaining('2.'), findsOneWidget);
    });
  });
}
