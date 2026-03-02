class Task {
  const Task({
    required this.id,
    required this.coupleId,
    required this.title,
    this.description,
    this.assignedTo,
    required this.createdBy,
    this.dueDate,
    this.priority = 'medium',
    this.category = 'general',
    this.isCompleted = false,
    this.completedAt,
    this.completedBy,
    this.isRecurring = false,
    this.recurrenceRule,
    this.sortOrder = 0,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String coupleId;
  final String title;
  final String? description;
  final String? assignedTo;
  final String createdBy;
  final DateTime? dueDate;
  final String priority;
  final String category;
  final bool isCompleted;
  final DateTime? completedAt;
  final String? completedBy;
  final bool isRecurring;
  final String? recurrenceRule;
  final int sortOrder;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get isDueToday {
    if (dueDate == null) return false;
    final now = DateTime.now();
    return dueDate!.year == now.year &&
        dueDate!.month == now.month &&
        dueDate!.day == now.day;
  }

  bool get isOverdue {
    if (dueDate == null || isCompleted) return false;
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    final due = DateTime(dueDate!.year, dueDate!.month, dueDate!.day);
    return due.isBefore(todayDate);
  }

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] as String,
      coupleId: json['couple_id'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      assignedTo: json['assigned_to'] as String?,
      createdBy: json['created_by'] as String,
      dueDate: json['due_date'] != null
          ? DateTime.parse(json['due_date'] as String)
          : null,
      priority: (json['priority'] as String?) ?? 'medium',
      category: (json['category'] as String?) ?? 'general',
      isCompleted: (json['is_completed'] as bool?) ?? false,
      completedAt: json['completed_at'] != null
          ? DateTime.parse(json['completed_at'] as String)
          : null,
      completedBy: json['completed_by'] as String?,
      isRecurring: (json['is_recurring'] as bool?) ?? false,
      recurrenceRule: json['recurrence_rule'] as String?,
      sortOrder: (json['sort_order'] as int?) ?? 0,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toInsertJson() {
    return {
      'couple_id': coupleId,
      'title': title,
      'description': description,
      'assigned_to': assignedTo,
      'created_by': createdBy,
      'due_date': dueDate?.toIso8601String().split('T').first,
      'priority': priority,
      'category': category,
      'is_completed': isCompleted,
      'is_recurring': isRecurring,
      'recurrence_rule': recurrenceRule,
      'sort_order': sortOrder,
    };
  }

  Task copyWith({
    String? id,
    String? coupleId,
    String? title,
    String? description,
    String? assignedTo,
    String? createdBy,
    DateTime? dueDate,
    String? priority,
    String? category,
    bool? isCompleted,
    DateTime? completedAt,
    String? completedBy,
    bool? isRecurring,
    String? recurrenceRule,
    int? sortOrder,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Task(
      id: id ?? this.id,
      coupleId: coupleId ?? this.coupleId,
      title: title ?? this.title,
      description: description ?? this.description,
      assignedTo: assignedTo ?? this.assignedTo,
      createdBy: createdBy ?? this.createdBy,
      dueDate: dueDate ?? this.dueDate,
      priority: priority ?? this.priority,
      category: category ?? this.category,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: completedAt ?? this.completedAt,
      completedBy: completedBy ?? this.completedBy,
      isRecurring: isRecurring ?? this.isRecurring,
      recurrenceRule: recurrenceRule ?? this.recurrenceRule,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
