import 'package:flutter_test/flutter_test.dart';
import 'package:nesst/features/tasks/models/task_summary.dart';

void main() {
  group('TaskSummary', () {
    final json = {
      'id': 'task-1',
      'title': 'Kupiti kruh',
      'assigned_to': 'user-1',
      'due_date': '2026-03-02',
      'priority': 'high',
      'is_completed': false,
      'created_by': 'user-1',
    };

    test('fromJson parses all fields', () {
      final task = TaskSummary.fromJson(json);
      expect(task.id, 'task-1');
      expect(task.title, 'Kupiti kruh');
      expect(task.assignedTo, 'user-1');
      expect(task.dueDate, DateTime(2026, 3, 2));
      expect(task.priority, 'high');
      expect(task.isCompleted, isFalse);
      expect(task.createdBy, 'user-1');
    });

    test('fromJson handles null due_date', () {
      final task = TaskSummary.fromJson({...json, 'due_date': null});
      expect(task.dueDate, isNull);
    });

    test('fromJson handles null assigned_to', () {
      final task = TaskSummary.fromJson({...json, 'assigned_to': null});
      expect(task.assignedTo, isNull);
    });

    test('isDueToday returns true for today', () {
      final todayStr = DateTime.now().toIso8601String().split('T').first;
      final task = TaskSummary.fromJson({...json, 'due_date': todayStr});
      expect(task.isDueToday, isTrue);
    });
  });
}
