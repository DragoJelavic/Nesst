class TaskSummary {
  const TaskSummary({
    required this.id,
    required this.title,
    this.assignedTo,
    this.dueDate,
    this.priority = 'medium',
    this.isCompleted = false,
    required this.createdBy,
  });

  final String id;
  final String title;
  final String? assignedTo;
  final DateTime? dueDate;
  final String priority;
  final bool isCompleted;
  final String createdBy;

  bool get isDueToday {
    if (dueDate == null) return false;
    final now = DateTime.now();
    return dueDate!.year == now.year &&
        dueDate!.month == now.month &&
        dueDate!.day == now.day;
  }

  factory TaskSummary.fromJson(Map<String, dynamic> json) {
    return TaskSummary(
      id: json['id'] as String,
      title: json['title'] as String,
      assignedTo: json['assigned_to'] as String?,
      dueDate: json['due_date'] != null
          ? DateTime.parse(json['due_date'] as String)
          : null,
      priority: (json['priority'] as String?) ?? 'medium',
      isCompleted: (json['is_completed'] as bool?) ?? false,
      createdBy: json['created_by'] as String,
    );
  }
}
